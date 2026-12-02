import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as idp;
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart'
    as auth;

Failure mapServerpodFailure(Object error) => switch (error) {
  UserProfileValidationException(:final message) => ValidationFailure(
    message,
    reason: 'auth.invalidName',
    field: 'name',
  ),
  AccountException(:final reason, :final message, :final field) => _business(
    switch (reason) {
      AccountErrorReason.invalidInput ||
      AccountErrorReason.balanceOutOfRange => ValidationFailure.new,
      AccountErrorReason.notFound => NotFoundFailure.new,
      AccountErrorReason.archived ||
      AccountErrorReason.nonZeroBalance => ConflictFailure.new,
    },
    'account',
    reason,
    message,
    field,
  ),
  CategoryException(:final reason, :final message, :final field) => _business(
    switch (reason) {
      CategoryErrorReason.invalidInput => ValidationFailure.new,
      CategoryErrorReason.notFound => NotFoundFailure.new,
      CategoryErrorReason.duplicateName ||
      CategoryErrorReason.archived => ConflictFailure.new,
    },
    'category',
    reason,
    message,
    field,
  ),
  TransactionException(:final reason, :final message, :final field) =>
    _business(
      switch (reason) {
        TransactionErrorReason.invalidInput ||
        TransactionErrorReason.invalidReference ||
        TransactionErrorReason.categoryMismatch ||
        TransactionErrorReason.invalidTransfer ||
        TransactionErrorReason.balanceOutOfRange => ValidationFailure.new,
        TransactionErrorReason.notFound => NotFoundFailure.new,
        TransactionErrorReason.archivedReference => ConflictFailure.new,
      },
      'transaction',
      reason,
      message,
      field,
    ),
  BudgetException(:final reason, :final message, :final field) => _business(
    switch (reason) {
      BudgetErrorReason.invalidInput ||
      BudgetErrorReason.invalidCategory ||
      BudgetErrorReason.amountOutOfRange => ValidationFailure.new,
      BudgetErrorReason.notFound => NotFoundFailure.new,
      BudgetErrorReason.archivedCategory ||
      BudgetErrorReason.duplicateBudget => ConflictFailure.new,
    },
    'budget',
    reason,
    message,
    field,
  ),
  ReportingException(:final reason, :final message, :final field) => _business(
    switch (reason) {
      ReportingErrorReason.invalidPeriod ||
      ReportingErrorReason.amountOutOfRange => ValidationFailure.new,
      ReportingErrorReason.accountNotFound => NotFoundFailure.new,
    },
    'reporting',
    reason,
    message,
    field,
  ),
  UserSettingsValidationException(:final message, :final field) =>
    ValidationFailure(message, reason: 'settings.invalidInput', field: field),
  idp.EmailAccountLoginException(:final reason) => switch (reason) {
    idp.EmailAccountLoginExceptionReason.invalidCredentials =>
      const AuthenticationFailure(
        'The email or password is incorrect.',
        reason: 'auth.invalidCredentials',
      ),
    idp.EmailAccountLoginExceptionReason.tooManyAttempts => _tooManyAttempts,
    idp.EmailAccountLoginExceptionReason.unknown => _authenticationUnavailable,
  },
  idp.EmailAccountRequestException(:final reason) => switch (reason) {
    idp.EmailAccountRequestExceptionReason.expired => _expiredCode,
    idp.EmailAccountRequestExceptionReason.invalid => _invalidCode,
    idp.EmailAccountRequestExceptionReason.policyViolation => _policyViolation,
    idp.EmailAccountRequestExceptionReason.tooManyAttempts => _tooManyAttempts,
    idp.EmailAccountRequestExceptionReason.unknown =>
      _authenticationUnavailable,
  },
  idp.EmailAccountPasswordResetException(:final reason) => switch (reason) {
    idp.EmailAccountPasswordResetExceptionReason.expired => _expiredCode,
    idp.EmailAccountPasswordResetExceptionReason.invalid => _invalidCode,
    idp.EmailAccountPasswordResetExceptionReason.policyViolation =>
      _policyViolation,
    idp.EmailAccountPasswordResetExceptionReason.tooManyAttempts =>
      _tooManyAttempts,
    idp.EmailAccountPasswordResetExceptionReason.unknown =>
      _authenticationUnavailable,
  },
  auth.AuthUserBlockedException() => const AuthenticationFailure(
    'This account is blocked.',
    reason: 'auth.blocked',
  ),
  auth.SignInWhileAuthenticatedException() => const ConflictFailure(
    'Sign out before signing in again.',
    reason: 'auth.alreadySignedIn',
  ),
  auth.RefreshTokenExpiredException() ||
  auth.RefreshTokenInvalidSecretException() ||
  auth.RefreshTokenMalformedException() ||
  auth.RefreshTokenNotFoundException() => const AuthenticationFailure(
    'Your session has expired. Sign in again.',
    reason: 'auth.sessionExpired',
  ),
  ServerpodClientNetworkException() ||
  TimeoutException() => const NetworkFailure(
    'Could not connect to Ledger. Check your connection and try again.',
    reason: 'network.unavailable',
  ),
  ServerpodClientUnauthorized() => const AuthenticationFailure(
    'Sign in to continue.',
    reason: 'auth.unauthorized',
  ),
  ServerpodClientForbidden() => const AuthenticationFailure(
    'You do not have access to this action.',
    reason: 'auth.forbidden',
  ),
  ServerpodClientNotFound() => const NotFoundFailure(
    'The requested resource could not be found.',
    reason: 'http.notFound',
  ),
  ServerpodClientBadRequest() => const ValidationFailure(
    'Ledger could not accept this request.',
    reason: 'http.badRequest',
  ),
  ServerpodClientHttpException(statusCode: 409) => const ConflictFailure(
    'The request conflicts with existing data.',
    reason: 'http.conflict',
  ),
  ServerpodClientHttpException(statusCode: 422) => const ValidationFailure(
    'Ledger could not accept this request.',
    reason: 'http.unprocessable',
  ),
  ServerpodClientHttpException(:final statusCode) => ServerFailure(
    'Ledger could not complete this request.',
    reason: 'http.$statusCode',
  ),
  _ => const UnknownFailure(
    'Something went wrong. Try again.',
    reason: 'unknown',
  ),
};

Failure _business(
  Failure Function(String, {required String reason, String? field}) failure,
  String feature,
  Enum reason,
  String message,
  String? field,
) => failure(message, reason: '$feature.${reason.name}', field: field);

const _expiredCode = AuthenticationFailure(
  'This verification code has expired.',
  reason: 'auth.codeExpired',
);
const _invalidCode = AuthenticationFailure(
  'This verification code is invalid.',
  reason: 'auth.invalidCode',
);
const _policyViolation = ValidationFailure(
  'Check the authentication requirements and try again.',
  reason: 'auth.policyViolation',
);
const _tooManyAttempts = AuthenticationFailure(
  'Too many attempts. Try again later.',
  reason: 'auth.tooManyAttempts',
);
const _authenticationUnavailable = ServerFailure(
  'Authentication is unavailable. Try again.',
  reason: 'auth.unavailable',
);

Future<Either<Failure, T>> runServerpod<T>(
  Future<T> Function() operation,
) async {
  try {
    return right(await operation());
  } catch (error) {
    return left(mapServerpodFailure(error));
  }
}
