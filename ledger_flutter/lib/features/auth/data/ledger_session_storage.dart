import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

/// Keeps unchecked sessions in memory, including their rotated credentials.
final class LedgerSessionStorage implements ClientAuthSuccessStorage {
  LedgerSessionStorage({ClientAuthSuccessStorage? secureStorage})
    : _secure = secureStorage ?? _platformStorage();

  static ClientAuthSuccessStorage _platformStorage() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) {
      return SecureClientAuthSuccessStorage();
    }
    // Ledger's macOS build uses the app-local Keychain without Keychain Sharing.
    return SecureClientAuthSuccessStorage(
      secureStorage: const FlutterSecureStorage(
        mOptions: MacOsOptions(usesDataProtectionKeychain: false),
      ),
    );
  }

  final ClientAuthSuccessStorage _secure;
  bool _remember = true;
  AuthSuccess? _temporary;

  Future<void> selectPersistence({required bool remember}) async {
    // Some platform stores can read an absent key but fail to delete it.
    if (!remember && await _readSecureSession() != null) {
      await _secure.set(null);
    }
    _temporary = null;
    _remember = remember;
  }

  @override
  Future<AuthSuccess?> get() async =>
      _remember ? _readSecureSession() : _temporary;

  Future<AuthSuccess?> _readSecureSession() async {
    if (_secure case final CachedClientAuthSuccessStorage cached) {
      await cached.clearCache();
    }
    return _secure.get();
  }

  @override
  Future<void> set(AuthSuccess? authInfo) async {
    if (_remember) {
      await _secure.set(authInfo);
    } else {
      _temporary = authInfo;
    }
  }
}
