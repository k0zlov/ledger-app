import 'package:intl/intl.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/charts/ledger_charts.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class DashboardBalances extends StatelessWidget {
  const DashboardBalances({
    required this.overview,
    required this.settings,
    required this.desktop,
    super.key,
  });

  final DashboardSummary overview;
  final UserSettings settings;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final spacing = context.ledgerTheme.spacing;
    final financial = overview.financialSummary;
    final net = financial.netCashFlow;
    final netMoney = LedgerMoney.format(
      net,
      currency: settings.currency,
      locale: settings.locale,
    );
    final balance = LedgerKpiCard(
      label: context.l10n.totalBalance,
      amount: overview.totalBalance,
      currency: settings.currency,
      locale: settings.locale,
      prominent: !desktop,
      subtitle: desktop
          ? null
          : context.l10n.signedCashFlow('${net > 0 ? '+' : ''}$netMoney'),
    );
    final income = _card(context.l10n.income, financial.income);
    final expenses = _card(context.l10n.expenses, financial.expenses);
    if (!desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.medium,
        children: [
          balance,
          _row([income, expenses], spacing.small),
        ],
      );
    }
    final cashFlow = _card(context.l10n.netCashFlow, net, signed: true);
    return LayoutBuilder(
      builder: (_, constraints) {
        // Four 224px cards and three gutters are the desktop design minimum.
        if (constraints.maxWidth >= 4 * 224 + 3 * spacing.medium) {
          return _row([balance, income, expenses, cashFlow], spacing.medium);
        }
        return Column(
          spacing: spacing.medium,
          children: [
            _row([balance, income], spacing.medium),
            _row([expenses, cashFlow], spacing.medium),
          ],
        );
      },
    );
  }

  Widget _card(String label, int amount, {bool signed = false}) =>
      LedgerKpiCard(
        label: label,
        amount: amount,
        currency: settings.currency,
        locale: settings.locale,
        compact: !desktop,
        showPositiveSign: signed,
      );

  Widget _row(List<Widget> cards, double gap) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: gap,
    children: [for (final card in cards) Expanded(child: card)],
  );
}

class DashboardCashFlowChart extends StatelessWidget {
  const DashboardCashFlowChart({
    required this.history,
    required this.settings,
    required this.desktop,
    super.key,
  });

  final List<MonthlyCashFlow> history;
  final UserSettings settings;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final months = [...history]
      ..sort((a, b) {
        final year = a.period.year.compareTo(b.period.year);
        return year == 0 ? a.period.month.compareTo(b.period.month) : year;
      });
    final locale = settings.locale;
    final currency = settings.currency;
    final colors = context.ledgerTheme.colors;
    final monthLabel = DateFormat.MMM(locale);
    final labels = [
      for (final month in months) monthLabel.format(_date(month.period)),
    ];
    final income = LedgerChartSeries(
      label: context.l10n.income,
      amounts: [for (final month in months) month.income],
      color: colors.chartPrimary,
    );
    final expenses = LedgerChartSeries(
      label: context.l10n.expenses,
      amounts: [for (final month in months) month.expenses],
      color: colors.chartSecondary,
    );
    final title = desktop
        ? context.l10n.incomeVsExpenses
        : context.l10n.incomeExpenses;

    return LedgerChartPanel(
      title: title,
      subtitle: _range(months),
      compact: !desktop,
      chart: desktop
          ? LedgerBarChart(
              labels: labels,
              series: [income, expenses],
              currency: currency,
              locale: locale,
              semanticsLabel: title,
              emptyLabel: context.l10n.noCashFlowHistory,
            )
          : LedgerLineChart(
              labels: labels,
              series: [expenses, income],
              currency: currency,
              locale: locale,
              compactAxis: true,
              semanticsLabel: title,
              emptyLabel: context.l10n.noCashFlowHistory,
            ),
    );
  }

  String _range(List<MonthlyCashFlow> months) {
    if (months.isEmpty) return settings.currency;
    final start = _date(months.first.period);
    final end = _date(months.last.period);
    final locale = settings.locale;
    final endLabel = DateFormat.yMMMM(locale).format(end);
    if (start == end) return '$endLabel · ${settings.currency}';
    final startLabel = start.year == end.year
        ? DateFormat.MMMM(locale).format(start)
        : DateFormat.yMMM(locale).format(start);
    return '$startLabel–$endLabel · ${settings.currency}';
  }
}

class DashboardSpendingChart extends StatelessWidget {
  const DashboardSpendingChart({
    required this.overview,
    required this.settings,
    super.key,
  });

  final DashboardSummary overview;
  final UserSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final month = _date(overview.period);
    final locale = settings.locale;
    final periodLabel = DateFormat.yMMMM(locale).format(month);
    final monthLabel = DateFormat.MMMM(locale).format(month);
    final percent = NumberFormat.decimalPercentPattern(
      locale: locale,
      decimalDigits: 1,
    );

    return LedgerChartPanel(
      title: context.l10n.spendingByCategory,
      subtitle: '$periodLabel · ${settings.currency}',
      chart: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
              theme.layout.chartPlotHeight +
              theme.spacing.small +
              theme.spacing.medium,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: LedgerDonutChart(
            slices: [
              for (final entry in overview.categoryBreakdown)
                LedgerDonutSlice(
                  label: entry.category.name,
                  amount: entry.amount,
                  color: _categoryColor(entry.category.color),
                  shareLabel: percent.format(entry.percentage / 100),
                ),
            ],
            total: overview.financialSummary.expenses,
            totalLabel: context.l10n.monthExpenses(monthLabel),
            currency: settings.currency,
            locale: locale,
            emptyLabel: context.l10n.noExpenseCategoriesThisMonth,
          ),
        ),
      ),
    );
  }

  static Color? _categoryColor(String hex) {
    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
    return Color(0xff000000 | int.parse(hex.substring(1), radix: 16));
  }
}

DateTime _date(MonthPeriod period) => DateTime.utc(period.year, period.month);
