import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

abstract interface class AccountRepository {
  Future<Either<Failure, List<AccountSummary>>> getAll(bool includeArchived);

  Future<Either<Failure, AccountSummary>> get(int id);

  Future<Either<Failure, AccountSummary>> create(CreateAccountRequest request);

  Future<Either<Failure, AccountSummary>> update(
    int id,
    UpdateAccountRequest request,
  );

  Future<Either<Failure, AccountSummary>> archive(int id);

  Future<Either<Failure, AccountSummary>> restore(int id);
}
