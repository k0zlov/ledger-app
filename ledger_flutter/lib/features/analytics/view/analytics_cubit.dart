import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/accounts/domain/get_accounts_use_case.dart';
import 'package:ledger/features/analytics/domain/get_analytics_overview_use_case.dart';
import 'package:ledger/features/analytics/view/analytics_state.dart';
import 'package:ledger_client/ledger_client.dart';

final class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit(
    this._getOverview,
    this._getAccounts, {
    DateTime Function()? now,
    Stream<UuidValue>? invalidations,
    Stream<UuidValue>? referenceInvalidations,
  }) : super(
         AnalyticsState(
           filter: AnalyticsFilter(
             period: LedgerCalendar.monthOf((now ?? DateTime.now)().toLocal()),
           ),
         ),
       ) {
    _overviewSubscription = invalidations?.listen((_) {
      _overviewDirty = true;
      _refreshIfNeeded();
    });
    _accountsSubscription = referenceInvalidations?.listen((_) {
      _accountsDirty = true;
      _refreshIfNeeded();
    });
  }

  final GetAnalyticsOverviewUseCase _getOverview;
  final GetAccountsUseCase _getAccounts;
  StreamSubscription<UuidValue>? _overviewSubscription;
  StreamSubscription<UuidValue>? _accountsSubscription;
  bool _started = false;
  bool _active = false;
  bool _overviewDirty = false;
  bool _accountsDirty = false;
  int _revision = 0;

  Future<void> initialize() async {
    if (_started || isClosed) return;
    _started = true;
    await Future.wait([_loadOverview(state.filter), loadAccounts()]);
  }

  void setActive(bool active) {
    _active = active;
    _refreshIfNeeded();
  }

  void selectTab(AnalyticsTab tab) {
    if (isClosed || tab == state.tab) return;
    emit(state.copyWith(tab: tab));
    if (tab != AnalyticsTab.forecast) _refreshIfNeeded();
  }

  Future<void> selectPeriod(MonthPeriod period) async {
    if (isClosed || LedgerCalendar.sameMonth(period, state.period)) return;
    await _changeFilter(state.filter.copyWith(period: period.copyWith()));
  }

  Future<void> selectAccount(int? id) async {
    if (isClosed || id == state.accountId) return;
    if (id != null && !state.accounts.any((account) => account.id == id)) {
      return;
    }
    await _changeFilter(state.filter.copyWith(accountId: id));
  }

  Future<void> refresh() async {
    if (isClosed || state.loading || state.tab == AnalyticsTab.forecast) return;
    await _loadOverview(state.filter);
  }

  Future<void> retry() => refresh();

  Future<void> loadAccounts() async {
    if (isClosed || state.loadingAccounts) return;
    _accountsDirty = false;
    emit(state.copyWith(loadingAccounts: true, clearAccountsFailure: true));
    final result = await _getAccounts(true);
    if (isClosed) return;

    final accounts = result.getRight().toNullable();
    emit(
      state.copyWith(
        loadingAccounts: false,
        accountsFailure: result.getLeft().toNullable(),
        accounts: accounts == null
            ? null
            : List.unmodifiable(accounts.map((summary) => summary.account)),
      ),
    );
    final selected = state.accountId;
    if (accounts != null &&
        selected != null &&
        !state.accounts.any((account) => account.id == selected)) {
      await _resetMissingAccount(selected);
    }
    _refreshIfNeeded();
  }

  Future<void> _resetMissingAccount(int id) async {
    await _changeFilter(
      AnalyticsFilter(period: state.period),
      accountUnavailable: true,
      accounts: List.unmodifiable(
        state.accounts.where((account) => account.id != id),
      ),
    );
  }

  Future<void> _changeFilter(
    AnalyticsFilter filter, {
    bool accountUnavailable = false,
    List<Account>? accounts,
  }) async {
    if (state.tab == AnalyticsTab.forecast ||
        !_active && _started && accountUnavailable) {
      _revision++;
      _overviewDirty = true;
      emit(
        state.copyWith(
          filter: filter,
          accounts: accounts,
          accountUnavailable: accountUnavailable,
          clearOverview: true,
          clearFailure: true,
          loading: false,
        ),
      );
      return;
    }
    await _loadOverview(
      filter,
      filterChanged: true,
      accounts: accounts,
      accountUnavailable: accountUnavailable,
    );
  }

  Future<void> _loadOverview(
    AnalyticsFilter filter, {
    bool filterChanged = false,
    bool? accountUnavailable,
    List<Account>? accounts,
  }) async {
    _overviewDirty = false;
    final revision = ++_revision;
    emit(
      state.copyWith(
        filter: filter,
        accounts: accounts,
        accountUnavailable: accountUnavailable,
        loading: true,
        clearOverview: filterChanged,
        clearFailure: true,
      ),
    );
    final result = await _getOverview(filter);
    if (isClosed || revision != _revision) return;
    final failure = result.getLeft().toNullable();
    if (filter.accountId case final id?
        when failure?.reason == 'reporting.accountNotFound') {
      await _resetMissingAccount(id);
      return;
    }
    emit(
      state.copyWith(
        loading: false,
        overview: result.getRight().toNullable(),
        failure: failure,
      ),
    );
    _refreshIfNeeded();
  }

  void _refreshIfNeeded() {
    if (!_active || isClosed || state.tab == AnalyticsTab.forecast) return;
    if (!_started) {
      unawaited(initialize());
      return;
    }
    if (_accountsDirty && !state.loadingAccounts) unawaited(loadAccounts());
    if (_overviewDirty && !state.loading) unawaited(refresh());
  }

  @override
  Future<void> close() async {
    final overviewCancellation = _overviewSubscription?.cancel();
    final accountsCancellation = _accountsSubscription?.cancel();
    await super.close();
    await overviewCancellation;
    await accountsCancellation;
  }
}
