import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/categories/domain/category_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetCategoriesUseCase
    implements
        UseCase<List<Category>, ({bool includeArchived, CategoryType? type})> {
  const GetCategoriesUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<Either<Failure, List<Category>>> call(
    ({bool includeArchived, CategoryType? type}) query,
  ) => _repository.getAll(query);
}
