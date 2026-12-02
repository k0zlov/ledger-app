import 'dart:async';

import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/controls/ledger_controls.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/features/settings/view/currency_picker.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.settings,
    required this.saving,
    required this.onUpdate,
    required this.onReload,
    required this.onBack,
    required this.onCategories,
    required this.onSignOut,
    this.failure,
    super.key,
  });

  final UserSettings settings;
  final bool saving;
  final Failure? failure;
  final ValueChanged<UpdateUserSettingsRequest> onUpdate;
  final VoidCallback onReload;
  final VoidCallback onBack;
  final VoidCallback onCategories;
  final VoidCallback onSignOut;

  Future<void> _selectCurrency(BuildContext context) async {
    final selected = await LedgerDialog.show<String>(
      context,
      builder: (_) => CurrencyPicker(selected: settings.currency),
    );
    if (context.mounted && selected != null) {
      onUpdate(UpdateUserSettingsRequest(currency: selected));
    }
  }

  Future<void> _showPrivacy(BuildContext context) => LedgerDialog.show<void>(
    context,
    builder: (context) => LedgerDialog(
      title: context.l10n.privacyInformation,
      description: context.l10n.privacyDetails,
      primaryLabel: context.l10n.close,
      onPrimaryPressed: () => Navigator.of(context).pop(),
      content: Text(context.l10n.applicationInformation),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final desktop = LedgerShellLayout.isWide(context);
    final theme = context.ledgerTheme;
    final header = LedgerPageHeader(
      title: l10n.settings,
      subtitle: l10n.manageYourPreferences,
      compact: !desktop,
      onBack: desktop ? null : onBack,
    );
    return LedgerScrollPage(
      scrollKey: const PageStorageKey('settings'),
      mobileHeader: desktop ? null : header,
      refreshLabel: saving ? l10n.savingPreferences : null,
      padding: EdgeInsets.symmetric(
        horizontal: desktop ? 0 : theme.layout.mobilePagePadding,
        vertical: theme.spacing.small,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: desktop ? theme.spacing.xLarge : theme.spacing.medium,
            children: [
              if (desktop) header,
              if (failure case final failure?)
                LedgerErrorState(
                  title: l10n.couldNotSavePreferences,
                  description: context.failureMessage(failure),
                  retryLabel: l10n.reloadPreferences,
                  onRetry: onReload,
                ),
              _SettingsSection(
                title: l10n.general,
                surface: desktop,
                child: _general(context, desktop: desktop),
              ),
              _SettingsSection(
                title: l10n.appearance,
                surface: desktop,
                child: _appearance(context, desktop: desktop),
              ),
              _SettingsSection(
                title: l10n.notifications,
                surface: desktop,
                child: _notifications(context, desktop: desktop),
              ),
              _SettingsSection(
                title: l10n.dataPrivacy,
                surface: desktop,
                child: _data(context, desktop: desktop),
              ),
              _SettingsSection(
                title: l10n.accountManagement,
                surface: desktop,
                trailing: desktop ? _accountActions(context) : null,
                child: desktop
                    ? Text(
                        l10n.manageYourLedgerAccount,
                        style: theme.typography.captionRegular,
                      )
                    : LedgerSurface(child: _accountActions(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _general(BuildContext context, {required bool desktop}) {
    final l10n = context.l10n;
    final gap = context.ledgerTheme.spacing.medium;
    final fields = [
      LedgerSelect<String>(
        label: l10n.language,
        size: desktop ? LedgerInputSize.small : LedgerInputSize.medium,
        value: settings.locale,
        options: const [
          LedgerSelectOption(value: 'en', label: 'English'),
          LedgerSelectOption(value: 'uk', label: 'Українська'),
        ],
        onChanged: (value) =>
            onUpdate(UpdateUserSettingsRequest(locale: value)),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.ledgerTheme.spacing.xXSmall,
        children: [
          LedgerPickerButton(
            label: l10n.defaultCurrency,
            value: settings.currency,
            icon: LedgerIcons.expand,
            size: desktop ? LedgerInputSize.small : LedgerInputSize.medium,
            onPressed: () => unawaited(_selectCurrency(context)),
          ),
          Text(
            l10n.currencyDisplayHelp,
            style: context.ledgerTheme.typography.captionRegular,
          ),
        ],
      ),
      LedgerSelect<DateFormatType>(
        label: l10n.dateFormat,
        size: desktop ? LedgerInputSize.small : LedgerInputSize.medium,
        value: settings.dateFormat,
        options: [
          for (final format in DateFormatType.values)
            LedgerSelectOption(
              value: format,
              label: LedgerCalendar.formatDate(
                DateTime.utc(2026, 3, 5),
                format: format,
                locale: settings.locale,
              ),
            ),
        ],
        onChanged: (value) =>
            onUpdate(UpdateUserSettingsRequest(dateFormat: value)),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => desktop && constraints.maxWidth >= 630
          ? Row(
              spacing: gap,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final field in fields) Expanded(child: field)],
            )
          : Column(
              spacing: gap,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: fields,
            ),
    );
  }

  Widget _appearance(BuildContext context, {required bool desktop}) {
    final l10n = context.l10n;
    final control = LedgerSegmentedControl(
      choices: [
        (value: AppThemeMode.system, label: l10n.system),
        (value: AppThemeMode.light, label: l10n.light),
        (value: AppThemeMode.dark, label: l10n.dark),
      ],
      stretch: true,
      value: settings.theme,
      onChanged: (theme) => onUpdate(UpdateUserSettingsRequest(theme: theme)),
    );
    if (!desktop) return control;
    return LayoutBuilder(
      builder: (context, constraints) {
        final description = _SettingLabel(
          title: l10n.colorTheme,
          description: l10n.chooseHowLedgerAppears,
        );
        final spacing = context.ledgerTheme.spacing.medium;
        if (constraints.maxWidth < 530) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing,
            children: [description, control],
          );
        }
        return Row(
          spacing: spacing,
          children: [
            Expanded(child: description),
            SizedBox(width: 304, child: control),
          ],
        );
      },
    );
  }

  Widget _notifications(BuildContext context, {required bool desktop}) {
    final l10n = context.l10n;
    final theme = context.ledgerTheme;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.small,
      children: [
        _SettingSwitch(
          title: l10n.budgetLimitAlerts,
          description: l10n.budgetAlertHelp,
          value: settings.budgetAlertsEnabled,
          onChanged: (value) =>
              onUpdate(UpdateUserSettingsRequest(budgetAlertsEnabled: value)),
        ),
        if (!desktop) const Divider(height: 1),
        _SettingSwitch(
          title: l10n.monthlyReports,
          description: l10n.monthlyReportHelp,
          value: settings.monthlyReportsEnabled,
          onChanged: (value) =>
              onUpdate(UpdateUserSettingsRequest(monthlyReportsEnabled: value)),
        ),
        if (!desktop) const Divider(height: 1),
        _SettingSwitch(
          title: l10n.forecastUpdates,
          description: l10n.unavailable,
          value: false,
          onChanged: null,
        ),
        Text(
          l10n.notificationDeliveryUnavailable,
          style: theme.typography.captionRegular,
        ),
      ],
    );
    return desktop ? body : LedgerSurface(child: body);
  }

  Widget _data(BuildContext context, {required bool desktop}) {
    final l10n = context.l10n;
    final actions = [
      LedgerButton(
        label: '${l10n.exportTransactions} · ${l10n.unavailable}',
        onPressed: null,
        variant: LedgerButtonVariant.secondary,
      ),
      LedgerButton(
        label: '${l10n.importData} · ${l10n.unavailable}',
        onPressed: null,
        variant: LedgerButtonVariant.secondary,
      ),
      LedgerButton(
        label: l10n.privacyInformation,
        onPressed: () => unawaited(_showPrivacy(context)),
        variant: LedgerButtonVariant.tertiary,
      ),
      LedgerButton(
        label: l10n.manageCategories,
        onPressed: onCategories,
        variant: LedgerButtonVariant.tertiary,
      ),
    ];
    final spacing = context.ledgerTheme.spacing.small;
    return desktop
        ? Wrap(spacing: spacing, runSpacing: spacing, children: actions)
        : LedgerSurface(
            child: Column(
              spacing: spacing,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: actions,
            ),
          );
  }

  Widget _accountActions(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.ledgerTheme.spacing.small;
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        LedgerButton(
          label: l10n.signOut,
          onPressed: onSignOut,
          variant: LedgerButtonVariant.secondary,
        ),
        LedgerButton(
          label: '${l10n.deleteAccount} · ${l10n.unavailable}',
          onPressed: null,
          variant: LedgerButtonVariant.destructive,
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.surface,
    required this.child,
    this.trailing,
  });

  final String title;
  final bool surface;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        style: surface
            ? theme.typography.headingH4
            : theme.typography.headingH6,
      ),
    );
    final body = Column(
      spacing: theme.spacing.small,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [heading, child],
    );
    final actions = trailing;
    if (!surface) return body;
    return LedgerSurface(
      padding: EdgeInsets.all(theme.spacing.xLarge),
      child: actions == null
          ? body
          : LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 660
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: theme.spacing.small,
                      children: [body, actions],
                    )
                  : Row(
                      spacing: theme.spacing.xLarge,
                      children: [
                        Expanded(child: body),
                        actions,
                      ],
                    ),
            ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: context.ledgerTheme.spacing.small,
    children: [
      Expanded(
        child: _SettingLabel(title: title, description: description),
      ),
      LedgerSwitch(value: value, semanticLabel: title, onChanged: onChanged),
    ],
  );
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.xXSmall,
      children: [
        Text(title, style: theme.typography.labelMedium),
        Text(
          description,
          style: theme.typography.captionRegular.copyWith(
            color: theme.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
