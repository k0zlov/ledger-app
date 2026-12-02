import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/analytics/data/analytics_provider.dart';
import 'package:ledger/features/analytics/domain/analytics_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class AnalyticsRepositoryImpl implements AnalyticsRepository {
  const AnalyticsRepositoryImpl(this._provider);

  final AnalyticsProvider _provider;

  @override
  Future<Either<Failure, AnalyticsSummary>> getOverview(
    AnalyticsFilter filter,
  ) => runServerpod(() => _provider.getOverview(filter));
}
