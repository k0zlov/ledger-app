import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/budgets/data/budget_provider.dart';
import 'package:ledger/features/budgets/domain/budget_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._provider);

  final BudgetProvider _provider;

  @override
  Future<Either<Failure, BudgetOverview>> getOverview(MonthPeriod period) =>
      runServerpod(() => _provider.getOverview(period));

  @override
  Future<Either<Failure, BudgetSummary>> get(int id) =>
      runServerpod(() => _provider.get(id));

  @override
  Future<Either<Failure, BudgetSummary>> create(CreateBudgetRequest request) =>
      runServerpod(() => _provider.create(request));

  @override
  Future<Either<Failure, BudgetSummary>> update(
    int id,
    UpdateBudgetRequest request,
  ) => runServerpod(() => _provider.update(id, request));

  @override
  Future<Either<Failure, Unit>> delete(int id) => runServerpod(() async {
    await _provider.delete(id);
    return unit;
  });
}
