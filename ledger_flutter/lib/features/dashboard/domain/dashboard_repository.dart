import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

abstract interface class DashboardRepository {
  Future<Either<Failure, DashboardSummary>> getOverview(MonthPeriod period);
}
