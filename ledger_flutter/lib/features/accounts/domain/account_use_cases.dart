import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/accounts/domain/account_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetAccountUseCase implements UseCase<AccountSummary, int> {
  const GetAccountUseCase(this._repository);

  final AccountRepository _repository;

  @override
  Future<Either<Failure, AccountSummary>> call(int params) =>
      _repository.get(params);
}

final class CreateAccountUseCase
    implements UseCase<AccountSummary, CreateAccountRequest> {
  const CreateAccountUseCase(this._repository);

  final AccountRepository _repository;

  @override
  Future<Either<Failure, AccountSummary>> call(CreateAccountRequest params) =>
      _repository.create(params);
}

final class UpdateAccountUseCase
    implements
        UseCase<AccountSummary, ({int id, UpdateAccountRequest request})> {
  const UpdateAccountUseCase(this._repository);

  final AccountRepository _repository;

  @override
  Future<Either<Failure, AccountSummary>> call(
    ({int id, UpdateAccountRequest request}) params,
  ) => _repository.update(params.id, params.request);
}

final class ArchiveAccountUseCase implements UseCase<AccountSummary, int> {
  const ArchiveAccountUseCase(this._repository);

  final AccountRepository _repository;

  @override
  Future<Either<Failure, AccountSummary>> call(int params) =>
      _repository.archive(params);
}

final class RestoreAccountUseCase implements UseCase<AccountSummary, int> {
  const RestoreAccountUseCase(this._repository);

  final AccountRepository _repository;

  @override
  Future<Either<Failure, AccountSummary>> call(int params) =>
      _repository.restore(params);
}
