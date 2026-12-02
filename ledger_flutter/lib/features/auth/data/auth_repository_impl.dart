import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/auth/data/auth_provider.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._provider);

  final AuthProvider _provider;

  @override
  UuidValue? get userId => _provider.userId;
  @override
  Stream<UuidValue?> get sessionChanges => _provider.sessionChanges;
  @override
  Stream<UuidValue> get rejectedSessions => _provider.rejectedSessions;

  @override
  Future<Either<Failure, Unit>> restoreSession() =>
      _complete(_provider.restoreSession);

  @override
  Future<Either<Failure, AuthenticatedUser>> initializeUser() =>
      runServerpod(_provider.initializeUser);

  @override
  Future<Either<Failure, Unit>> signOut() async {
    final result = await runServerpod(_provider.signOut);
    return result.flatMap(
      (confirmed) => confirmed
          ? right(unit)
          : left(
              const NetworkFailure(
                'Signed out on this device. Ledger could not confirm server sign-out.',
                reason: 'auth.revocationUnconfirmed',
              ),
            ),
    );
  }

  @override
  Future<Either<Failure, Unit>> signIn(SignInInput input) =>
      _complete(() => _provider.signIn(input));

  @override
  Future<Either<Failure, UuidValue>> startRegistration(String email) =>
      runServerpod(() => _provider.startRegistration(email));

  @override
  Future<Either<Failure, String>> verifyRegistration(VerifyCodeInput input) =>
      runServerpod(() => _provider.verifyRegistration(input));

  @override
  Future<Either<Failure, Unit>> finishRegistration(
    FinishRegistrationInput input,
  ) => _complete(() => _provider.finishRegistration(input));

  @override
  Future<Either<Failure, UuidValue>> startRecovery(String email) =>
      runServerpod(() => _provider.startRecovery(email));

  @override
  Future<Either<Failure, String>> verifyRecovery(VerifyCodeInput input) =>
      runServerpod(() => _provider.verifyRecovery(input));

  @override
  Future<Either<Failure, Unit>> resetPassword(ResetPasswordInput input) =>
      _complete(() => _provider.resetPassword(input));

  Future<Either<Failure, Unit>> _complete(Future<void> Function() action) =>
      runServerpod(() async {
        await action();
        return unit;
      });
}
