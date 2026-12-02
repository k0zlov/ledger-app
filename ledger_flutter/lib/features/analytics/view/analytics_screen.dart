import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_month_picker.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/features/analytics/view/analytics_categories.dart';
import 'package:ledger/features/analytics/view/analytics_charts.dart';
import 'package:ledger/features/analytics/view/analytics_cubit.dart';
import 'package:ledger/features/analytics/view/analytics_state.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({
    required this.settings,
    required this.onCategory,
    this.forecastLink = false,
    this.onLeaveForecastLink,
    super.key,
  });

  final UserSettings settings;
  final bool forecastLink;
  final VoidCallback? onLeaveForecastLink;
  final void Function(MonthPeriod period, int? accountId, int categoryId)
  onCategory;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  UserSettings get settings => widget.settings;

  @override
  void initState() {
    super.initState();
    if (widget.forecastLink) _applyForecastLink();
  }

  @override
  void didUpdateWidget(covariant AnalyticsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.forecastLink != widget.forecastLink) _applyForecastLink();
  }

  void _applyForecastLink() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<AnalyticsCubit>();
      if (widget.forecastLink) {
        cubit.selectTab(AnalyticsTab.forecast);
      } else if (cubit.state.tab == AnalyticsTab.forecast) {
        cubit.selectTab(AnalyticsTab.overview);
      }
    });
  }

  Future<void> _pickPeriod(
    BuildContext context,
    AnalyticsCubit cubit,
    MonthPeriod period,
  ) async {
    final next = await LedgerDialog.show<MonthPeriod>(
      context,
      builder: (context) => LedgerMonthPicker(
        selected: period,
        locale: settings.locale,
        firstMonthInYearOne: 6,
        onRefresh: () {
          Navigator.of(context).pop();
          unawaited(cubit.refresh());
        },
      ),
    );
    if (next != null) await cubit.selectPeriod(next);
  }

  @override
  Widget build(BuildContext context) {
    final desktop = LedgerShellLayout.isWide(context);
    final theme = context.ledgerTheme;
    final cubit = context.read<AnalyticsCubit>();
    return BlocBuilder<AnalyticsCubit, AnalyticsState>(
      builder: (context, state) {
        final tabs = _AnalyticsTabs(
          value: state.tab,
          onChanged: (tab) {
            cubit.selectTab(tab);
            if (tab != AnalyticsTab.forecast) {
              widget.onLeaveForecastLink?.call();
            }
          },
        );
        final forecast = state.tab == AnalyticsTab.forecast;
        final filters = forecast ? null : _filters(context, cubit, state);
        final overview = state.overview;
        return LedgerScrollPage(
          scrollKey: const PageStorageKey('analytics-overview'),
          mobileHeader: desktop
              ? null
              : LedgerPageHeader(title: context.l10n.analytics, compact: true),
          onRefresh: forecast ? null : cubit.refresh,
          refreshLabel: !forecast && state.refreshing
              ? context.l10n.refreshingAnalytics
              : null,
          padding: EdgeInsets.symmetric(
            horizontal: desktop ? 0 : theme.layout.mobilePagePadding,
            vertical: theme.spacing.small,
          ),
          slivers: [
            SliverList.list(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: desktop
                      ? theme.spacing.xLarge
                      : theme.spacing.medium,
                  children: [
                    if (desktop)
                      LedgerPageHeader(
                        title: context.l10n.analytics,
                        subtitle: context.l10n.understandYourFinancialTrends,
                        action: filters == null
                            ? null
                            : Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: filters,
                              ),
                      ),
                    tabs,
                    if (forecast)
                      LedgerSurface(
                        child: LedgerEmptyState(
                          title: context.l10n.forecastingIsUnavailable,
                          description: context.l10n.forecastHistoricalHelp,
                          icon: LedgerIcons.analytics,
                        ),
                      )
                    else ...[
                      if (!desktop) ?filters,
                      if (state.accountUnavailable)
                        Text(
                          context.l10n.analyticsAccountUnavailable,
                        ),
                      if (state.accountsFailure case final failure?)
                        LedgerErrorState(
                          title: context.l10n.couldNotLoadAccountFilters,
                          description: context.failureMessage(failure),
                          retryLabel: context.l10n.retryAccounts,
                          onRetry: () => unawaited(cubit.loadAccounts()),
                        ),
                      if (state.failure case final failure?)
                        LedgerErrorState(
                          title: context.l10n.couldNotLoadAnalytics,
                          description: context.failureMessage(failure),
                          retryLabel: context.l10n.tryAgain,
                          onRetry: () => unawaited(cubit.retry()),
                        ),
                      if (overview == null && state.loading)
                        LedgerLoadingState(
                          label: context.l10n.loadingAnalytics,
                        ),
                      if (overview != null)
                        if (state.tab == AnalyticsTab.categories)
                          _CategoryContent(
                            overview: overview,
                            settings: settings,
                            desktop: desktop,
                            onCategory: (id) => widget.onCategory(
                              state.period,
                              state.accountId,
                              id,
                            ),
                          )
                        else
                          _OverviewContent(
                            overview: overview,
                            settings: settings,
                            desktop: desktop,
                          ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _filters(
    BuildContext context,
    AnalyticsCubit cubit,
    AnalyticsState state,
  ) {
    final theme = context.ledgerTheme;
    return Wrap(
      spacing: theme.spacing.small,
      runSpacing: theme.spacing.xSmall,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 224,
          child: LedgerPickerButton(
            label: context.l10n.reportingMonth,
            showLabel: false,
            value: analyticsMonthLabel(state.period, settings.locale),
            leading: const Icon(LedgerIcons.calendar),
            icon: LedgerIcons.expand,
            onPressed: () =>
                unawaited(_pickPeriod(context, cubit, state.period)),
          ),
        ),
        SizedBox(
          width: 224,
          child: LedgerSelect<int>(
            value: state.accountId ?? 0,
            size: LedgerInputSize.small,
            leading: const Icon(LedgerIcons.account),
            onChanged: state.accounts.isEmpty
                ? null
                : (value) =>
                      unawaited(cubit.selectAccount(value == 0 ? null : value)),
            options: [
              LedgerSelectOption(value: 0, label: context.l10n.allAccounts),
              for (final account in state.accounts)
                if (account.id case final id?)
                  LedgerSelectOption(
                    value: id,
                    label: account.isArchived
                        ? context.l10n.archivedName(account.name)
                        : account.name,
                    icon: LedgerIcons.forId(account.icon),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AnalyticsTabs extends StatelessWidget {
  const _AnalyticsTabs({required this.value, required this.onChanged});

  final AnalyticsTab value;
  final ValueChanged<AnalyticsTab> onChanged;

  @override
  Widget build(BuildContext context) => LedgerTabSelector<AnalyticsTab>(
    tabs: [
      (value: AnalyticsTab.overview, label: context.l10n.overview),
      (value: AnalyticsTab.categories, label: context.l10n.categories),
      (value: AnalyticsTab.forecast, label: context.l10n.forecast),
    ],
    value: value,
    onChanged: onChanged,
  );
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({
    required this.overview,
    required this.settings,
    required this.desktop,
  });

  final AnalyticsSummary overview;
  final UserSettings settings;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final summary = AnalyticsKpis(
      overview: overview,
      settings: settings,
      desktop: desktop,
    );
    final distribution = AnalyticsDistribution(
      overview: overview,
      settings: settings,
      desktop: desktop,
    );
    final history = AnalyticsHistory(
      overview: overview,
      settings: settings,
      desktop: desktop,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: desktop ? theme.spacing.xLarge : theme.spacing.medium,
      children: [
        if (desktop)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 960) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: theme.spacing.xLarge,
                  children: [summary, distribution],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: theme.spacing.xLarge,
                children: [
                  Expanded(child: summary),
                  Expanded(child: distribution),
                ],
              );
            },
          )
        else
          summary,
        history,
        if (!desktop) distribution,
      ],
    );
  }
}

class _CategoryContent extends StatelessWidget {
  const _CategoryContent({
    required this.overview,
    required this.settings,
    required this.desktop,
    required this.onCategory,
  });

  final AnalyticsSummary overview;
  final UserSettings settings;
  final bool desktop;
  final ValueChanged<int> onCategory;

  @override
  Widget build(BuildContext context) {
    final spacing = context.ledgerTheme.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: desktop ? spacing.xLarge : spacing.medium,
      children: [
        AnalyticsDistribution(
          overview: overview,
          settings: settings,
          desktop: desktop,
          detail: true,
        ),
        AnalyticsCategories(
          entries: overview.categoryBreakdown,
          settings: settings,
          onCategory: onCategory,
        ),
      ],
    );
  }
}
