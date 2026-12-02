import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/transactions/domain/transaction_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetTransactionsUseCase
    implements UseCase<TransactionPage, TransactionFilter> {
  const GetTransactionsUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Either<Failure, TransactionPage>> call(TransactionFilter params) =>
      _repository.getAll(params);
}

final class GetTransactionUseCase implements UseCase<TransactionDetails, int> {
  const GetTransactionUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Either<Failure, TransactionDetails>> call(int params) =>
      _repository.get(params);
}

final class CreateTransactionUseCase
    implements UseCase<TransactionDetails, CreateTransactionRequest> {
  const CreateTransactionUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Either<Failure, TransactionDetails>> call(
    CreateTransactionRequest params,
  ) => _repository.create(params);
}

final class UpdateTransactionUseCase
    implements
        UseCase<
          TransactionDetails,
          ({int id, UpdateTransactionRequest request})
        > {
  const UpdateTransactionUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Either<Failure, TransactionDetails>> call(
    ({int id, UpdateTransactionRequest request}) params,
  ) => _repository.update(params);
}

final class DeleteTransactionUseCase implements UseCase<Unit, int> {
  const DeleteTransactionUseCase(this._repository);

  final TransactionRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int params) => _repository.delete(params);
}
