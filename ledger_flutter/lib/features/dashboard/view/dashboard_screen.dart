import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_month_picker.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/features/dashboard/view/dashboard_activity.dart';
import 'package:ledger/features/dashboard/view/dashboard_cubit.dart';
import 'package:ledger/features/dashboard/view/dashboard_overview.dart';
import 'package:ledger/features/dashboard/view/dashboard_state.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.settings,
    required this.onViewTransactions,
    required this.onAddTransaction,
    required this.onEditTransaction,
    this.onViewBudgets,
    this.onEditBudget,
    super.key,
  });

  final UserSettings settings;
  final ValueChanged<MonthPeriod> onViewTransactions;
  final VoidCallback onAddTransaction;
  final ValueChanged<int> onEditTransaction;
  final ValueChanged<MonthPeriod>? onViewBudgets;
  final ValueChanged<int>? onEditBudget;

  @override
  Widget build(BuildContext context) {
    final desktop = LedgerShellLayout.isWide(context);
    final theme = context.ledgerTheme;
    final cubit = context.read<DashboardCubit>();

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final header = _header(context, state, cubit, desktop: desktop);
        return LedgerScrollPage(
          scrollKey: const PageStorageKey('dashboard-scroll'),
          mobileHeader: desktop ? null : header,
          onRefresh: cubit.refresh,
          refreshLabel: state.refreshing
              ? context.l10n.refreshingDashboard
              : null,
          padding: EdgeInsets.symmetric(
            horizontal: desktop ? 0 : theme.layout.mobilePagePadding,
            vertical: theme.spacing.small,
          ),
          slivers: [
            SliverList.list(
              children: [
                if (desktop) ...[
                  header,
                  SizedBox(height: theme.spacing.xLarge),
                ],
                if (state.failure case final failure?)
                  LedgerErrorState(
                    title: state.overview == null
                        ? context.l10n.couldNotLoadDashboard
                        : context.l10n.couldNotRefreshDashboard,
                    description: context.failureMessage(failure),
                    retryLabel: context.l10n.tryAgain,
                    onRetry: () => unawaited(cubit.retry()),
                  ),
                if (state.overview case final overview?)
                  _content(context, overview, desktop: desktop)
                else if (state.loading)
                  LedgerLoadingState(label: context.l10n.loadingDashboard),
                SizedBox(height: theme.spacing.small),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _header(
    BuildContext context,
    DashboardState state,
    DashboardCubit cubit, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    final date = DateTime.utc(state.period.year, state.period.month);
    final month = DateFormat.yMMMM(settings.locale).format(date);
    void choosePeriod() => unawaited(_choosePeriod(context, state, cubit));

    return LedgerPageHeader(
      title: context.l10n.dashboard,
      subtitle: context.l10n.yourFinancesAtAGlance,
      compact: !desktop,
      action: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: desktop ? theme.spacing.small : theme.spacing.xSmall,
          runSpacing: theme.spacing.xSmall,
          children: desktop
              ? [
                  LedgerButton(
                    label: month,
                    variant: LedgerButtonVariant.secondary,
                    leadingIcon: LedgerIcons.calendar,
                    trailingIcon: LedgerIcons.expand,
                    onPressed: choosePeriod,
                  ),
                  LedgerButton(
                    label: context.l10n.addTransaction,
                    leadingIcon: LedgerIcons.add,
                    onPressed: onAddTransaction,
                  ),
                ]
              : [
                  LedgerIconButton(
                    icon: LedgerIcons.calendar,
                    size: LedgerButtonSize.small,
                    tooltip: context.l10n.monthPickerLabel(month),
                    onPressed: choosePeriod,
                  ),
                  LedgerIconButton(
                    icon: LedgerIcons.add,
                    tooltip: context.l10n.addTransaction,
                    onPressed: onAddTransaction,
                  ),
                ],
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    DashboardSummary overview, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    final cashFlow = DashboardCashFlowChart(
      history: overview.cashFlowHistory,
      settings: settings,
      desktop: desktop,
    );
    final recent = DashboardRecentTransactions(
      transactions: overview.recentTransactions,
      settings: settings,
      desktop: desktop,
      onViewAll: () => onViewTransactions(overview.period),
      onEdit: onEditTransaction,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: desktop ? theme.spacing.xLarge : theme.spacing.medium,
      children: [
        DashboardBalances(
          overview: overview,
          settings: settings,
          desktop: desktop,
        ),
        if (desktop) ...[
          _DashboardColumns(
            first: cashFlow,
            second: DashboardSpendingChart(
              overview: overview,
              settings: settings,
            ),
          ),
          _DashboardColumns(
            first: recent,
            second: DashboardPlanning(
              budgets: overview.budgetPreviews,
              settings: settings,
              onViewAll: onViewBudgets == null
                  ? null
                  : () => onViewBudgets!(overview.period),
              onEdit: onEditBudget,
            ),
          ),
        ] else ...[
          cashFlow,
          recent,
        ],
      ],
    );
  }

  Future<void> _choosePeriod(
    BuildContext context,
    DashboardState state,
    DashboardCubit cubit,
  ) async {
    final selected = await LedgerDialog.show<MonthPeriod>(
      context,
      builder: (context) => LedgerMonthPicker(
        firstMonthInYearOne: 6,
        selected: state.period,
        locale: settings.locale,
        onRefresh: state.loading
            ? null
            : () {
                Navigator.of(context).pop();
                unawaited(cubit.refresh());
              },
      ),
    );
    if (selected != null) await cubit.selectPeriod(selected);
  }
}

class _DashboardColumns extends StatelessWidget {
  const _DashboardColumns({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final gap = context.ledgerTheme.spacing.xLarge;
    return LayoutBuilder(
      builder: (_, constraints) {
        // Both desktop panels need room for their headings and chart labels.
        if (constraints.maxWidth < 2 * 530 + gap) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [first, second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            Expanded(child: first),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
