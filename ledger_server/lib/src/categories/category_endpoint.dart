import 'package:ledger_server/src/categories/category_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class CategoryEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<List<Category>> getAll(
    Session session, {
    CategoryType? type,
    bool? includeArchived,
  }) => CategoryService.getAll(
    session,
    type: type,
    includeArchived: includeArchived ?? false,
  );

  Future<Category> get(Session session, int id) =>
      CategoryService.get(session, id);

  Future<Category> create(Session session, CreateCategoryRequest request) =>
      CategoryService.create(session, request);

  Future<Category> update(
    Session session,
    int id,
    UpdateCategoryRequest request,
  ) => CategoryService.update(session, id, request);

  Future<Category> archive(Session session, int id) =>
      CategoryService.archive(session, id);

  Future<Category> restore(Session session, int id) =>
      CategoryService.restore(session, id);
}
