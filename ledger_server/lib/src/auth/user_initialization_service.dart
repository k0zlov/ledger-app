import 'package:ledger_server/src/auth/default_categories.dart';
import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/categories/category_names.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class UserInitializationService {
  static Future<UserSettings> ensureInitialized(Session session) async {
    final authUserId = requireAuthUserId(session);

    return session.db.transaction(
      (transaction) async {
        final now = DateTime.now().toUtc();

        // The unique owner index lets only the transaction that inserts settings
        // seed the defaults. A conflicting insert waits for that transaction.
        final inserted = await UserSettings.db.insert(
          session,
          [UserSettings(authUserId: authUserId, updatedAt: now)],
          transaction: transaction,
          ignoreConflicts: true,
        );

        if (inserted.isEmpty) {
          // At READ COMMITTED, this query sees the winning transaction's row.
          final settings = await UserSettings.db.findFirstRow(
            session,
            where: (t) => t.authUserId.equals(authUserId),
            transaction: transaction,
          );
          if (settings == null) {
            throw StateError(
              'Settings insert was skipped without an owner row.',
            );
          }
          return settings;
        }

        await Account.db.insertRow(
          session,
          Account(
            authUserId: authUserId,
            name: 'Cash',
            type: AccountType.cash,
            icon: 'wallet',
            color: '#0F766E',
            createdAt: now,
            updatedAt: now,
          ),
          transaction: transaction,
        );
        await lockCategoryWrites(session, authUserId, transaction);
        final existingCategories = await Category.db.find(
          session,
          where: (t) => t.authUserId.equals(authUserId),
          transaction: transaction,
        );
        final existingNames = {
          for (final category in existingCategories)
            (category.type, categoryNameKey(category.name)),
        };
        await Category.db.insert(
          session,
          [
            for (final MapEntry(key: type, value: definitions)
                in defaultCategories.entries)
              for (final definition in definitions)
                if (!existingNames.contains((
                  type,
                  categoryNameKey(definition.name),
                )))
                  Category(
                    authUserId: authUserId,
                    name: definition.name,
                    type: type,
                    icon: definition.icon,
                    color: definition.color,
                    createdAt: now,
                    updatedAt: now,
                  ),
          ],
          transaction: transaction,
          noReturn: true,
        );

        return inserted.single;
      },
      settings: const TransactionSettings(
        isolationLevel: IsolationLevel.readCommitted,
      ),
    );
  }
}
