import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

abstract interface class BudgetRepository {
  Future<Either<Failure, BudgetOverview>> getOverview(MonthPeriod period);
  Future<Either<Failure, BudgetSummary>> get(int id);
  Future<Either<Failure, BudgetSummary>> create(CreateBudgetRequest request);
  Future<Either<Failure, BudgetSummary>> update(
    int id,
    UpdateBudgetRequest request,
  );
  Future<Either<Failure, Unit>> delete(int id);
}
