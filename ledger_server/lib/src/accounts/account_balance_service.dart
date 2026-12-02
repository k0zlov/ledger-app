import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class AccountBalanceService {
  static Future<List<AccountSummary>> summarize(
    Session session,
    List<Account> accounts, {
    required Transaction transaction,
  }) async {
    final owner = requireAuthUserId(session);
    if (accounts.any((account) => account.authUserId != owner)) {
      throw AccountException(
        reason: AccountErrorReason.notFound,
        message: 'Account not found.',
      );
    }

    final movements = await netMovements(
      session,
      [for (final account in accounts) account.id!],
      transaction: transaction,
    );
    return [
      for (final account in accounts)
        AccountSummary(
          account: account,
          balance: _balance(account, movements[account.id] ?? BigInt.zero),
        ),
    ];
  }

  /// Returns signed transaction totals by account, in the stored money scale.
  static Future<Map<int, BigInt>> netMovements(
    Session session,
    List<int> accountIds, {
    required Transaction transaction,
  }) async {
    final owner = requireAuthUserId(session);
    if (accountIds.isEmpty) return {};

    final rows = await session.db.unsafeQuery(
      '''
      SELECT account_id, SUM(net)::text
      FROM (
        SELECT "accountId" AS account_id,
               SUM(CASE WHEN type = 'income' THEN amount::numeric
                        ELSE -amount::numeric END) AS net
        FROM transactions
        WHERE "authUserId" = CAST(@owner AS uuid)
          AND "accountId" = ANY(CAST(@account_ids AS bigint[]))
          AND type IN ('income', 'expense', 'transfer')
        GROUP BY "accountId"
        UNION ALL
        SELECT "destinationAccountId" AS account_id, SUM(amount) AS net
        FROM transactions
        WHERE "authUserId" = CAST(@owner AS uuid)
          AND "destinationAccountId" = ANY(CAST(@account_ids AS bigint[]))
          AND type = 'transfer'
        GROUP BY "destinationAccountId"
      ) AS movements
      GROUP BY account_id
      ''',
      parameters: QueryParameters.named({
        'owner': owner.toString(),
        'account_ids': accountIds,
      }),
      transaction: transaction,
    );
    return {
      for (final row in rows) row[0] as int: BigInt.parse(row[1] as String),
    };
  }

  static int _balance(Account account, BigInt movements) {
    final exact = BigInt.from(account.initialBalance) + movements;
    if (!exact.isValidInt) {
      throw AccountException(
        reason: AccountErrorReason.balanceOutOfRange,
        message:
            'The calculated balance is outside the supported integer range.',
      );
    }
    return exact.toInt();
  }
}
