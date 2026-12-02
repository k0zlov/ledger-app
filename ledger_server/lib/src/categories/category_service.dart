import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/categories/category_names.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/shared/record_display_fields.dart';
import 'package:serverpod/serverpod.dart';

class CategoryService {
  static const _write = TransactionSettings(
    isolationLevel: IsolationLevel.readCommitted,
  );

  static Future<List<Category>> getAll(
    Session session, {
    CategoryType? type,
    bool includeArchived = false,
  }) {
    final owner = requireAuthUserId(session);
    return Category.db.find(
      session,
      where: (t) {
        Expression<Object?> filter = t.authUserId.equals(owner);
        if (type != null) filter &= t.type.equals(type);
        if (!includeArchived) filter &= t.isArchived.equals(false);
        return filter;
      },
      orderByList: (t) => [t.type.asc(), t.name.asc(), t.id.asc()],
    );
  }

  static Future<Category> get(Session session, int id) =>
      _find(session, requireAuthUserId(session), id);

  static Future<Category> create(
    Session session,
    CreateCategoryRequest request,
  ) {
    final owner = requireAuthUserId(session);
    final name = validateName(request.name, _invalid);
    final icon = validateIcon(request.icon, _invalid);
    final color = validateColor(request.color, _invalid);
    return session.db.transaction((transaction) async {
      await lockCategoryWrites(session, owner, transaction);
      await _ensureUniqueName(session, owner, name, request.type, transaction);
      final now = DateTime.now().toUtc();
      return Category.db.insertRow(
        session,
        Category(
          authUserId: owner,
          name: name,
          type: request.type,
          icon: icon,
          color: color,
          createdAt: now,
          updatedAt: now,
        ),
        transaction: transaction,
      );
    }, settings: _write);
  }

  static Future<Category> update(
    Session session,
    int id,
    UpdateCategoryRequest request,
  ) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      await lockCategoryWrites(session, owner, transaction);
      final current = await _find(session, owner, id, transaction: transaction);
      if (current.isArchived) {
        throw CategoryException(
          reason: CategoryErrorReason.archived,
          message: 'Restore the category before editing it.',
        );
      }

      final name = request.name == null
          ? current.name
          : validateName(request.name!, _invalid);
      final icon = request.icon == null
          ? current.icon
          : validateIcon(request.icon!, _invalid);
      final color = request.color == null
          ? current.color
          : validateColor(request.color!, _invalid);
      if (name != current.name) {
        await _ensureUniqueName(
          session,
          owner,
          name,
          current.type,
          transaction,
          excludingId: id,
        );
      }
      final columns = Category.t.updateTable;
      final changes = [
        if (name != current.name) columns.name(name),
        if (icon != current.icon) columns.icon(icon),
        if (color != current.color) columns.color(color),
      ];
      return changes.isEmpty
          ? current
          : _update(session, owner, id, changes, transaction);
    }, settings: _write);
  }

  static Future<Category> archive(Session session, int id) =>
      _setArchived(session, id, true);

  static Future<Category> restore(Session session, int id) =>
      _setArchived(session, id, false);

  static Future<Category> _setArchived(Session session, int id, bool archived) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      await lockCategoryWrites(session, owner, transaction);
      final current = await _find(session, owner, id, transaction: transaction);
      if (current.isArchived == archived) return current;
      if (!archived) {
        await _ensureUniqueName(
          session,
          owner,
          current.name,
          current.type,
          transaction,
        );
      }

      return _update(
        session,
        owner,
        id,
        [Category.t.updateTable.isArchived(archived)],
        transaction,
      );
    }, settings: _write);
  }

  static Future<void> _ensureUniqueName(
    Session session,
    UuidValue owner,
    String name,
    CategoryType type,
    Transaction transaction, {
    int? excludingId,
  }) async {
    final candidates = await Category.db.find(
      session,
      where: (t) =>
          t.authUserId.equals(owner) &
          t.type.equals(type) &
          t.isArchived.equals(false),
      transaction: transaction,
    );
    final key = categoryNameKey(name);
    if (candidates.any(
      (row) => row.id != excludingId && categoryNameKey(row.name) == key,
    )) {
      throw CategoryException(
        reason: CategoryErrorReason.duplicateName,
        message: 'An active category of this type already uses that name.',
        field: 'name',
      );
    }
  }

  static Future<Category> _find(
    Session session,
    UuidValue owner,
    int id, {
    Transaction? transaction,
  }) async {
    final category = await Category.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
      transaction: transaction,
    );
    if (category == null) {
      throw CategoryException(
        reason: CategoryErrorReason.notFound,
        message: 'Category not found.',
      );
    }
    return category;
  }

  static Future<Category> _update(
    Session session,
    UuidValue owner,
    int id,
    List<ColumnValue<Object?, Object?>> changes,
    Transaction transaction,
  ) async {
    final rows = await Category.db.updateWhere(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
      columnValues: (t) => [...changes, t.updatedAt(DateTime.now().toUtc())],
      transaction: transaction,
    );
    return rows.single;
  }

  static Never _invalid(String field, String message) =>
      throw CategoryException(
        reason: CategoryErrorReason.invalidInput,
        field: field,
        message: message,
      );
}
