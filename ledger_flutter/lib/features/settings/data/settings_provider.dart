import 'package:ledger_client/ledger_client.dart';

final class SettingsProvider {
  const SettingsProvider(this._client);
  final Client _client;

  Future<UserSettings> get() => _client.userSettings.get();

  Future<UserSettings> update(UpdateUserSettingsRequest request) =>
      _client.userSettings.update(request);
}
