import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/finance/ledger_finance_rows.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/features/analytics/view/analytics_charts.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class AnalyticsCategories extends StatelessWidget {
  const AnalyticsCategories({
    required this.entries,
    required this.settings,
    required this.onCategory,
    super.key,
  });

  final List<CategoryBreakdown> entries;
  final UserSettings settings;
  final ValueChanged<int> onCategory;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final ordered = entries.toList()
      ..sort((a, b) {
        final amount = b.amount.compareTo(a.amount);
        return amount != 0
            ? amount
            : a.category.name.compareTo(b.category.name);
      });
    final radius = BorderRadius.circular(theme.radius.large);
    return LedgerSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.small,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.l10n.categoryBreakdown,
              style: theme.typography.headingH5,
            ),
          ),
          if (ordered.isEmpty)
            LedgerEmptyState(
              title: context.l10n.noCategorySpending,
              icon: LedgerIcons.category,
            )
          else
            for (final entry in ordered) _row(context, entry, radius),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    CategoryBreakdown entry,
    BorderRadius radius,
  ) {
    final category = entry.category;
    final id = category.id;
    final label = analyticsCategoryLabel(context, category);
    final row = LedgerCategoryRow(
      label: label,
      amount: entry.amount,
      currency: settings.currency,
      locale: settings.locale,
      icon: LedgerIcons.forId(category.icon),
      iconColor: ledgerRecordColor(category.color),
      shareLabel: analyticsPercent(entry.percentage, settings.locale),
      progress: entry.percentage / 100,
      actions: id == null ? null : const Icon(LedgerIcons.forward),
    );
    if (id == null) return row;
    final theme = context.ledgerTheme;
    return Semantics(
      label: context.l10n.viewCategoryExpenses(label),
      button: true,
      child: LedgerInteractive(
        borderRadius: radius,
        onPressed: () => onCategory(id),
        builder: (_, states) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: states.contains(WidgetState.focused)
                  ? theme.colors.focusRing
                  : states.contains(WidgetState.hovered)
                  ? theme.colors.borderStrong
                  : Colors.transparent,
            ),
          ),
          child: ClipRRect(borderRadius: radius, child: row),
        ),
      ),
    );
  }
}
