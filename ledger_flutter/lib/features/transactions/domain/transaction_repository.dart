import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

abstract interface class TransactionRepository {
  Future<Either<Failure, TransactionPage>> getAll(TransactionFilter filter);
  Future<Either<Failure, TransactionDetails>> get(int id);
  Future<Either<Failure, TransactionDetails>> create(
    CreateTransactionRequest request,
  );
  Future<Either<Failure, TransactionDetails>> update(
    ({int id, UpdateTransactionRequest request}) input,
  );
  Future<Either<Failure, Unit>> delete(int id);
}
