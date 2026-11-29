import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'user_initialization_service.dart';

class UserInitializationEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Creates the signed-in user's Ledger data on first use.
  Future<UserSettings> ensureInitialized(Session session) =>
      UserInitializationService.ensureInitialized(session);
}
