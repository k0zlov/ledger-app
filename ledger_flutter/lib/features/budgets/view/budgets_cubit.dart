import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/budgets/domain/budget_use_cases.dart';
import 'package:ledger/features/budgets/view/budgets_state.dart';
import 'package:ledger_client/ledger_client.dart';

final class BudgetsCubit extends Cubit<BudgetsState> {
  BudgetsCubit({
    required this._getOverview,
    required this._delete,
    required this._onMutation,
    MonthPeriod? initialPeriod,
    DateTime Function()? now,
    Stream<UuidValue>? invalidations,
  }) : super(
         BudgetsState(
           period:
               initialPeriod?.copyWith() ??
               LedgerCalendar.monthOf((now ?? DateTime.now)().toLocal()),
         ),
       ) {
    _subscription = invalidations?.listen((_) {
      _dirty = true;
      _refreshIfNeeded();
    });
  }

  final GetBudgetOverviewUseCase _getOverview;
  final DeleteBudgetUseCase _delete;
  final void Function() _onMutation;
  StreamSubscription<UuidValue>? _subscription;
  bool _started = false;
  bool _active = true;
  bool _dirty = false;
  int _request = 0;

  Future<void> initialize() async {
    if (_started || isClosed) return;
    await _load(state.period);
  }

  Future<void> selectPeriod(MonthPeriod period) async {
    if (isClosed || LedgerCalendar.sameMonth(period, state.period)) return;
    await _load(period.copyWith());
  }

  Future<void> refresh() async {
    if (isClosed || (_started && state.loading)) return;
    await _load(state.period, previous: state.overview);
  }

  Future<void> retry() => refresh();

  void setActive(bool active) {
    _active = active;
    _refreshIfNeeded();
  }

  void _refreshIfNeeded() {
    if (_started && _active && _dirty && !isClosed && !state.loading) {
      unawaited(refresh());
    }
  }

  Future<void> _load(MonthPeriod period, {BudgetOverview? previous}) async {
    _started = true;
    _dirty = false;
    final request = ++_request;
    emit(
      BudgetsState(
        period: period,
        overview: previous,
        deleting: state.deleting,
      ),
    );
    final result = await _getOverview(period);
    if (isClosed || request != _request) return;
    final overview = result.getRight().toNullable();
    emit(
      BudgetsState(
        period: period,
        loading: false,
        deleting: state.deleting,
        overview: overview ?? previous,
        failure: result.getLeft().toNullable(),
      ),
    );
    _refreshIfNeeded();
  }

  Future<Failure?> delete(int id) async {
    if (isClosed || state.deleting) return null;
    emit(state.withDeletion(deleting: true));
    final result = await _delete(id);
    if (isClosed) return null;
    emit(state.withDeletion(deleting: false));
    if (result.isRight()) _onMutation();
    return result.getLeft().toNullable();
  }

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    await super.close();
    await cancellation;
  }
}
