import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/transactions/data/transaction_provider.dart';
import 'package:ledger/features/transactions/domain/transaction_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class TransactionRepositoryImpl implements TransactionRepository {
  const TransactionRepositoryImpl(this._provider);

  final TransactionProvider _provider;

  @override
  Future<Either<Failure, TransactionPage>> getAll(TransactionFilter filter) =>
      runServerpod(() => _provider.getAll(filter));

  @override
  Future<Either<Failure, TransactionDetails>> get(int id) =>
      runServerpod(() => _provider.get(id));

  @override
  Future<Either<Failure, TransactionDetails>> create(
    CreateTransactionRequest request,
  ) => runServerpod(() => _provider.create(request));

  @override
  Future<Either<Failure, TransactionDetails>> update(
    ({int id, UpdateTransactionRequest request}) input,
  ) => runServerpod(() => _provider.update(input));

  @override
  Future<Either<Failure, Unit>> delete(int id) => runServerpod(() async {
    await _provider.delete(id);
    return unit;
  });
}
