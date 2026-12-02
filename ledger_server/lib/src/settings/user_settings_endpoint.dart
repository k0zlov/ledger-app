import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/settings/user_settings_service.dart';
import 'package:serverpod/serverpod.dart';

class UserSettingsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<UserSettings> get(Session session) => UserSettingsService.get(session);

  Future<UserSettings> update(
    Session session,
    UpdateUserSettingsRequest request,
  ) => UserSettingsService.update(session, request);
}
