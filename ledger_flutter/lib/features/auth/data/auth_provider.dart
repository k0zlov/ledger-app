import 'dart:async';

import 'package:ledger/features/auth/data/ledger_session_storage.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

final class AuthProvider {
  AuthProvider({
    required this._client,
    required this._storage,
    required this.rejectedSessions,
  }) {
    _sessionChanges = StreamController.broadcast(
      onListen: () => _session.authInfoListenable.addListener(_sessionChanged),
      onCancel: () =>
          _session.authInfoListenable.removeListener(_sessionChanged),
    );
  }

  final Client _client;
  final LedgerSessionStorage _storage;
  late final StreamController<UuidValue?> _sessionChanges;
  final Stream<UuidValue> rejectedSessions;

  FlutterAuthSessionManager get _session => _client.auth;
  UuidValue? get userId => _session.authInfo?.authUserId;
  Stream<UuidValue?> get sessionChanges => _sessionChanges.stream;

  void _sessionChanged() {
    _sessionChanges.add(userId);
  }

  Future<void> dispose() => _sessionChanges.close();

  Future<void> restoreSession() async {
    await _session.restore();
    if (!_session.isAuthenticated) return;
    final refresh = await _session.refreshAuthKey(force: true);
    if (refresh == RefreshAuthKeyResult.failedOther) {
      throw TimeoutException('Session validation could not be completed.');
    }
    if (refresh == RefreshAuthKeyResult.failedUnauthorized ||
        !await _client.modules.serverpod_auth_core.status.isSignedIn()) {
      await _session.updateSignedInUser(null);
    }
  }

  Future<AuthenticatedUser> initializeUser() async {
    final owner = userId;
    final settings = await _client.userInitialization.ensureInitialized();
    if (userId != owner) throw ServerpodClientUnauthorized();
    final profile = await _client.modules.serverpod_auth_core.userProfileInfo
        .get();
    if (userId != owner || profile.authUserId != owner) {
      throw ServerpodClientUnauthorized();
    }
    return (profile: profile, settings: settings);
  }

  Future<bool> signOut() => _session.signOutDevice();

  Future<void> signIn(SignInInput input) async {
    final session = await _client.emailIdp.login(
      email: input.email,
      password: input.password,
    );
    await _storage.selectPersistence(remember: input.remember);
    await _session.updateSignedInUser(session);
  }

  Future<UuidValue> startRegistration(String email) =>
      _client.emailIdp.startRegistration(email: email);

  Future<String> verifyRegistration(VerifyCodeInput input) =>
      _client.emailIdp.verifyRegistrationCode(
        accountRequestId: input.id,
        verificationCode: input.code,
      );

  Future<void> finishRegistration(FinishRegistrationInput input) async {
    await _storage.selectPersistence(remember: false);
    final session = await _client.emailIdp.finishRegistration(
      registrationToken: input.token,
      password: input.password,
      fullName: input.name,
    );
    await _session.updateSignedInUser(session);
  }

  Future<UuidValue> startRecovery(String email) =>
      _client.emailIdp.startPasswordReset(email: email);

  Future<String> verifyRecovery(VerifyCodeInput input) =>
      _client.emailIdp.verifyPasswordResetCode(
        passwordResetRequestId: input.id,
        verificationCode: input.code,
      );

  Future<void> resetPassword(ResetPasswordInput input) =>
      _client.emailIdp.finishPasswordReset(
        finishPasswordResetToken: input.token,
        newPassword: input.password,
      );
}
