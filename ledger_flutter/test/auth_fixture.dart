import 'package:ledger/features/auth/data/ledger_session_storage.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger/features/auth/domain/auth_use_cases.dart';
import 'package:ledger/features/auth/view/auth_cubit.dart';
import 'package:ledger/features/settings/domain/settings_repository.dart';
import 'package:ledger/features/settings/domain/settings_use_cases.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:mocktail/mocktail.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSecureStorage extends Mock implements ClientAuthSuccessStorage {}

LedgerSessionStorage emptySessionStorage() {
  final secure = MockSecureStorage();
  when(secure.get).thenAnswer((_) async => null);
  return LedgerSessionStorage(secureStorage: secure);
}

class MockSettingsRepository extends Mock implements SettingsRepository {}

AuthCubit authCubit(AuthRepository repo, {SettingsRepository? settings}) {
  final repository = settings ?? MockSettingsRepository();
  return AuthCubit(
    repository: repo,
    restoreSession: RestoreSession(repo),
    initializeUser: InitializeUser(repo),
    signOut: SignOut(repo),
    getSettings: GetUserSettingsUseCase(repository),
    updateSettings: UpdateUserSettingsUseCase(repository),
  );
}

AuthenticatedUser authUser(
  UuidValue id, {
  AppThemeMode theme = AppThemeMode.dark,
}) => (
  profile: UserProfileModel(
    authUserId: id,
    fullName: 'Ledger Tester',
    email: 'tester@example.com',
  ),
  settings: UserSettings(
    authUserId: id,
    theme: theme,
    updatedAt: DateTime.utc(2026),
  ),
);
