import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

String categoryNameKey(String name) => name.trim().toLowerCase();

/// Serializes category writes for this owner, including default seeding.
Future<void> lockCategoryWrites(
  Session session,
  UuidValue owner,
  Transaction transaction,
) => AuthUser.db.lockRows(
  session,
  where: (t) => t.id.equals(owner),
  lockMode: LockMode.forNoKeyUpdate,
  transaction: transaction,
);
