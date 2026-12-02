import 'package:ledger/features/auth/data/ledger_session_storage.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

Future<Client> createLedgerClient({
  required LedgerSessionStorage storage,
  required void Function(UuidValue) onSessionRejected,
}) async {
  final session = FlutterAuthSessionManager(storage: storage);
  return Client(
      await getServerUrl(),
      onFailedCall: (call, error, _) {
        final auth = session.authInfo;
        if (auth == null ||
            call.methodName != 'refreshAccessToken' ||
            call.arguments['refreshToken'] != auth.refreshToken) {
          return;
        }
        switch (error) {
          case RefreshTokenExpiredException() ||
              RefreshTokenInvalidSecretException() ||
              RefreshTokenMalformedException() ||
              RefreshTokenNotFoundException() ||
              AuthUserBlockedException() ||
              ServerpodClientUnauthorized():
            onSessionRejected(auth.authUserId);
        }
      },
    )
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = session;
}

void closeLedgerClient(Client client) {
  final monitor = client.connectivityMonitor;
  client.connectivityMonitor = null;
  monitor?.dispose();
  client.close();
}
