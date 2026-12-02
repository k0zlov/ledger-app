import 'package:ledger_server/src/auth/user_initialization_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/settings/supported_currencies.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

class UserSettingsService {
  static Future<UserSettings> get(Session session) async {
    final authUserId = _requireAuthUserId(session);
    final settings = await UserSettings.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId),
    );
    return settings ??
        await UserInitializationService.ensureInitialized(session);
  }

  static Future<UserSettings> update(
    Session session,
    UpdateUserSettingsRequest request,
  ) async {
    final authUserId = _requireAuthUserId(session);
    final currency = request.currency?.trim().toUpperCase();
    final locale = request.locale?.trim().toLowerCase();
    if (currency != null && !supportedCurrencyCodes.contains(currency)) {
      throw UserSettingsValidationException(
        field: 'currency',
        message: 'Choose a supported currency code.',
      );
    }
    if (locale != null && !const {'en', 'uk'}.contains(locale)) {
      throw UserSettingsValidationException(
        field: 'locale',
        message: 'Choose en or uk for the locale.',
      );
    }

    Future<UserSettings?> updateExisting() => session.db.transaction(
      (transaction) async {
        // Read the latest committed preferences after taking the row lock.
        final current = await UserSettings.db.findFirstRow(
          session,
          where: (t) => t.authUserId.equals(authUserId),
          lockMode: LockMode.forUpdate,
          transaction: transaction,
        );
        if (current == null) return null;

        final columns = UserSettings.t.updateTable;
        final changes = [
          if (currency != null && currency != current.currency)
            columns.currency(currency),
          if (locale != null && locale != current.locale)
            columns.locale(locale),
          if (request.theme case final theme? when theme != current.theme)
            columns.theme(theme),
          if (request.dateFormat case final format?
              when format != current.dateFormat)
            columns.dateFormat(format),
          if (request.budgetAlertsEnabled case final enabled?
              when enabled != current.budgetAlertsEnabled)
            columns.budgetAlertsEnabled(enabled),
          if (request.monthlyReportsEnabled case final enabled?
              when enabled != current.monthlyReportsEnabled)
            columns.monthlyReportsEnabled(enabled),
        ];
        if (changes.isEmpty) return current;

        return UserSettings.db.updateById(
          session,
          current.id!,
          columnValues: (t) => [
            ...changes,
            t.updatedAt(DateTime.now().toUtc()),
          ],
          transaction: transaction,
        );
      },
      settings: const TransactionSettings(
        isolationLevel: IsolationLevel.readCommitted,
      ),
    );

    final updated = await updateExisting();
    if (updated != null) return updated;

    await UserInitializationService.ensureInitialized(session);
    final initialized = await updateExisting();
    if (initialized == null) {
      throw StateError('Settings are missing after user initialization.');
    }
    return initialized;
  }

  static UuidValue _requireAuthUserId(Session session) {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw NotAuthorizedException(
        reason: AuthenticationFailureReason.unauthenticated,
      );
    }
    return authUserId;
  }
}
