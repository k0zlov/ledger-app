import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/transactions/domain/get_transaction_references_use_case.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger/features/transactions/view/transactions_state.dart';
import 'package:ledger_client/ledger_client.dart';

final class TransactionsCubit extends Cubit<TransactionsState> {
  TransactionsCubit(
    this._getTransactions,
    this._getReferences, {
    Stream<UuidValue>? invalidations,
    Stream<UuidValue>? referenceInvalidations,
  }) : super(TransactionsState(filter: TransactionFilter(limit: pageSize))) {
    _subscription = invalidations?.listen((_) {
      _dirty = true;
      _refreshIfNeeded();
    });
    _referenceSubscription = referenceInvalidations?.listen((_) {
      _referencesDirty = true;
      _refreshReferencesIfNeeded();
    });
  }

  static const pageSize = 20;
  static const searchDebounce = Duration(milliseconds: 300);

  final GetTransactionsUseCase _getTransactions;
  final GetTransactionReferencesUseCase _getReferences;
  StreamSubscription<UuidValue>? _subscription;
  StreamSubscription<UuidValue>? _referenceSubscription;
  Timer? _searchTimer;
  bool _started = false;
  bool _loadingReferences = false;
  bool _referencesDirty = false;
  bool _active = true;
  bool _dirty = false;
  int _revision = 0;
  int _nextOffset = 0;

  Future<void> initialize({
    MonthPeriod? period,
    int? accountId,
    int? categoryId,
  }) async {
    if (_started || isClosed) return;
    _started = true;
    _setQuery(
      _routeScope(period: period, accountId: accountId, categoryId: categoryId),
    );
    await Future.wait([_load(TransactionListLoad.first), loadReferences()]);
  }

  Future<void> loadReferences() async {
    if (isClosed || _loadingReferences) return;
    _loadingReferences = true;
    _referencesDirty = false;
    final result = await _getReferences(true);
    _loadingReferences = false;
    if (isClosed) return;
    emit(
      result.match(
        (failure) => state.copyWith(
          failure: state.failure,
          paginationFailure: state.paginationFailure,
          referencesFailure: failure,
        ),
        (refs) => state.copyWith(
          failure: state.failure,
          paginationFailure: state.paginationFailure,
          references: refs,
          clearReferencesFailure: true,
        ),
      ),
    );
    _refreshReferencesIfNeeded();
  }

  void _refreshReferencesIfNeeded() {
    if (_started &&
        _active &&
        _referencesDirty &&
        !isClosed &&
        !_loadingReferences) {
      unawaited(loadReferences());
    }
  }

  void setSearch(String search) {
    final normalized = search.trim();
    final query = normalized.isEmpty ? null : normalized;
    if (query == state.filter.search || isClosed) return;
    _setQuery(state.filter.copyWith(search: query));
    _searchTimer = Timer(
      searchDebounce,
      () => unawaited(_load(TransactionListLoad.first)),
    );
  }

  Future<void> setType(TransactionType? type) =>
      changeFilters(state.filter.copyWith(type: type));
  Future<void> setSort(TransactionSort sort) =>
      changeFilters(state.filter.copyWith(sort: sort));
  Future<void> setAccountScope(int? id) => applyRouteScope(accountId: id);

  Future<void> applyRouteScope({
    MonthPeriod? period,
    int? accountId,
    int? categoryId,
  }) => changeFilters(
    _routeScope(period: period, accountId: accountId, categoryId: categoryId),
  );

  TransactionFilter _routeScope({
    MonthPeriod? period,
    int? accountId,
    int? categoryId,
  }) => TransactionFilter(
    type: categoryId == null ? null : TransactionType.expense,
    accountId: accountId,
    categoryId: categoryId,
    startDate: period == null ? null : DateTime.utc(period.year, period.month),
    endDate: period == null
        ? null
        : DateTime.utc(period.year, period.month + 1, 0),
    limit: pageSize,
  );

  Future<void> reset() => applyRouteScope();

  Future<void> changeFilters(TransactionFilter filter) async {
    if (isClosed) return;
    final next = filter.copyWith(
      offset: 0,
      limit: pageSize,
      startDate: filter.startDate == null
          ? null
          : LedgerCalendar.utcDay(filter.startDate!),
      endDate: filter.endDate == null
          ? null
          : LedgerCalendar.utcDay(filter.endDate!),
    );
    if (_sameFilter(state.filter, next)) return;
    _setQuery(next);
    await _load(TransactionListLoad.first);
  }

  void _setQuery(TransactionFilter filter) {
    _searchTimer?.cancel();
    _revision++;
    _nextOffset = 0;
    emit(
      TransactionsState(
        filter: filter,
        references: state.references,
        referencesFailure: state.referencesFailure,
      ),
    );
  }

  Future<void> loadMore() async {
    if (isClosed || state.busy || !state.hasMore) return;
    await _load(TransactionListLoad.next);
  }

  Future<void> refresh() async {
    if (isClosed || state.busy) return;
    await _load(
      state.hasLoaded ? TransactionListLoad.refresh : TransactionListLoad.first,
    );
  }

  Future<void> retry() => state.paginationFailure ? loadMore() : refresh();

  void setActive(bool active) {
    _active = active;
    _refreshIfNeeded();
    _refreshReferencesIfNeeded();
  }

  void _refreshIfNeeded() {
    if (_started && _active && _dirty && !isClosed && !state.busy) {
      unawaited(refresh());
    }
  }

  Future<void> _load(TransactionListLoad load) async {
    if (isClosed) return;
    final last = load == TransactionListLoad.next;
    if (!last) _dirty = false;
    final revision = ++_revision;
    emit(state.copyWith(load: load));
    final page = await _getTransactions(
      state.filter.copyWith(offset: last ? _nextOffset : 0),
    );
    if (isClosed || revision != _revision) return;
    emit(
      page.match(
        (failure) => state.copyWith(
          load: TransactionListLoad.idle,
          failure: failure,
          paginationFailure: last,
        ),
        (result) {
          // Offset tracks rows consumed on the server, including duplicates
          // from offset pagination when the dataset moves between requests.
          _nextOffset = (last ? _nextOffset : 0) + result.items.length;
          final ids = <int>{};
          final items = [
            for (final row in [if (last) ...state.items, ...result.items])
              if (row.transaction.id == null || ids.add(row.transaction.id!))
                row,
          ];
          return state.copyWith(
            items: List.unmodifiable(items),
            hasLoaded: true,
            totalCount: result.totalCount,
            hasMore: result.hasMore,
            load: TransactionListLoad.idle,
          );
        },
      ),
    );
    _refreshIfNeeded();
  }

  @override
  Future<void> close() async {
    _searchTimer?.cancel();
    final cancellation = _subscription?.cancel();
    final referenceCancellation = _referenceSubscription?.cancel();
    await super.close();
    await cancellation;
    await referenceCancellation;
  }

  static bool _sameFilter(TransactionFilter a, TransactionFilter b) =>
      a.search == b.search &&
      a.type == b.type &&
      a.accountId == b.accountId &&
      a.categoryId == b.categoryId &&
      a.startDate == b.startDate &&
      a.endDate == b.endDate &&
      a.sort == b.sort;
}
