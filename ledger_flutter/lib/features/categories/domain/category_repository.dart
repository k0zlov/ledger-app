import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

abstract interface class CategoryRepository {
  Future<Either<Failure, List<Category>>> getAll(
    ({bool includeArchived, CategoryType? type}) query,
  );

  Future<Either<Failure, Category>> get(int id);

  Future<Either<Failure, Category>> create(CreateCategoryRequest request);

  Future<Either<Failure, Category>> update(
    int id,
    UpdateCategoryRequest request,
  );

  Future<Either<Failure, Category>> archive(int id);

  Future<Either<Failure, Category>> restore(int id);
}
