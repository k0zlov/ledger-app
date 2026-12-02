import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/dashboard/data/dashboard_provider.dart';
import 'package:ledger/features/dashboard/domain/dashboard_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._provider);

  final DashboardProvider _provider;

  @override
  Future<Either<Failure, DashboardSummary>> getOverview(MonthPeriod period) =>
      runServerpod(() => _provider.getOverview(period));
}
