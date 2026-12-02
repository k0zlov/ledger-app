import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/display/ledger_display.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/finance/ledger_finance_rows.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_actions.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:ledger/features/budgets/view/budget_view_helpers.dart';
import 'package:ledger/features/budgets/view/budgets_cubit.dart';
import 'package:ledger/features/budgets/view/budgets_state.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({
    required this.settings,
    required this.onCreate,
    required this.onEdit,
    this.period,
    this.handoff,
    super.key,
  });

  final UserSettings settings;
  final ValueChanged<MonthPeriod> onCreate;
  final ValueChanged<int> onEdit;
  final MonthPeriod? period;
  final int? handoff;

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(covariant BudgetsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final period = widget.period;
    final previous = oldWidget.period;
    if (period == null ||
        (previous != null &&
            LedgerCalendar.sameMonth(period, previous) &&
            oldWidget.handoff == widget.handoff)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      unawaited(context.read<BudgetsCubit>().selectPeriod(period));
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _selectPeriod(BudgetsCubit cubit, BudgetsState state) async {
    final selected = await showBudgetMonthPicker(
      context,
      period: state.period,
      locale: widget.settings.locale,
      onRefresh: state.loading
          ? null
          : () {
              Navigator.of(context).pop();
              unawaited(cubit.refresh());
            },
    );
    if (selected != null && mounted) await cubit.selectPeriod(selected);
  }

  Future<void> _delete(BudgetSummary summary) async {
    final id = summary.budget.id;
    final cubit = context.read<BudgetsCubit>();
    if (id == null ||
        cubit.state.deleting ||
        !await confirmBudgetDeletion(context, summary.category.name) ||
        !mounted) {
      return;
    }
    final failure = await cubit.delete(id);
    if (failure == null || !mounted) return;
    await showRecordActionError(
      context,
      title: context.l10n.couldNotDeleteBudget,
      description: context.failureMessage(failure),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desktop = LedgerShellLayout.isWide(context);
    final theme = context.ledgerTheme;
    final cubit = context.read<BudgetsCubit>();
    return BlocBuilder<BudgetsCubit, BudgetsState>(
      builder: (context, state) {
        final overview = state.overview;
        final picker = SizedBox(
          width: desktop ? 224 : 216,
          child: LedgerPickerButton(
            label: context.l10n.reportingMonth,
            showLabel: false,
            value: budgetMonthLabel(state.period, widget.settings.locale),
            leading: const Icon(LedgerIcons.calendar),
            icon: LedgerIcons.expand,
            onPressed: () => unawaited(_selectPeriod(cubit, state)),
          ),
        );
        final header = _header(context, state.period, picker, desktop: desktop);
        return LedgerScrollPage(
          scrollKey: const PageStorageKey('budget-overview'),
          controller: _scroll,
          mobileHeader: desktop ? null : header,
          onRefresh: cubit.refresh,
          refreshLabel: state.refreshing || state.deleting
              ? context.l10n.updatingBudgets
              : null,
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
                  if (desktop)
                    header
                  else
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: picker,
                    ),
                  if (state.failure case final failure?)
                    LedgerErrorState(
                      title: context.l10n.couldNotLoadBudgets,
                      description: context.failureMessage(
                        failure,
                      ),
                      retryLabel: context.l10n.tryAgain,
                      onRetry: () => unawaited(cubit.retry()),
                    ),
                  if (overview == null && state.loading)
                    LedgerLoadingState(
                      label: context.l10n.loadingBudgets,
                    )
                  else if (overview != null) ...[
                    if (desktop)
                      _desktopSummary(context, overview)
                    else
                      _MobileBudgetSummary(
                        overview: overview,
                        settings: widget.settings,
                      ),
                    LedgerManagementHeading(
                      title: context.l10n.categoryBudgets,
                      desktop: desktop,
                    ),
                  ],
                ],
              ),
            ),
            if (overview != null) ...[
              SliverPadding(
                padding: EdgeInsets.only(
                  top: theme.spacing.small,
                ),
                sliver: overview.budgets.isEmpty
                    ? SliverToBoxAdapter(
                        child: LedgerSurface(
                          child: LedgerEmptyState(
                            title: context.l10n.noBudgetsThisMonth,
                            description: overview.totalExpenses == 0
                                ? null
                                : context.l10n.unbudgetedSpendingHelp,
                            icon: LedgerIcons.budgets,
                            action: LedgerButton(
                              label: context.l10n.createBudget,
                              onPressed: () => widget.onCreate(state.period),
                            ),
                          ),
                        ),
                      )
                    : _budgetCards(
                        overview.budgets,
                        state,
                        desktop: desktop,
                      ),
              ),
              if (desktop)
                SliverToBoxAdapter(
                  child: _breakdown(context, overview),
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _header(
    BuildContext context,
    MonthPeriod period,
    Widget picker, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    return LedgerPageHeader(
      title: context.l10n.budgets,
      subtitle: desktop ? context.l10n.trackYourSpendingLimits : null,
      compact: !desktop,
      action: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: desktop
            ? Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: theme.spacing.small,
                runSpacing: theme.spacing.xSmall,
                children: [
                  picker,
                  LedgerButton(
                    label: context.l10n.createBudget,
                    leadingIcon: LedgerIcons.add,
                    onPressed: () => widget.onCreate(period),
                  ),
                ],
              )
            : LedgerIconButton(
                icon: LedgerIcons.add,
                tooltip: context.l10n.createBudget,
                onPressed: () => widget.onCreate(period),
              ),
      ),
    );
  }

  Widget _desktopSummary(BuildContext context, BudgetOverview overview) {
    final theme = context.ledgerTheme;
    final anyOverspending = overview.usagePercentage > 100;
    final cards = [
      _kpi(context.l10n.totalBudget, overview.totalBudget),
      _kpi(context.l10n.totalSpent, overview.totalSpent),
      _kpi(
        context.l10n.remaining,
        overview.remaining,
        color: overview.remaining < 0 ? theme.colors.error : null,
      ),
      LedgerKpiCard.value(
        label: context.l10n.budgetUsage,
        value: ledgerBudgetPercentage(
          overview.usagePercentage,
          widget.settings.locale,
        ),
        valueColor: anyOverspending ? theme.colors.error : null,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth >= 720 ? 4 : 2;
        final gap = theme.spacing.medium;
        final width = (constraints.maxWidth - gap * (count - 1)) / count;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  Widget _kpi(String label, int amount, {Color? color}) => LedgerKpiCard(
    label: label,
    amount: amount,
    currency: widget.settings.currency,
    locale: widget.settings.locale,
    valueColor: color,
  );

  Widget _budgetCards(
    List<BudgetSummary> budgets,
    BudgetsState state, {
    required bool desktop,
  }) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final gap = context.ledgerTheme.spacing.small;
      final columns = desktop
          ? math.min(
              3,
              math.max(1, (constraints.crossAxisExtent / 245).floor()),
            )
          : 1;
      return SliverList.builder(
        itemCount: (budgets.length + columns - 1) ~/ columns,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : gap),
          child: Row(
            spacing: gap,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column++)
                Expanded(
                  child: index * columns + column < budgets.length
                      ? _budgetCard(
                          budgets[index * columns + column],
                          state,
                          desktop: desktop,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _budgetCard(
    BudgetSummary summary,
    BudgetsState state, {
    required bool desktop,
  }) {
    final category = summary.category;
    final id = summary.budget.id;
    return LedgerBudgetCard(
      category: category.isArchived
          ? context.l10n.archivedName(category.name)
          : category.name,
      icon: LedgerIcons.forId(category.icon),
      iconColor: ledgerRecordColor(category.color),
      spent: summary.spent,
      limit: summary.budget.amount,
      remaining: summary.remaining,
      percentUsed: summary.usagePercentage,
      currency: widget.settings.currency,
      locale: widget.settings.locale,
      compact: !desktop,
      percentLabel: context.l10n.percentUsed,
      remainingLabel: context.l10n.amountRemaining,
      status: ledgerBudgetStatus(summary.usagePercentage),
      actions: id == null
          ? null
          : LedgerRecordMenu(
              tooltip: context.l10n.budgetActions(category.name),
              enabled: !state.deleting,
              items: [
                LedgerMenuItem(
                  label: context.l10n.editBudget,
                  onPressed: () => widget.onEdit(id),
                ),
                LedgerMenuItem(
                  label: context.l10n.deleteBudget,
                  destructive: true,
                  onPressed: () => unawaited(_delete(summary)),
                ),
              ],
            ),
    );
  }

  Widget _breakdown(BuildContext context, BudgetOverview overview) {
    final theme = context.ledgerTheme;
    final date = DateTime.utc(overview.period.year, overview.period.month);
    final month = DateFormat.MMMM(widget.settings.locale).format(date);
    final total = LedgerMoney.format(
      overview.totalExpenses,
      currency: widget.settings.currency,
      locale: widget.settings.locale,
    );
    return Padding(
      padding: EdgeInsets.only(top: theme.spacing.xLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.xSmall,
        children: [
          LedgerManagementHeading(
            title: context.l10n.spendingByCategory,
            desktop: true,
          ),
          Text(
            context.l10n.expenseDistributionDetail(month, total),
            style: theme.typography.captionRegular.copyWith(
              color: theme.colors.textSecondary,
            ),
          ),
          LedgerSurface(
            padding: EdgeInsets.all(theme.spacing.xSmall),
            child: overview.categoryBreakdown.isEmpty
                ? LedgerEmptyState(
                    title: context.l10n.noExpensesThisMonth,
                    icon: LedgerIcons.category,
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final rows = overview.categoryBreakdown;
                      if (constraints.maxWidth < 720) {
                        return _categoryRows(rows);
                      }
                      final split = (rows.length + 1) ~/ 2;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: theme.spacing.medium,
                        children: [
                          Expanded(child: _categoryRows(rows.take(split))),
                          Expanded(child: _categoryRows(rows.skip(split))),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categoryRows(Iterable<CategoryBreakdown> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final row in rows)
        LedgerCategoryRow(
          label: row.category.name,
          amount: row.amount,
          currency: widget.settings.currency,
          locale: widget.settings.locale,
          icon: LedgerIcons.forId(row.category.icon),
          iconColor: ledgerRecordColor(row.category.color),
          shareLabel: ledgerBudgetPercentage(
            row.percentage,
            widget.settings.locale,
          ),
        ),
    ],
  );
}

class _MobileBudgetSummary extends StatelessWidget {
  const _MobileBudgetSummary({required this.overview, required this.settings});

  final BudgetOverview overview;
  final UserSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final percent = ledgerBudgetPercentage(
      overview.usagePercentage,
      settings.locale,
    );
    final progress = switch (ledgerBudgetStatus(overview.usagePercentage)) {
      LedgerBudgetStatus.onTrack => LedgerProgressState.normal,
      LedgerBudgetStatus.atLimit ||
      LedgerBudgetStatus.approachingLimit => LedgerProgressState.warning,
      LedgerBudgetStatus.exceeded => LedgerProgressState.exceeded,
    };
    return LedgerSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.small,
        children: [
          _stat(
            context,
            context.l10n.totalSpent,
            overview.totalSpent,
            large: true,
          ),
          Row(
            spacing: theme.spacing.small,
            children: [
              Expanded(
                child: _stat(
                  context,
                  context.l10n.totalBudget,
                  overview.totalBudget,
                ),
              ),
              Expanded(
                child: _stat(
                  context,
                  context.l10n.remaining,
                  overview.remaining,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: theme.spacing.xXSmall,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.budgetUsed,
                    style: theme.typography.captionRegular.copyWith(
                      color: theme.colors.textSecondary,
                    ),
                  ),
                  Text(percent, style: theme.typography.captionRegular),
                ],
              ),
              LedgerProgressIndicator(
                value: overview.usagePercentage / 100,
                state: progress,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    String label,
    int amount, {
    bool large = false,
  }) {
    final theme = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.xXSmall,
      children: [
        Text(
          label,
          style:
              (large
                      ? theme.typography.labelMedium
                      : theme.typography.captionRegular)
                  .copyWith(color: theme.colors.textSecondary),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            LedgerMoney.format(
              amount,
              currency: settings.currency,
              locale: settings.locale,
            ),
            style:
                (large
                        ? theme.typography.numberHero
                        : theme.typography.headingH4)
                    .copyWith(
                      color: amount < 0
                          ? theme.colors.error
                          : theme.colors.textPrimary,
                    ),
          ),
        ),
      ],
    );
  }
}
