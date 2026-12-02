import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/accounts/domain/get_accounts_use_case.dart';
import 'package:ledger/features/categories/domain/get_categories_use_case.dart';
import 'package:ledger_client/ledger_client.dart';

typedef TransactionReferences = ({
  List<Account> accounts,
  List<Category> categories,
});

final class GetTransactionReferencesUseCase
    implements UseCase<TransactionReferences, bool> {
  const GetTransactionReferencesUseCase(this._accounts, this._categories);

  final GetAccountsUseCase _accounts;
  final GetCategoriesUseCase _categories;

  @override
  Future<Either<Failure, TransactionReferences>> call(
    bool includeArchived,
  ) async {
    final (accounts, categories) = await (
      _accounts(includeArchived),
      _categories((includeArchived: includeArchived, type: null)),
    ).wait;
    return accounts.flatMap(
      (values) => categories.map(
        (types) => (
          accounts: List.unmodifiable(values.map((value) => value.account)),
          categories: List.unmodifiable(types),
        ),
      ),
    );
  }
}
