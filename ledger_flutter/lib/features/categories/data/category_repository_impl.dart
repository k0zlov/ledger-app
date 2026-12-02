import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/infrastructure/serverpod_failures.dart';
import 'package:ledger/features/categories/data/category_provider.dart';
import 'package:ledger/features/categories/domain/category_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._provider);

  final CategoryProvider _provider;

  @override
  Future<Either<Failure, List<Category>>> getAll(
    ({bool includeArchived, CategoryType? type}) query,
  ) => runServerpod(() => _provider.getAll(query));

  @override
  Future<Either<Failure, Category>> get(int id) =>
      runServerpod(() => _provider.get(id));

  @override
  Future<Either<Failure, Category>> create(CreateCategoryRequest request) =>
      runServerpod(() => _provider.create(request));

  @override
  Future<Either<Failure, Category>> update(
    int id,
    UpdateCategoryRequest request,
  ) => runServerpod(() => _provider.update(id, request));

  @override
  Future<Either<Failure, Category>> archive(int id) =>
      runServerpod(() => _provider.archive(id));

  @override
  Future<Either<Failure, Category>> restore(int id) =>
      runServerpod(() => _provider.restore(id));
}
