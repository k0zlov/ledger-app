import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/accounts/data/account_provider.dart';
import 'package:ledger/features/accounts/domain/account_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class AccountRepositoryImpl implements AccountRepository {
  const AccountRepositoryImpl(this._provider);

  final AccountProvider _provider;

  @override
  Future<Either<Failure, List<AccountSummary>>> getAll(bool includeArchived) =>
      runServerpod(() => _provider.getAll(includeArchived));

  @override
  Future<Either<Failure, AccountSummary>> get(int id) =>
      runServerpod(() => _provider.get(id));

  @override
  Future<Either<Failure, AccountSummary>> create(
    CreateAccountRequest request,
  ) => runServerpod(() => _provider.create(request));

  @override
  Future<Either<Failure, AccountSummary>> update(
    int id,
    UpdateAccountRequest request,
  ) => runServerpod(() => _provider.update(id, request));

  @override
  Future<Either<Failure, AccountSummary>> archive(int id) =>
      runServerpod(() => _provider.archive(id));

  @override
  Future<Either<Failure, AccountSummary>> restore(int id) =>
      runServerpod(() => _provider.restore(id));
}
