import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

@immutable
final class BudgetsState extends Equatable {
  const BudgetsState({
    required this.period,
    this.loading = true,
    this.overview,
    this.failure,
    this.deleting = false,
  });

  final MonthPeriod period;
  final bool loading;
  final BudgetOverview? overview;
  final Failure? failure;
  final bool deleting;

  bool get refreshing => loading && overview != null;

  BudgetsState withDeletion({required bool deleting}) => BudgetsState(
    period: period,
    loading: loading,
    overview: overview,
    failure: failure,
    deleting: deleting,
  );

  @override
  List<Object?> get props => [
    period.year,
    period.month,
    loading,
    overview,
    failure,
    deleting,
  ];
}
