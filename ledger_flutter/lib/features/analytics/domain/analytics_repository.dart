import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

abstract interface class AnalyticsRepository {
  Future<Either<Failure, AnalyticsSummary>> getOverview(AnalyticsFilter filter);
}
