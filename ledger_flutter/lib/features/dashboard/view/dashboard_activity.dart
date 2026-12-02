import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/features/transactions/view/transaction_history_row.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class DashboardRecentTransactions extends StatelessWidget {
  const DashboardRecentTransactions({
    required this.transactions,
    required this.settings,
    required this.desktop,
    required this.onViewAll,
    required this.onEdit,
    super.key,
  });

  final List<TransactionDetails> transactions;
  final UserSettings settings;
  final bool desktop;
  final VoidCallback onViewAll;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: desktop ? theme.spacing.small : theme.spacing.xSmall,
      children: [
        _SectionHeading(
          title: context.l10n.recentTransactions,
          compact: !desktop,
          action: LedgerButton(
            label: context.l10n.viewAll,
            size: LedgerButtonSize.small,
            variant: LedgerButtonVariant.tertiary,
            onPressed: onViewAll,
          ),
        ),
        LedgerSurface(
          padding: EdgeInsets.all(desktop ? theme.spacing.xSmall : 0),
          child: transactions.isEmpty
              ? LedgerEmptyState(
                  title: context.l10n.noTransactionsThisMonth,
                  icon: LedgerIcons.transactions,
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(theme.radius.large),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final details in transactions.take(desktop ? 5 : 4))
                        _transactionRow(details),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _transactionRow(TransactionDetails details) {
    final id = details.transaction.id;
    return TransactionHistoryRow(
      details: details,
      settings: settings,
      desktop: desktop,
      onPressed: id == null ? null : () => onEdit(id),
    );
  }
}

class DashboardPlanning extends StatelessWidget {
  const DashboardPlanning({
    required this.budgets,
    required this.settings,
    this.onViewAll,
    this.onEdit,
    super.key,
  });

  final List<BudgetSummary> budgets;
  final UserSettings settings;
  final VoidCallback? onViewAll;
  final ValueChanged<int>? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.small,
      children: [
        _SectionHeading(
          title: context.l10n.budgetsForecast,
          action: onViewAll == null
              ? null
              : LedgerButton(
                  label: context.l10n.viewAllBudgets,
                  size: LedgerButtonSize.small,
                  variant: LedgerButtonVariant.tertiary,
                  onPressed: onViewAll,
                ),
        ),
        if (budgets.isEmpty)
          LedgerSurface(
            child: LedgerEmptyState(
              title: context.l10n.noBudgetsConfiguredForThisMonth,
              icon: LedgerIcons.budgets,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final gap = theme.spacing.medium;
              final cards = budgets
                  .take(2)
                  .map((summary) => _budgetCard(context, summary))
                  .toList();
              if (cards.length == 1) return cards.single;
              if (constraints.maxWidth < 2 * 224 + gap) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: cards,
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: gap,
                children: [for (final card in cards) Expanded(child: card)],
              );
            },
          ),
        const _ForecastCard(),
      ],
    );
  }

  Widget _budgetCard(BuildContext context, BudgetSummary summary) =>
      LedgerBudgetCard(
        category: summary.category.name,
        icon: LedgerIcons.forId(summary.category.icon),
        iconColor: ledgerRecordColor(summary.category.color),
        spent: summary.spent,
        limit: summary.budget.amount,
        remaining: summary.remaining,
        percentUsed: summary.usagePercentage,
        currency: settings.currency,
        locale: settings.locale,
        compact: true,
        percentLabel: context.l10n.percentUsed,
        remainingLabel: context.l10n.amountRemaining,
        status: ledgerBudgetStatus(summary.usagePercentage),
        onPressed: switch ((summary.budget.id, onEdit)) {
          (final id?, final edit?) => () => edit(id),
          _ => null,
        },
      );
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard();

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return LedgerSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: theme.spacing.small,
          children: [
            Text(
              context.l10n.nextMonthForecast,
              style: theme.typography.labelMedium.copyWith(
                color: theme.colors.textSecondary,
              ),
            ),
            Text(
              context.l10n.forecastUnavailable,
              style: theme.typography.headingH4.copyWith(
                color: theme.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.compact = false,
    this.action,
  });

  final String title;
  final bool compact;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.layout.buttonSmallHeight),
      child: Row(
        spacing: theme.spacing.small,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style:
                    (compact
                            ? theme.typography.headingH6
                            : theme.typography.headingH4)
                        .copyWith(color: theme.colors.textPrimary),
              ),
            ),
          ),
          if (action case final item?)
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: item,
              ),
            ),
        ],
      ),
    );
  }
}
