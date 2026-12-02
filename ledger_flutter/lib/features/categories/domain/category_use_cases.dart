import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/categories/domain/category_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetCategoryUseCase implements UseCase<Category, int> {
  const GetCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> call(int params) => _repository.get(params);
}

final class CreateCategoryUseCase
    implements UseCase<Category, CreateCategoryRequest> {
  const CreateCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> call(CreateCategoryRequest params) =>
      _repository.create(params);
}

final class UpdateCategoryUseCase
    implements UseCase<Category, ({int id, UpdateCategoryRequest request})> {
  const UpdateCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> call(
    ({int id, UpdateCategoryRequest request}) params,
  ) => _repository.update(params.id, params.request);
}

final class ArchiveCategoryUseCase implements UseCase<Category, int> {
  const ArchiveCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> call(int params) =>
      _repository.archive(params);
}

final class RestoreCategoryUseCase implements UseCase<Category, int> {
  const RestoreCategoryUseCase(this._repository);

  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> call(int params) =>
      _repository.restore(params);
}
