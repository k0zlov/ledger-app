import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/accounts/domain/account_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetAccountsUseCase implements UseCase<List<AccountSummary>, bool> {
  const GetAccountsUseCase(this._repository);

  final AccountRepository _repository;

  @override
  Future<Either<Failure, List<AccountSummary>>> call(bool includeArchived) =>
      _repository.getAll(includeArchived);
}
