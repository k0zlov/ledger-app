import 'package:intl/intl.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/charts/ledger_charts.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

DateTime _monthDate(MonthPeriod period) =>
    DateTime.utc(period.year, period.month);

String analyticsMonthLabel(MonthPeriod period, String locale) =>
    DateFormat.yMMMM(locale).format(_monthDate(period));

String analyticsPercent(double percentage, String locale) =>
    NumberFormat.decimalPercentPattern(
      locale: locale,
      decimalDigits: percentage.isFinite && percentage % 1 != 0 ? 1 : 0,
    ).format(percentage.isFinite ? percentage / 100 : 0);

String analyticsCategoryLabel(BuildContext context, Category category) =>
    category.isArchived
    ? context.l10n.archivedName(category.name)
    : category.name;

class AnalyticsKpis extends StatelessWidget {
  const AnalyticsKpis({
    required this.overview,
    required this.settings,
    required this.desktop,
    super.key,
  });

  final AnalyticsSummary overview;
  final UserSettings settings;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final financial = overview.financialSummary;
    final month = analyticsMonthLabel(overview.period, settings.locale);
    final gap = desktop ? theme.spacing.medium : theme.spacing.small;

    Widget amount(
      String label,
      int value,
      Color? color,
      String description, {
      bool signed = false,
    }) => LedgerKpiCard(
      label: label,
      amount: value,
      currency: settings.currency,
      locale: settings.locale,
      subtitle: desktop ? description : null,
      compact: !desktop,
      showPositiveSign: signed,
      valueColor: color,
    );

    Color? variance(num value) => switch (value) {
      < 0 => theme.colors.expense,
      > 0 => theme.colors.income,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            Expanded(
              child: amount(
                desktop ? context.l10n.totalIncome : context.l10n.income,
                financial.income,
                theme.colors.income,
                month,
              ),
            ),
            Expanded(
              child: amount(
                desktop ? context.l10n.totalExpenses : context.l10n.expenses,
                financial.expenses,
                theme.colors.expense,
                month,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            Expanded(
              child: amount(
                context.l10n.netCashFlow,
                financial.netCashFlow,
                variance(financial.netCashFlow),
                context.l10n.incomeMinusExpenses,
                signed: true,
              ),
            ),
            Expanded(
              child: LedgerKpiCard.value(
                label: context.l10n.savingsRate,
                value: analyticsPercent(financial.savingsRate, settings.locale),
                valueColor: variance(financial.savingsRate),
                subtitle: desktop ? context.l10n.netCashFlowIncome : null,
                compact: !desktop,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AnalyticsHistory extends StatelessWidget {
  const AnalyticsHistory({
    required this.overview,
    required this.settings,
    required this.desktop,
    super.key,
  });

  final AnalyticsSummary overview;
  final UserSettings settings;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final locale = settings.locale;
    final monthFormat = DateFormat.MMM(locale);
    final months = overview.cashFlowHistory.toList()
      ..sort((a, b) => _monthDate(a.period).compareTo(_monthDate(b.period)));
    final labels = [
      for (final month in months) monthFormat.format(_monthDate(month.period)),
    ];
    final end = _monthDate(overview.period);
    final endLabel = DateFormat.yMMMM(locale).format(end);
    final start = months.isEmpty ? end : _monthDate(months.first.period);
    final startLabel =
        (start.year == end.year
                ? DateFormat.MMMM(locale)
                : DateFormat.yMMM(locale))
            .format(start);
    final range = start == end ? endLabel : '$startLabel–$endLabel';
    final currency = settings.currency;
    final income = LedgerChartSeries(
      label: context.l10n.income,
      amounts: [for (final month in months) month.income],
      color: theme.colors.chartPrimary,
    );
    final expenses = LedgerChartSeries(
      label: context.l10n.expenses,
      amounts: [for (final month in months) month.expenses],
      color: theme.colors.chartSecondary,
    );

    final bars = LedgerChartPanel(
      title: context.l10n.incomeVsExpenses,
      subtitle: '$range · $currency',
      compact: !desktop,
      chart: LedgerBarChart(
        labels: labels,
        series: [income, expenses],
        currency: currency,
        locale: locale,
        semanticsLabel: context.l10n.incomeVsExpenses,
        emptyLabel: context.l10n.noCashFlowHistory,
      ),
    );
    final trend = LedgerChartPanel(
      title: context.l10n.spendingTrend,
      subtitle: desktop
          ? context.l10n.historicalExpenses(range)
          : '$range · $currency',
      compact: !desktop,
      chart: LedgerLineChart(
        labels: labels,
        series: [expenses],
        currency: currency,
        locale: locale,
        showLegend: desktop,
        semanticsLabel: context.l10n.spendingTrend,
        emptyLabel: context.l10n.noSpendingHistory,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = desktop ? theme.spacing.xLarge : theme.spacing.medium;
        if (desktop && constraints.maxWidth >= 850) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: gap,
            children: [
              Expanded(child: bars),
              Expanded(child: trend),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: desktop ? [bars, trend] : [trend, bars],
        );
      },
    );
  }
}

class AnalyticsDistribution extends StatelessWidget {
  const AnalyticsDistribution({
    required this.overview,
    required this.settings,
    required this.desktop,
    this.detail = false,
    super.key,
  });

  final AnalyticsSummary overview;
  final UserSettings settings;
  final bool desktop;
  final bool detail;

  @override
  Widget build(BuildContext context) {
    final locale = settings.locale;
    final month = DateFormat.MMMM(locale).format(_monthDate(overview.period));
    return LedgerChartPanel(
      title: desktop && !detail
          ? context.l10n.spendingByCategory
          : context.l10n.expenseDistribution,
      compact: !desktop,
      chart: LedgerDonutChart(
        slices: [
          for (final entry in overview.categoryBreakdown)
            LedgerDonutSlice(
              label: analyticsCategoryLabel(context, entry.category),
              amount: entry.amount,
              color: ledgerRecordColor(entry.category.color),
              shareLabel: analyticsPercent(entry.percentage, locale),
            ),
        ],
        total: overview.financialSummary.expenses,
        totalLabel: context.l10n.monthExpenses(month),
        currency: settings.currency,
        locale: locale,
        emptyLabel: context.l10n.noExpensesForTheseFilters,
      ),
    );
  }
}
