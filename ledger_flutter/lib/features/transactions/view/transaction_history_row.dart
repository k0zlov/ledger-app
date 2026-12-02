import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/finance/ledger_finance_rows.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class TransactionHistoryRow extends StatelessWidget {
  const TransactionHistoryRow({
    required this.details,
    required this.settings,
    required this.desktop,
    required this.onPressed,
    this.showDate = true,
    this.showAccount = false,
    super.key,
  });

  final TransactionDetails details;
  final UserSettings settings;
  final bool desktop;
  final bool showDate;
  final bool showAccount;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final row = details.transaction;
    final description = row.description?.trim();
    final category = details.category;
    final destination = details.destinationAccount;
    final type = switch (row.type) {
      TransactionType.income => context.l10n.income,
      TransactionType.expense => context.l10n.expense,
      TransactionType.transfer => context.l10n.transfer,
    };
    final account = details.account.name;
    final subtitle = destination == null
        ? [category?.name ?? type, if (showAccount) account].join(' · ')
        : '$account → ${destination.name}';
    final child = LedgerTransactionRow(
      title: description == null || description.isEmpty
          ? category?.name ?? type
          : description,
      type: row.type,
      amount: row.amount,
      currency: settings.currency,
      locale: settings.locale,
      category: subtitle,
      dateLabel: showDate
          ? LedgerCalendar.formatDate(
              row.date,
              format: settings.dateFormat,
              locale: settings.locale,
            )
          : null,
      icon: category == null ? null : LedgerIcons.forId(category.icon),
      iconAccent: category == null ? null : ledgerRecordColor(category.color),
      compact: desktop,
      preferInlineAmount: true,
      backgroundColor: onPressed == null ? null : Colors.transparent,
    );
    if (onPressed == null) return child;
    final theme = context.ledgerTheme;
    final radius = BorderRadius.circular(theme.radius.medium);
    return LedgerInteractive(
      onPressed: onPressed,
      borderRadius: radius,
      builder: (context, states) => AnimatedContainer(
        duration: ledgerAnimationDuration(context),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: states.contains(WidgetState.pressed)
              ? theme.colors.surfaceSelected
              : states.contains(WidgetState.hovered)
              ? theme.colors.cardBackgroundHover
              : null,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? theme.colors.focusRing
                : Colors.transparent,
            width: theme.layout.borderWidth,
          ),
        ),
        child: child,
      ),
    );
  }
}
