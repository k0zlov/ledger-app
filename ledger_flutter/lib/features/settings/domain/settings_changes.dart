import 'package:ledger_client/ledger_client.dart';

/// Compares queued edits with the last confirmed preferences before sending.
UpdateUserSettingsRequest? settingsChanges(
  UserSettings current,
  UpdateUserSettingsRequest requested,
) {
  final changes = UpdateUserSettingsRequest(
    currency: requested.currency == current.currency
        ? null
        : requested.currency,
    locale: requested.locale == current.locale ? null : requested.locale,
    theme: requested.theme == current.theme ? null : requested.theme,
    dateFormat: requested.dateFormat == current.dateFormat
        ? null
        : requested.dateFormat,
    budgetAlertsEnabled:
        requested.budgetAlertsEnabled == current.budgetAlertsEnabled
        ? null
        : requested.budgetAlertsEnabled,
    monthlyReportsEnabled:
        requested.monthlyReportsEnabled == current.monthlyReportsEnabled
        ? null
        : requested.monthlyReportsEnabled,
  );
  return changes.currency != null ||
          changes.locale != null ||
          changes.theme != null ||
          changes.dateFormat != null ||
          changes.budgetAlertsEnabled != null ||
          changes.monthlyReportsEnabled != null
      ? changes
      : null;
}
