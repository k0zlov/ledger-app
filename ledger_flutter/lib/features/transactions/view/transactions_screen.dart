import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/controls/ledger_controls.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/features/transactions/view/transaction_filter_controls.dart';
import 'package:ledger/features/transactions/view/transaction_form_screen.dart';
import 'package:ledger/features/transactions/view/transaction_history_row.dart';
import 'package:ledger/features/transactions/view/transactions_cubit.dart';
import 'package:ledger/features/transactions/view/transactions_state.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    required this.settings,
    required this.onAdd,
    required this.onEdit,
    this.period,
    this.accountId,
    this.categoryId,
    this.handoff,
    super.key,
  });

  final UserSettings settings;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit;
  final MonthPeriod? period;
  final int? accountId;
  final int? categoryId;
  final int? handoff;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _scroll = ScrollController();
  int _routeRevision = 0;
  late final _search = TextEditingController(text: _cubit.state.filter.search);

  TransactionsCubit get _cubit => context.read<TransactionsCubit>();

  @override
  void didUpdateWidget(covariant TransactionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final route = widget;
    final period = route.period;
    if (period?.year == oldWidget.period?.year &&
        period?.month == oldWidget.period?.month &&
        route.accountId == oldWidget.accountId &&
        route.categoryId == oldWidget.categoryId &&
        route.handoff == oldWidget.handoff) {
      return;
    }
    final revision = ++_routeRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || revision != _routeRevision) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _search.clear();
      unawaited(
        _cubit.applyRouteScope(
          period: period,
          accountId: route.accountId,
          categoryId: route.categoryId,
        ),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _chooseFilters(
    TransactionsState state, {
    required bool desktop,
  }) async {
    final selected = await showTransactionFilters(
      context,
      filter: state.filter,
      settings: widget.settings,
      references: state.references,
      compact: !desktop,
    );
    if (!mounted || selected == null) return;
    if (selected.search != state.filter.search) {
      _search.text = selected.search ?? '';
    }
    await _cubit.changeFilters(selected);
  }

  @override
  Widget build(BuildContext context) {
    final desktop = LedgerShellLayout.isWide(context);
    final theme = context.ledgerTheme;
    final header = _header(context, desktop: desktop);
    return BlocBuilder<TransactionsCubit, TransactionsState>(
      builder: (context, state) => LedgerScrollPage(
        scrollKey: const PageStorageKey('transaction-history'),
        controller: _scroll,
        mobileHeader: desktop ? null : header,
        onRefresh: _cubit.refresh,
        refreshLabel: state.load == TransactionListLoad.refresh
            ? context.l10n.refreshingTransactions
            : null,
        padding: EdgeInsets.symmetric(
          horizontal: desktop ? 0 : theme.layout.mobilePagePadding,
          vertical: theme.spacing.small,
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: desktop ? theme.spacing.xLarge : theme.spacing.small,
              children: [
                if (desktop) header,
                _filters(context, state, desktop: desktop),
                if (state.referencesFailure case final failure?)
                  LedgerErrorState(
                    title: context.l10n.couldNotLoadAccountAndCategoryFilters,
                    description: context.failureMessage(failure),
                    retryLabel: context.l10n.tryAgain,
                    onRetry: () => unawaited(_cubit.loadReferences()),
                  ),
                if (!desktop) _listHeader(context, state, desktop: false),
                if (desktop) const SizedBox.shrink(),
              ],
            ),
          ),
          _history(context, state, desktop: desktop),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, {required bool desktop}) {
    final theme = context.ledgerTheme;
    return LedgerPageHeader(
      title: context.l10n.transactions,
      subtitle: desktop
          ? context.l10n.manageAndReviewYourFinancialActivity
          : null,
      compact: !desktop,
      action: desktop
          ? Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: theme.spacing.small,
                runSpacing: theme.spacing.xSmall,
                children: [
                  LedgerButton(
                    label: context.l10n.importReceipt,
                    leadingIcon: LedgerIcons.upload,
                    variant: LedgerButtonVariant.secondary,
                    onPressed: () => unawaited(showReceiptUnavailable(context)),
                  ),
                  LedgerButton(
                    label: context.l10n.addTransaction,
                    leadingIcon: LedgerIcons.add,
                    onPressed: widget.onAdd,
                  ),
                ],
              ),
            )
          : Align(
              alignment: AlignmentDirectional.centerEnd,
              child: LedgerIconButton(
                tooltip: context.l10n.addTransaction,
                icon: LedgerIcons.add,
                onPressed: widget.onAdd,
              ),
            ),
    );
  }

  Widget _filters(
    BuildContext context,
    TransactionsState state, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    final filter = state.filter;
    final search = LedgerTextField(
      controller: _search,
      size: desktop ? LedgerInputSize.small : LedgerInputSize.medium,
      label: desktop ? context.l10n.search : null,
      placeholder: context.l10n.searchTransactions,
      leading: const Icon(LedgerIcons.search),
      onChanged: _cubit.setSearch,
    );
    final period = LedgerPickerButton(
      label: context.l10n.period,
      showLabel: desktop,
      value: transactionPeriodLabel(context, filter, widget.settings),
      leading: desktop ? null : const Icon(LedgerIcons.calendar),
      icon: desktop ? LedgerIcons.calendar : LedgerIcons.expand,
      onPressed: () => unawaited(_chooseFilters(state, desktop: desktop)),
    );
    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.xSmall,
      children: [
        for (final (type, label) in [
          (null, context.l10n.all),
          (TransactionType.expense, context.l10n.expenses),
          (TransactionType.income, context.l10n.income),
          (TransactionType.transfer, context.l10n.transfers),
        ])
          LedgerChip(
            label: label,
            selected: filter.type == type,
            onChanged: (_) => unawaited(_cubit.setType(type)),
          ),
      ],
    );
    if (!desktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.small,
        children: [
          search,
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: chips),
          period,
        ],
      );
    }
    final account = transactionAccountFilter(
      context,
      state.references,
      filter,
      (id) => unawaited(_cubit.changeFilters(filter.copyWith(accountId: id))),
    );
    final category = transactionCategoryFilter(
      context,
      state.references,
      filter,
      (id) => unawaited(_cubit.changeFilters(filter.copyWith(categoryId: id))),
    );
    Widget fields(List<Widget> items, {bool wide = false}) => Row(
      spacing: theme.spacing.medium,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, item) in items.indexed)
          Expanded(flex: wide && i == 0 ? 2 : 1, child: item),
      ],
    );
    return Column(
      spacing: theme.spacing.small,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth >= 900
              ? fields([search, period, account, category], wide: true)
              : Column(
                  spacing: theme.spacing.small,
                  children: [
                    fields([search, period]),
                    fields([account, category]),
                  ],
                ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            chips,
            LedgerButton(
              label: context.l10n.clearFilters,
              size: LedgerButtonSize.small,
              variant: LedgerButtonVariant.tertiary,
              onPressed: () {
                _search.clear();
                unawaited(_cubit.reset());
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _listHeader(
    BuildContext context,
    TransactionsState state, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    return Padding(
      padding: EdgeInsets.only(
        top: desktop ? 0 : theme.spacing.xXSmall,
        bottom: theme.spacing.xSmall,
      ),
      child: Row(
        spacing: theme.spacing.small,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: theme.spacing.xXSmall,
              children: [
                Text(
                  context.l10n.allTransactions,
                  style: desktop
                      ? theme.typography.headingH4
                      : theme.typography.headingH6,
                ),
                if (desktop && (!state.busy || state.items.isNotEmpty))
                  Text(
                    context.l10n.transactionCount(
                      state.items.length,
                      state.totalCount,
                    ),
                    style: theme.typography.bodySmall.copyWith(
                      color: theme.colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          if (desktop)
            SizedBox(
              width: 184,
              child: transactionSortFilter(
                context,
                state.filter.sort,
                (sort) => unawaited(_cubit.setSort(sort)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _history(
    BuildContext context,
    TransactionsState state, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    return DecoratedSliver(
      decoration: BoxDecoration(
        color: theme.colors.cardBackground,
        borderRadius: BorderRadius.circular(theme.radius.card),
        border: Border.all(color: theme.colors.cardBorder),
      ),
      sliver: SliverPadding(
        padding: desktop
            ? EdgeInsets.all(theme.spacing.medium)
            : EdgeInsets.symmetric(vertical: theme.spacing.xSmall),
        sliver: SliverMainAxisGroup(
          slivers: [
            if (desktop)
              SliverToBoxAdapter(
                child: _listHeader(context, state, desktop: true),
              ),
            if (state.failure case final failure?)
              SliverToBoxAdapter(
                child: LedgerErrorState(
                  title: state.paginationFailure
                      ? context.l10n.couldNotLoadMoreTransactions
                      : context.l10n.couldNotLoadTransactions,
                  description: context.failureMessage(failure),
                  retryLabel: context.l10n.tryAgain,
                  onRetry: () => unawaited(_cubit.retry()),
                ),
              )
            else if (state.items.isEmpty)
              SliverToBoxAdapter(
                child: state.load == TransactionListLoad.first
                    ? LedgerLoadingState(
                        label: context.l10n.loadingTransactions,
                      )
                    : LedgerEmptyState(
                        title:
                            state.filter.search != null ||
                                state.filter.type != null ||
                                state.filter.accountId != null ||
                                state.filter.categoryId != null ||
                                state.filter.startDate != null ||
                                state.filter.endDate != null
                            ? context.l10n.noMatchingTransactions
                            : context.l10n.noTransactionsYet,
                        icon: LedgerIcons.transactions,
                      ),
              ),
            SliverList.builder(
              itemCount: state.items.length,
              itemBuilder: (context, index) =>
                  _row(context, state, index, desktop: desktop),
            ),
            if (state.hasMore && !state.paginationFailure)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: theme.spacing.small),
                  child: Center(
                    child: LedgerButton(
                      label: state.load == TransactionListLoad.next
                          ? context.l10n.loading
                          : context.l10n.loadMore,
                      size: LedgerButtonSize.small,
                      variant: LedgerButtonVariant.secondary,
                      onPressed: state.busy
                          ? null
                          : () => unawaited(_cubit.loadMore()),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    TransactionsState state,
    int index, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    final details = state.items[index];
    final date = details.transaction.date;
    final grouped = switch (state.filter.sort) {
      TransactionSort.dateAscending || TransactionSort.dateDescending => true,
      _ => false,
    };
    final heading =
        grouped &&
        (index == 0 || state.items[index - 1].transaction.date != date);
    final id = details.transaction.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!desktop && heading && index != 0)
          Divider(
            height: theme.layout.borderWidth,
            color: theme.colors.divider,
          ),
        if (heading)
          Padding(
            padding: EdgeInsets.fromLTRB(
              desktop ? theme.spacing.xSmall : theme.spacing.small,
              theme.spacing.small,
              theme.spacing.small,
              theme.spacing.xXSmall,
            ),
            child: Semantics(
              container: true,
              header: true,
              child: Text(
                transactionDateLabel(date, widget.settings),
                style: theme.typography.labelSmall.copyWith(
                  color: theme.colors.textSecondary,
                ),
              ),
            ),
          ),
        TransactionHistoryRow(
          details: details,
          settings: widget.settings,
          desktop: desktop,
          showDate: !grouped,
          showAccount: desktop,
          onPressed: id == null ? null : () => widget.onEdit(id),
        ),
      ],
    );
  }
}
