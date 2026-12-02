import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/auth/data/auth_provider.dart';
import 'package:ledger/features/auth/data/auth_repository_impl.dart';
import 'package:ledger/features/auth/data/ledger_session_storage.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger/features/auth/domain/auth_use_cases.dart';
import 'package:ledger/features/auth/view/auth_form_cubits.dart';
import 'package:ledger/features/auth/view/auth_state.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:mocktail/mocktail.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as idp;
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'auth_fixture.dart';

class _MockClient extends Mock implements Client {}

class _MockEmailIdp extends Mock implements EndpointEmailIdp {}

const _network = NetworkFailure('Try again.', reason: 'network.unavailable');

void main() {
  test(
    'a rejected current session clears ready state and requests sign-out',
    () async {
      final repo = MockAuthRepository();
      final owner = const Uuid().v4obj();
      final rejected = StreamController<UuidValue>.broadcast();
      UuidValue? current = owner;
      when(() => repo.sessionChanges).thenAnswer((_) => const Stream.empty());
      when(() => repo.rejectedSessions).thenAnswer((_) => rejected.stream);
      when(() => repo.userId).thenAnswer((_) => current);
      when(repo.restoreSession).thenAnswer((_) async => right(unit));
      when(repo.initializeUser).thenAnswer((_) async => right(authUser(owner)));
      when(repo.signOut).thenAnswer((_) async {
        current = null;
        return right(unit);
      });
      final cubit = authCubit(repo);
      addTearDown(rejected.close);
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(cubit.state, isA<AuthReady>());

      rejected.add(const Uuid().v4obj());
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<AuthReady>());
      verifyNever(repo.signOut);

      final transitioned = cubit.stream.firstWhere(
        (state) => state is AuthSignedOut,
      );
      rejected.add(owner);
      final state = await transitioned as AuthSignedOut;
      expect(state.notice?.reason, 'auth.sessionExpired');
      verify(repo.signOut).called(1);
    },
  );

  test('repository maps Serverpod request failures into Either', () async {
    final client = _MockClient();
    final email = _MockEmailIdp();
    when(() => client.emailIdp).thenReturn(email);
    when(
      () => email.login(email: 'user@example.com', password: 'bad-password'),
    ).thenThrow(
      idp.EmailAccountLoginException(
        reason: idp.EmailAccountLoginExceptionReason.invalidCredentials,
      ),
    );
    final provider = AuthProvider(
      client: client,
      storage: emptySessionStorage(),
      rejectedSessions: const Stream.empty(),
    );
    addTearDown(provider.dispose);
    final result = await AuthRepositoryImpl(provider).signIn((
      email: 'user@example.com',
      password: 'bad-password',
      remember: false,
    ));
    expect(result.getLeft().toNullable()?.reason, 'auth.invalidCredentials');
    expect(
      mapServerpodFailure(
        idp.EmailAccountPasswordResetException(
          reason: idp.EmailAccountPasswordResetExceptionReason.expired,
        ),
      ).reason,
      'auth.codeExpired',
    );
  });

  test('unchecked sessions and refreshed tokens stay in memory', () async {
    final secure = MockSecureStorage();
    when(() => secure.set(null)).thenAnswer((_) async {});
    final storage = LedgerSessionStorage(secureStorage: secure);
    final auth = AuthSuccess(
      authStrategy: 'jwt',
      token: 'example',
      authUserId: const Uuid().v4obj(),
      scopeNames: {},
    );
    when(secure.get).thenAnswer((_) async => auth);
    await storage.selectPersistence(remember: false);
    await storage.set(auth);
    final rotated = auth.copyWith(token: 'rotated');
    await storage.set(rotated);
    expect(await storage.get(), same(rotated));
    verify(secure.get).called(1);
    verify(() => secure.set(null)).called(1);
    verifyNoMoreInteractions(secure);

    when(() => secure.set(auth)).thenAnswer((_) async {});
    when(secure.get).thenAnswer((_) async => auth);
    await storage.selectPersistence(remember: true);
    await storage.set(auth);
    expect(await LedgerSessionStorage(secureStorage: secure).get(), same(auth));
    verify(() => secure.set(auth)).called(1);
    await storage.set(null);
    verify(() => secure.set(null)).called(1);
  });

  test(
    'registration completes when secure storage has no saved session',
    () async {
      final secure = MockSecureStorage();
      when(secure.get).thenAnswer((_) async => null);
      when(() => secure.set(null)).thenThrow(
        PlatformException(
          code: 'Unexpected security result code',
          details: -34018,
        ),
      );
      final storage = LedgerSessionStorage(secureStorage: secure);
      final client = _MockClient();
      final email = _MockEmailIdp();
      const address = 'new-user@example.com';
      const password = 'Password123!';
      final requestId = const Uuid().v4obj();
      final owner = const Uuid().v4obj();
      final sessionManager = FlutterAuthSessionManager(storage: storage);
      when(() => client.authKeyProvider).thenReturn(sessionManager);
      when(() => client.emailIdp).thenReturn(email);
      when(
        () => email.startRegistration(email: address),
      ).thenAnswer((_) async => requestId);
      when(
        () => email.verifyRegistrationCode(
          accountRequestId: requestId,
          verificationCode: 'abc123',
        ),
      ).thenAnswer((_) async => 'registration-token');
      when(
        () => email.finishRegistration(
          registrationToken: 'registration-token',
          password: password,
          fullName: 'New Ledger User',
        ),
      ).thenAnswer(
        (_) async => AuthSuccess(
          authStrategy: 'jwt',
          token: 'session-token',
          authUserId: owner,
          scopeNames: {},
        ),
      );
      final provider = AuthProvider(
        client: client,
        storage: storage,
        rejectedSessions: const Stream.empty(),
      );
      addTearDown(provider.dispose);
      final repository = AuthRepositoryImpl(provider);
      final cubit = RegistrationCubit(
        StartRegistration(repository),
        VerifyRegistration(repository),
        FinishRegistration(repository),
      );
      addTearDown(cubit.close);

      await provider.restoreSession();
      await cubit.submit(
        name: 'New Ledger User',
        email: address,
        password: password,
        confirmation: password,
      );
      await cubit.verify(' abc123 ');

      expect(cubit.state.step, AuthFormStep.complete);
      expect(provider.userId, owner);
      expect((await storage.get())?.authUserId, owner);
      verifyNever(() => secure.set(null));
    },
  );

  test(
    'startup distinguishes restore failures and user initialization failures',
    () async {
      final repo = MockAuthRepository();
      final owner = const Uuid().v4obj();
      final user = authUser(owner);
      when(() => repo.sessionChanges).thenAnswer((_) => const Stream.empty());
      when(() => repo.rejectedSessions).thenAnswer((_) => const Stream.empty());
      when(() => repo.userId).thenReturn(owner);
      when(repo.restoreSession).thenAnswer((_) async => left(_network));
      when(repo.initializeUser).thenAnswer((_) async => left(_network));
      final cubit = authCubit(repo);
      addTearDown(cubit.close);

      await cubit.initialize();
      expect(
        cubit.state,
        isA<AuthUnavailable>().having(
          (s) => s.retry,
          'retry',
          AuthRetry.restore,
        ),
      );
      verifyNever(repo.initializeUser);

      when(repo.restoreSession).thenAnswer((_) async => right(unit));
      await cubit.retry();
      expect(
        cubit.state,
        isA<AuthUnavailable>().having(
          (s) => s.retry,
          'retry',
          AuthRetry.initializeUser,
        ),
      );

      when(repo.initializeUser).thenAnswer((_) async => right(user));
      await cubit.retry();
      expect((cubit.state as AuthReady).user, user);
      await cubit.initialize();
      verify(repo.restoreSession).called(2);
      verify(repo.initializeUser).called(2);
    },
  );

  test(
    'token rotation deduplicates initialization and sign-out discards late results',
    () async {
      final repo = MockAuthRepository();
      final owner = const Uuid().v4obj();
      UuidValue? current = owner;
      final sessions = StreamController<UuidValue?>.broadcast();
      final pending = Completer<Either<Failure, AuthenticatedUser>>();
      when(() => repo.sessionChanges).thenAnswer((_) => sessions.stream);
      when(() => repo.rejectedSessions).thenAnswer((_) => const Stream.empty());
      when(() => repo.userId).thenAnswer((_) => current);
      when(repo.restoreSession).thenAnswer((_) async => right(unit));
      when(repo.initializeUser).thenAnswer((_) => pending.future);
      when(repo.signOut).thenAnswer((_) async {
        current = null;
        sessions.add(null);
        return left(_network);
      });
      final cubit = authCubit(repo);
      addTearDown(sessions.close);
      addTearDown(cubit.close);

      final startup = cubit.initialize();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<AuthPreparing>());
      sessions.add(owner);
      await Future<void>.delayed(Duration.zero);
      verify(repo.initializeUser).called(1);

      await cubit.signOut();
      pending.complete(right(authUser(owner)));
      await startup;
      expect(
        cubit.state,
        isA<AuthSignedOut>().having((s) => s.notice, 'notice', _network),
      );
    },
  );

  test(
    'sign-in validates first and rejects duplicate submissions in flight',
    () async {
      final repo = MockAuthRepository();
      final cubit = SignInCubit(SignIn(repo));
      addTearDown(cubit.close);
      const input = (
        email: 'user@example.com',
        password: 'password',
        remember: true,
      );
      final pending = Completer<Either<Failure, Unit>>();
      when(() => repo.signIn(input)).thenAnswer((_) => pending.future);

      await cubit.submit(email: 'invalid', password: '', remember: true);
      expect(cubit.state.errors.keys, [AuthField.email, AuthField.password]);
      final first = cubit.submit(
        email: ' USER@example.com ',
        password: 'password',
        remember: true,
      );
      expect(cubit.state.loading, isTrue);
      await cubit.submit(
        email: input.email,
        password: input.password,
        remember: true,
      );
      pending.complete(
        left(
          const AuthenticationFailure(
            'Wrong password.',
            reason: 'auth.invalidCredentials',
          ),
        ),
      );
      await first;
      verify(() => repo.signIn(input)).called(1);
      expect(cubit.state.errors[AuthField.password], 'Wrong password.');
      expect(cubit.state.loading, isFalse);
    },
  );

  test(
    'registration validates password confirmation and retries completion without reusing the code',
    () async {
      final repo = MockAuthRepository();
      final cubit = RegistrationCubit(
        StartRegistration(repo),
        VerifyRegistration(repo),
        FinishRegistration(repo),
      );
      addTearDown(cubit.close);
      final id = const Uuid().v4obj();
      when(
        () => repo.startRegistration('user@example.com'),
      ).thenAnswer((_) async => right(id));
      when(
        () => repo.verifyRegistration((id: id, code: '123456')),
      ).thenAnswer((_) async => right('registration-token'));
      const finish = (
        token: 'registration-token',
        name: 'Ledger User',
        password: 'password',
      );
      when(
        () => repo.finishRegistration(finish),
      ).thenAnswer((_) async => left(_network));

      await cubit.submit(
        name: 'Ledger User',
        email: 'user@example.com',
        password: 'password',
        confirmation: 'different',
      );
      expect(
        cubit.state.errors[AuthField.confirmation],
        'Passwords do not match.',
      );
      await cubit.submit(
        name: ' Ledger User ',
        email: 'user@example.com',
        password: 'password',
        confirmation: 'password',
      );
      expect(cubit.state.step, AuthFormStep.code);
      await cubit.verify('123456');
      expect(cubit.codeVerified, isTrue);
      expect(cubit.state.failure, _network);

      when(
        () => repo.finishRegistration(finish),
      ).thenAnswer((_) async => right(unit));
      await cubit.verify('');
      expect(cubit.state.step, AuthFormStep.complete);
      verify(() => repo.verifyRegistration((id: id, code: '123456'))).called(1);
    },
  );

  test(
    'recovery handles invalid codes, resends, and resets with the verified token',
    () async {
      final repo = MockAuthRepository();
      final cubit = RecoveryCubit(
        StartRecovery(repo),
        VerifyRecovery(repo),
        ResetPassword(repo),
      );
      addTearDown(cubit.close);
      final id = const Uuid().v4obj();
      final replacement = const Uuid().v4obj();
      when(
        () => repo.startRecovery('user@example.com'),
      ).thenAnswer((_) async => right(id));
      when(() => repo.verifyRecovery((id: id, code: 'wrong'))).thenAnswer(
        (_) async => left(
          const AuthenticationFailure(
            'Invalid code.',
            reason: 'auth.invalidCode',
          ),
        ),
      );
      when(
        () => repo.verifyRecovery((id: replacement, code: 'correct')),
      ).thenAnswer((_) async => right('reset-token'));
      when(
        () => repo.resetPassword((
          token: 'reset-token',
          password: 'new-password',
        )),
      ).thenAnswer((_) async => right(unit));

      await cubit.submitEmail('user@example.com');
      expect(cubit.state.step, AuthFormStep.code);
      await cubit.verify('wrong');
      expect(cubit.state.errors[AuthField.code], 'Invalid code.');
      when(
        () => repo.startRecovery('user@example.com'),
      ).thenAnswer((_) async => right(replacement));
      await cubit.resend();
      expect(cubit.state.codeSent, isTrue);
      await cubit.verify('correct');
      expect(cubit.state.step, AuthFormStep.password);
      await cubit.reset(password: 'new-password', confirmation: 'new-password');
      expect(cubit.state.step, AuthFormStep.complete);
    },
  );
}
