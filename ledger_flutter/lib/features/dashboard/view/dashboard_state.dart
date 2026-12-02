import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

@immutable
final class DashboardState extends Equatable {
  const DashboardState({
    required this.period,
    required this.loading,
    this.overview,
    this.failure,
  });

  final MonthPeriod period;
  final bool loading;
  final DashboardSummary? overview;
  final Failure? failure;

  bool get refreshing => loading && overview != null;

  @override
  List<Object?> get props => [
    period.year,
    period.month,
    loading,
    overview,
    failure,
  ];
}
