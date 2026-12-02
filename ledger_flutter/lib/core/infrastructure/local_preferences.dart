import 'package:ledger_client/ledger_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache for non-sensitive display preferences. The server remains authoritative.
final class LocalPreferences {
  const LocalPreferences({required this._preferences});

  static const _themeKey = 'ledger.theme_mode';
  final SharedPreferences _preferences;

  AppThemeMode get themeMode =>
      AppThemeMode.values.asNameMap()[_preferences.getString(_themeKey)] ??
      AppThemeMode.system;

  Future<bool> cacheThemeMode(AppThemeMode mode) =>
      _preferences.setString(_themeKey, mode.name);
}
