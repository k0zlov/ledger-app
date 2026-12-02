import 'package:ledger_client/ledger_client.dart';

final class CategoryProvider {
  const CategoryProvider(this._client);

  final Client _client;

  Future<List<Category>> getAll(
    ({bool includeArchived, CategoryType? type}) query,
  ) => _client.category.getAll(
    includeArchived: query.includeArchived,
    type: query.type,
  );

  Future<Category> get(int id) => _client.category.get(id);

  Future<Category> create(CreateCategoryRequest request) =>
      _client.category.create(request);

  Future<Category> update(int id, UpdateCategoryRequest request) =>
      _client.category.update(id, request);

  Future<Category> archive(int id) => _client.category.archive(id);

  Future<Category> restore(int id) => _client.category.restore(id);
}
