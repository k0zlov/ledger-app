import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_actions.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:ledger/features/accounts/view/account_form_screen.dart';
import 'package:ledger/features/accounts/view/accounts_cubit.dart';
import 'package:ledger/features/accounts/view/accounts_state.dart';
import 'package:ledger/features/transactions/view/transaction_history_row.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({
    required this.settings,
    required this.onCategories,
    required this.onAdd,
    required this.onEdit,
    required this.onViewTransactions,
    required this.onEditTransaction,
    super.key,
  });

  final UserSettings settings;
  final VoidCallback onCategories;
  final VoidCallback onAdd;
  final ValueChanged<int> onEdit;
  final ValueChanged<int?> onViewTransactions;
  final ValueChanged<int> onEditTransaction;

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  bool _showArchived = false;

  Future<void> _setArchived(Account account, {required bool archived}) async {
    final cubit = context.read<AccountsCubit>();
    final id = account.id;
    if (id == null || cubit.state.mutatingId != null) return;
    if (archived) {
      final confirmed = await confirmRecordArchive(
        context,
        title: context.l10n.archiveAccountQuestion,
        name: account.name,
        explanation: context.l10n.historicalTransactionsWillRemainAvailable,
      );
      if (!confirmed || !mounted) return;
    }
    final failure = await cubit.setArchived(id, archived: archived);
    if (failure == null || !mounted) return;
    await showRecordActionError(
      context,
      title: archived
          ? context.l10n.couldNotArchiveAccount
          : context.l10n.couldNotRestoreAccount,
      description: context.failureMessage(failure),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desktop = LedgerShellLayout.isWide(context);
    final theme = context.ledgerTheme;
    final cubit = context.read<AccountsCubit>();
    final header = _header(context, desktop: desktop);
    return BlocBuilder<AccountsCubit, AccountsState>(
      builder: (context, state) {
        final active = state.active;
        final archived = state.archived;
        final count = NumberFormat.decimalPattern(
          widget.settings.locale,
        ).format(active.length);
        final sectionGap = desktop
            ? theme.spacing.xLarge
            : theme.spacing.medium;
        return LedgerScrollPage(
          scrollKey: const PageStorageKey('accounts-scroll'),
          mobileHeader: desktop ? null : header,
          onRefresh: cubit.refresh,
          refreshLabel:
              (state.loadingAccounts && state.hasLoadedAccounts) ||
                  (state.loadingActivity && state.hasLoadedActivity)
              ? context.l10n.refreshingAccounts
              : null,
          padding: EdgeInsets.symmetric(
            horizontal: desktop ? 0 : theme.layout.mobilePagePadding,
            vertical: theme.spacing.small,
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: sectionGap,
                children: [
                  if (desktop) header,
                  if (state.accountsFailure case final failure?)
                    LedgerErrorState(
                      title: context.l10n.couldNotLoadAccounts,
                      description: context.failureMessage(
                        failure,
                      ),
                      retryLabel: context.l10n.tryAgain,
                      onRetry: () => unawaited(cubit.refresh()),
                    )
                  else if (state.loadingAccounts && !state.hasLoadedAccounts)
                    LedgerLoadingState(
                      label: context.l10n.loadingAccounts,
                    ),
                  if (state.accounts.isNotEmpty ||
                      (state.hasLoadedAccounts &&
                          state.accountsFailure == null))
                    _balance(
                      context,
                      state,
                      count,
                      desktop: desktop,
                    ),
                  LedgerManagementHeading(
                    title: context.l10n.yourAccounts,
                    desktop: desktop,
                    action: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: theme.spacing.xSmall,
                      children: [
                        if (!desktop &&
                            state.hasLoadedAccounts &&
                            state.accountsFailure == null)
                          Text(
                            context.l10n.activeAccountCount(
                              active.length,
                            ),
                            style: theme.typography.captionRegular.copyWith(
                              color: theme.colors.textSecondary,
                            ),
                          ),
                        LedgerRecordMenu(
                          tooltip: context.l10n.manageAccountsAndCategories,
                          items: [
                            LedgerMenuItem(
                              label: context.l10n.manageCategories,
                              onPressed: widget.onCategories,
                            ),
                            LedgerMenuItem(
                              label: _showArchived
                                  ? context.l10n.hideArchivedAccounts
                                  : context.l10n.showArchivedAccounts,
                              onPressed: () => setState(
                                () => _showArchived = !_showArchived,
                              ),
                            ),
                            LedgerMenuItem(
                              label: context.l10n.refreshAccounts,
                              onPressed: () => unawaited(cubit.refresh()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (active.isNotEmpty)
              _cards(active, state, desktop: desktop)
            else if (state.hasLoadedAccounts && state.accountsFailure == null)
              SliverToBoxAdapter(
                child: LedgerSurface(
                  child: LedgerEmptyState(
                    title: context.l10n.noActiveAccounts,
                    icon: LedgerIcons.account,
                    action: LedgerButton(
                      label: context.l10n.addAccount,
                      onPressed: widget.onAdd,
                    ),
                  ),
                ),
              ),
            if (_showArchived) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: sectionGap,
                    bottom: theme.spacing.xSmall,
                  ),
                  child: LedgerManagementHeading(
                    title: context.l10n.archivedAccounts,
                    desktop: desktop,
                  ),
                ),
              ),
              if (archived.isEmpty)
                SliverToBoxAdapter(
                  child: LedgerSurface(
                    child: state.loadingAccounts && !state.hasLoadedAccounts
                        ? LedgerLoadingState(
                            label: context.l10n.loadingArchivedAccounts,
                          )
                        : LedgerEmptyState(
                            title: state.accountsFailure == null
                                ? context.l10n.noArchivedAccounts
                                : context.l10n.archivedAccountsUnavailable,
                          ),
                  ),
                )
              else
                _cards(archived, state, desktop: desktop),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: sectionGap),
                child: _activity(
                  context,
                  state,
                  cubit,
                  desktop: desktop,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _header(BuildContext context, {required bool desktop}) =>
      LedgerPageHeader(
        title: context.l10n.accounts,
        subtitle: context.l10n.manageYourAccountsAndBalances,
        compact: !desktop,
        action: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: desktop
              ? LedgerButton(
                  label: context.l10n.addAccount,
                  leadingIcon: LedgerIcons.add,
                  onPressed: widget.onAdd,
                )
              : LedgerIconButton(
                  icon: LedgerIcons.add,
                  tooltip: context.l10n.addAccount,
                  onPressed: widget.onAdd,
                ),
        ),
      );

  Widget _balance(
    BuildContext context,
    AccountsState state,
    String count, {
    required bool desktop,
  }) {
    final balance = LedgerKpiCard.value(
      label: context.l10n.totalBalance,
      value: LedgerMoney.formatExact(
        state.totalBalance,
        currency: widget.settings.currency,
        locale: widget.settings.locale,
      ),
      prominent: !desktop,
    );
    if (!desktop) return balance;
    return Row(
      spacing: context.ledgerTheme.spacing.medium,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: balance),
        Expanded(
          child: LedgerKpiCard.value(
            label: context.l10n.activeAccounts,
            value: count,
          ),
        ),
      ],
    );
  }

  Widget _cards(
    List<AccountSummary> accounts,
    AccountsState state, {
    required bool desktop,
  }) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final gap = desktop
          ? context.ledgerTheme.spacing.medium
          : context.ledgerTheme.spacing.small;
      final columns = desktop
          ? math.max(
              1,
              math.min(
                3,
                ((constraints.crossAxisExtent + gap) / (245 + gap)).floor(),
              ),
            )
          : 1;
      return SliverList.builder(
        itemCount: (accounts.length + columns - 1) ~/ columns,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : gap),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                for (var column = 0; column < columns; column++)
                  Expanded(
                    child: index * columns + column < accounts.length
                        ? _card(
                            accounts[index * columns + column],
                            state,
                            desktop: desktop,
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _card(
    AccountSummary summary,
    AccountsState state, {
    required bool desktop,
  }) {
    final account = summary.account;
    final id = account.id;
    return LedgerAccountCard(
      name: account.name,
      balance: summary.balance,
      currency: widget.settings.currency,
      locale: widget.settings.locale,
      icon: LedgerIcons.forId(account.icon),
      iconColor: ledgerRecordColor(account.color),
      accountTypeLabel: accountTypeLabel(context, account.type),
      compact: !desktop,
      subtitle: desktop ? context.l10n.availableBalance : null,
      actions: id == null
          ? null
          : LedgerRecordMenu(
              tooltip: context.l10n.recordActions(account.name),
              enabled: state.mutatingId == null,
              items: [
                LedgerMenuItem(
                  label: context.l10n.viewTransactions,
                  onPressed: () => widget.onViewTransactions(id),
                ),
                if (account.isArchived)
                  LedgerMenuItem(
                    label: context.l10n.restoreAccount,
                    onPressed: () =>
                        unawaited(_setArchived(account, archived: false)),
                  )
                else ...[
                  LedgerMenuItem(
                    label: context.l10n.editAccount,
                    onPressed: () => widget.onEdit(id),
                  ),
                  LedgerMenuItem(
                    label: context.l10n.archiveAccount,
                    onPressed: () =>
                        unawaited(_setArchived(account, archived: true)),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _activity(
    BuildContext context,
    AccountsState state,
    AccountsCubit cubit, {
    required bool desktop,
  }) {
    final theme = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.xSmall,
      children: [
        LedgerManagementHeading(
          title: context.l10n.recentAccountActivity,
          desktop: desktop,
          action: LedgerButton(
            label: desktop
                ? context.l10n.viewTransactions
                : context.l10n.viewAll,
            size: LedgerButtonSize.small,
            variant: LedgerButtonVariant.tertiary,
            onPressed: () => widget.onViewTransactions(null),
          ),
        ),
        if (state.activityFailure case final failure?)
          LedgerErrorState(
            title: context.l10n.couldNotLoadRecentActivity,
            description: context.failureMessage(failure),
            retryLabel: context.l10n.tryAgain,
            onRetry: () => unawaited(cubit.refresh()),
          ),
        if (state.loadingActivity && !state.hasLoadedActivity)
          LedgerLoadingState(label: context.l10n.loadingRecentActivity)
        else if (state.recent.isNotEmpty || state.activityFailure == null)
          LedgerSurface(
            padding: EdgeInsets.all(desktop ? theme.spacing.xSmall : 0),
            child: state.recent.isEmpty
                ? LedgerEmptyState(
                    title: context.l10n.noRecentAccountActivity,
                    icon: LedgerIcons.transactions,
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(theme.radius.large),
                    child: Column(
                      children: [
                        for (final details in state.recent)
                          TransactionHistoryRow(
                            details: details,
                            settings: widget.settings,
                            desktop: desktop,
                            showAccount: true,
                            onPressed: details.transaction.id == null
                                ? null
                                : () => widget.onEditTransaction(
                                    details.transaction.id!,
                                  ),
                          ),
                      ],
                    ),
                  ),
          ),
      ],
    );
  }
}
