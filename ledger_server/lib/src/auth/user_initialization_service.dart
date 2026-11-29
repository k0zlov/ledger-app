import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'default_categories.dart';

class UserInitializationService {
  static Future<UserSettings> ensureInitialized(Session session) async {
    final authUserId = session.authenticated?.authUserId;
    if (authUserId == null) {
      throw NotAuthorizedException(
        reason: AuthenticationFailureReason.unauthenticated,
      );
    }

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
        await Category.db.insert(
          session,
          [
            for (final MapEntry(key: type, value: definitions)
                in defaultCategories.entries)
              for (final definition in definitions)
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
