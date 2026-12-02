import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as auth;

final class _Action implements UseCase<Unit, NoParams> {
  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      runServerpod(() async => unit);
}

void main() {
  test(
    'maps generated Ledger errors with readable messages and stable reasons',
    () {
      final inputs = <(Object, Failure)>[
        (
          AccountException(
            reason: AccountErrorReason.nonZeroBalance,
            message: 'Balance is nonzero.',
          ),
          const ConflictFailure(
            'Balance is nonzero.',
            reason: 'account.nonZeroBalance',
          ),
        ),
        (
          CategoryException(
            reason: CategoryErrorReason.duplicateName,
            message: 'Name is taken.',
            field: 'name',
          ),
          const ConflictFailure(
            'Name is taken.',
            reason: 'category.duplicateName',
            field: 'name',
          ),
        ),
        (
          TransactionException(
            reason: TransactionErrorReason.invalidTransfer,
            message: 'Select a destination.',
            field: 'destinationAccountId',
          ),
          const ValidationFailure(
            'Select a destination.',
            reason: 'transaction.invalidTransfer',
            field: 'destinationAccountId',
          ),
        ),
        (
          BudgetException(
            reason: BudgetErrorReason.duplicateBudget,
            message: 'Budget already exists.',
          ),
          const ConflictFailure(
            'Budget already exists.',
            reason: 'budget.duplicateBudget',
          ),
        ),
        (
          ReportingException(
            reason: ReportingErrorReason.accountNotFound,
            message: 'Account not found.',
          ),
          const NotFoundFailure(
            'Account not found.',
            reason: 'reporting.accountNotFound',
          ),
        ),
        (
          UserSettingsValidationException(
            field: 'currency',
            message: 'Choose a supported currency.',
          ),
          const ValidationFailure(
            'Choose a supported currency.',
            reason: 'settings.invalidInput',
            field: 'currency',
          ),
        ),
      ];
      for (final (exception, expected) in inputs) {
        expect(mapServerpodFailure(exception), expected);
      }
    },
  );

  test(
    'maps SDK transport and authentication errors without inspecting their messages',
    () {
      expect(
        mapServerpodFailure(
          const ServerpodClientNetworkException('raw network details'),
        ),
        isA<NetworkFailure>(),
      );
      expect(
        mapServerpodFailure(TimeoutException('timeout')),
        isA<NetworkFailure>(),
      );
      expect(
        mapServerpodFailure(ServerpodClientUnauthorized()),
        isA<AuthenticationFailure>(),
      );
      expect(
        mapServerpodFailure(ServerpodClientNotFound()),
        isA<NotFoundFailure>(),
      );
      expect(
        mapServerpodFailure(ServerpodClientBadRequest()),
        isA<ValidationFailure>(),
      );
      expect(
        mapServerpodFailure(ServerpodClientInternalServerError()),
        isA<ServerFailure>(),
      );
      expect(
        mapServerpodFailure(
          ServerpodClientUnknownHttpException('raw body', 409),
        ),
        isA<ConflictFailure>(),
      );
      expect(
        mapServerpodFailure(
          auth.EmailAccountLoginException(
            reason: auth.EmailAccountLoginExceptionReason.invalidCredentials,
          ),
        ).reason,
        'auth.invalidCredentials',
      );
      expect(
        mapServerpodFailure(
          auth.EmailAccountRequestException(
            reason: auth.EmailAccountRequestExceptionReason.expired,
          ),
        ).reason,
        'auth.codeExpired',
      );
      expect(
        mapServerpodFailure(
          auth.EmailAccountPasswordResetException(
            reason:
                auth.EmailAccountPasswordResetExceptionReason.policyViolation,
          ),
        ),
        isA<ValidationFailure>(),
      );
      expect(
        mapServerpodFailure(auth.RefreshTokenExpiredException()).reason,
        'auth.sessionExpired',
      );
      expect(
        mapServerpodFailure(StateError('private details')),
        const UnknownFailure(
          'Something went wrong. Try again.',
          reason: 'unknown',
        ),
      );
    },
  );

  test(
    'returns typed Right and Left values and supports Unit use cases',
    () async {
      final value = await runServerpod(() async => 42);
      final failed = await runServerpod<int>(
        () async => throw ServerpodClientNotFound(),
      );
      expect(value, right<Failure, int>(42));
      expect(
        failed,
        left<Failure, int>(
          const NotFoundFailure(
            'The requested resource could not be found.',
            reason: 'http.notFound',
          ),
        ),
      );
      expect(await _Action()(NoParams()), right<Failure, Unit>(unit));
    },
  );
}
