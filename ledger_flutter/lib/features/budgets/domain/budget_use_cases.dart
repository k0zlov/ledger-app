import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/budgets/domain/budget_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetBudgetOverviewUseCase
    implements UseCase<BudgetOverview, MonthPeriod> {
  const GetBudgetOverviewUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, BudgetOverview>> call(MonthPeriod params) async =>
      (await _repository.getOverview(params)).flatMap(
        (overview) => LedgerCalendar.sameMonth(overview.period, params)
            ? right(overview)
            : left(
                const ServerFailure(
                  'Ledger returned a different reporting month. Try again.',
                  reason: 'budget.periodMismatch',
                ),
              ),
      );
}

final class GetBudgetUseCase implements UseCase<BudgetSummary, int> {
  const GetBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, BudgetSummary>> call(int params) =>
      _repository.get(params);
}

final class CreateBudgetUseCase
    implements UseCase<BudgetSummary, CreateBudgetRequest> {
  const CreateBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, BudgetSummary>> call(CreateBudgetRequest params) =>
      _repository.create(params);
}

final class UpdateBudgetUseCase
    implements UseCase<BudgetSummary, ({int id, UpdateBudgetRequest request})> {
  const UpdateBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, BudgetSummary>> call(
    ({int id, UpdateBudgetRequest request}) params,
  ) => _repository.update(params.id, params.request);
}

final class DeleteBudgetUseCase implements UseCase<Unit, int> {
  const DeleteBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int params) => _repository.delete(params);
}
