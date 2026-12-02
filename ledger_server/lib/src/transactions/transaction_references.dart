import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class TransactionReferences {
  TransactionReferences._(this.accounts, this._categories);

  final Map<int, Account> accounts;
  final Map<int, Category> _categories;

  static Future<TransactionReferences> load(
    Session session,
    UuidValue owner,
    List<LedgerTransaction> rows,
    Transaction transaction, {
    bool lockForWrite = false,
  }) async {
    final accountIds = {
      for (final row in rows) ...[row.accountId, ?row.destinationAccountId],
    };
    final categoryIds = {for (final row in rows) ?row.categoryId};

    // When locking, resolve all prior and resulting account IDs before any
    // category locks, in ID order even for transfers in opposite directions.
    final accounts = accountIds.isEmpty
        ? <Account>[]
        : await Account.db.find(
            session,
            where: (t) => t.authUserId.equals(owner) & t.id.inSet(accountIds),
            orderBy: (t) => t.id,
            lockMode: lockForWrite ? LockMode.forUpdate : null,
            transaction: transaction,
          );
    final categories = categoryIds.isEmpty
        ? <Category>[]
        : await Category.db.find(
            session,
            where: (t) => t.authUserId.equals(owner) & t.id.inSet(categoryIds),
            orderBy: (t) => t.id,
            lockMode: lockForWrite ? LockMode.forShare : null,
            transaction: transaction,
          );
    return TransactionReferences._(
      {for (final account in accounts) account.id!: account},
      {for (final category in categories) category.id!: category},
    );
  }

  TransactionDetails detailsFor(LedgerTransaction transaction) {
    final account = accounts[transaction.accountId];
    if (account == null) _unavailable('accountId', 'Account');
    final destination = accounts[transaction.destinationAccountId];
    if (transaction.destinationAccountId != null && destination == null) {
      _unavailable('destinationAccountId', 'Destination account');
    }
    final category = _categories[transaction.categoryId];
    if (transaction.categoryId != null && category == null) {
      _unavailable('categoryId', 'Category');
    }
    return TransactionDetails(
      transaction: transaction,
      account: account,
      destinationAccount: destination,
      category: category,
    );
  }

  static Never _unavailable(String field, String label) =>
      throw TransactionException(
        reason: TransactionErrorReason.invalidReference,
        message: '$label is unavailable.',
        field: field,
      );
}
