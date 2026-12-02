import 'package:flutter/foundation.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';

@immutable
sealed class AuthState {
  const AuthState();
}

final class AuthRestoring extends AuthState {
  const AuthRestoring();
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.notice});

  final Failure? notice;
}

final class AuthPreparing extends AuthState {
  const AuthPreparing();
}

final class AuthReady extends AuthState {
  const AuthReady(
    this.user, {
    this.savingSettings = false,
    this.settingsFailure,
  });

  final AuthenticatedUser user;
  final bool savingSettings;
  final Failure? settingsFailure;
}

final class AuthSigningOut extends AuthState {
  const AuthSigningOut();
}

enum AuthRetry { restore, initializeUser, signOut }

final class AuthUnavailable extends AuthState {
  const AuthUnavailable(this.failure, this.retry);

  final Failure failure;
  final AuthRetry retry;
}
