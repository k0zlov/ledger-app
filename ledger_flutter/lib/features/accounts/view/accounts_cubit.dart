import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/accounts/domain/account_use_cases.dart';
import 'package:ledger/features/accounts/domain/get_accounts_use_case.dart';
import 'package:ledger/features/accounts/view/accounts_state.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger_client/ledger_client.dart';

final class AccountsCubit extends Cubit<AccountsState> {
  AccountsCubit({
    required this._getAccounts,
    required this._getTransactions,
    required this._archive,
    required this._restore,
    required this._onMutation,
    Stream<UuidValue>? invalidations,
  }) : super(const AccountsState()) {
    _subscription = invalidations?.listen((_) {
      _dirty = true;
      _refreshIfNeeded();
    });
  }

  final GetAccountsUseCase _getAccounts;
  final GetTransactionsUseCase _getTransactions;
  final ArchiveAccountUseCase _archive;
  final RestoreAccountUseCase _restore;
  final void Function() _onMutation;
  StreamSubscription<UuidValue>? _subscription;
  bool _started = false;
  bool _active = true;
  bool _dirty = false;
  bool _refreshing = false;

  Future<void> initialize() async {
    if (_started || isClosed) return;
    _started = true;
    await refresh();
  }

  void setActive(bool active) {
    _active = active;
    _refreshIfNeeded();
  }

  void _refreshIfNeeded() {
    if (_active && _dirty && _started && !_refreshing && !isClosed) {
      unawaited(refresh());
    }
  }

  Future<void> refresh() async {
    if (isClosed || _refreshing) return;
    _refreshing = true;
    _dirty = false;
    emit(
      AccountsState(
        accounts: state.accounts,
        recent: state.recent,
        mutatingId: state.mutatingId,
        hasLoadedActivity: state.hasLoadedActivity,
        hasLoadedAccounts: state.hasLoadedAccounts,
      ),
    );
    await Future.wait([_loadAccounts(), _loadActivity()]);
    _refreshing = false;
    _refreshIfNeeded();
  }

  Future<void> _loadAccounts() async {
    final result = await _getAccounts(true);
    if (isClosed) return;
    emit(
      AccountsState(
        accounts: result.match((_) => state.accounts, List.unmodifiable),
        accountsFailure: result.getLeft().toNullable(),
        loadingAccounts: false,
        recent: state.recent,
        activityFailure: state.activityFailure,
        loadingActivity: state.loadingActivity,
        mutatingId: state.mutatingId,
        hasLoadedActivity: state.hasLoadedActivity,
        hasLoadedAccounts: state.hasLoadedAccounts || result.isRight(),
      ),
    );
  }

  Future<void> _loadActivity() async {
    // Use the existing bounded, date-descending history query.
    final result = await _getTransactions(TransactionFilter(limit: 3));
    if (isClosed) return;
    emit(
      AccountsState(
        accounts: state.accounts,
        accountsFailure: state.accountsFailure,
        loadingAccounts: state.loadingAccounts,
        recent: result.match(
          (_) => state.recent,
          (page) => List.unmodifiable(page.items),
        ),
        activityFailure: result.getLeft().toNullable(),
        loadingActivity: false,
        mutatingId: state.mutatingId,
        hasLoadedActivity: state.hasLoadedActivity || result.isRight(),
        hasLoadedAccounts: state.hasLoadedAccounts,
      ),
    );
  }

  Future<Failure?> setArchived(int id, {required bool archived}) async {
    if (isClosed || state.mutatingId != null) return null;
    _setMutating(id);
    final result = archived ? await _archive(id) : await _restore(id);
    if (isClosed) return null;
    _setMutating(null);
    return result.match((failure) => failure, (_) {
      _onMutation();
      return null;
    });
  }

  void _setMutating(int? id) => emit(
    AccountsState(
      accounts: state.accounts,
      recent: state.recent,
      loadingAccounts: state.loadingAccounts,
      loadingActivity: state.loadingActivity,
      accountsFailure: state.accountsFailure,
      activityFailure: state.activityFailure,
      mutatingId: id,
      hasLoadedActivity: state.hasLoadedActivity,
      hasLoadedAccounts: state.hasLoadedAccounts,
    ),
  );

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    await super.close();
    await cancellation;
  }
}
