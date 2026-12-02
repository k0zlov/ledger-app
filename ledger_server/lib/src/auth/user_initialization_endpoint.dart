import 'package:ledger_server/src/auth/user_initialization_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class UserInitializationEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Creates the signed-in user's Ledger data on first use.
  Future<UserSettings> ensureInitialized(Session session) =>
      UserInitializationService.ensureInitialized(session);
}
