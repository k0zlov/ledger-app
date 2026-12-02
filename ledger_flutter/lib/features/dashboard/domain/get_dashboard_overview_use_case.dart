import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/dashboard/domain/dashboard_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetDashboardOverviewUseCase
    implements UseCase<DashboardSummary, MonthPeriod> {
  const GetDashboardOverviewUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, DashboardSummary>> call(MonthPeriod params) =>
      _repository.getOverview(params);
}
