import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/dashboard/domain/get_dashboard_overview_use_case.dart';
import 'package:ledger/features/dashboard/view/dashboard_state.dart';
import 'package:ledger_client/ledger_client.dart';

final class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(
    this._getOverview, {
    DateTime Function()? now,
    Stream<UuidValue>? invalidations,
  }) : super(
         DashboardState(
           period: LedgerCalendar.monthOf((now ?? DateTime.now)().toLocal()),
           loading: true,
         ),
       ) {
    _subscription = invalidations?.listen((_) {
      _dirty = true;
      _refreshIfNeeded();
    });
  }

  final GetDashboardOverviewUseCase _getOverview;
  StreamSubscription<UuidValue>? _subscription;
  bool _dirty = false;
  bool _active = true;
  bool _started = false;
  int _request = 0;

  Future<void> initialize() async {
    if (_started || isClosed) return;
    await _load(state.period);
  }

  Future<void> selectPeriod(MonthPeriod period) async {
    if (isClosed || LedgerCalendar.sameMonth(period, state.period)) return;
    await _load(period.copyWith());
  }

  /// Reuse after a successful financial mutation while this branch is mounted.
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
    if (_started && _dirty && _active && !isClosed && !state.loading) {
      unawaited(refresh());
    }
  }

  Future<void> _load(MonthPeriod period, {DashboardSummary? previous}) async {
    _started = true;
    _dirty = false;
    final request = ++_request;
    emit(DashboardState(period: period, loading: true, overview: previous));
    final result = await _getOverview(period);
    if (isClosed || request != _request) return;

    final next = result.match(
      (failure) => DashboardState(
        period: period,
        loading: false,
        overview: previous,
        failure: failure,
      ),
      (overview) => LedgerCalendar.sameMonth(period, overview.period)
          ? DashboardState(period: period, loading: false, overview: overview)
          : DashboardState(
              period: period,
              loading: false,
              overview: previous,
              failure: const ServerFailure(
                'Ledger returned a different reporting month. Try again.',
                reason: 'dashboard.periodMismatch',
              ),
            ),
    );
    emit(next);
    _refreshIfNeeded();
  }

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    await super.close();
    await cancellation;
  }
}
