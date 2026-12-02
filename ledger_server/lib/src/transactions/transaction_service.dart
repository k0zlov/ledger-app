import 'package:ledger_server/src/accounts/account_balance_service.dart';
import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/transactions/transaction_queries.dart';
import 'package:ledger_server/src/transactions/transaction_references.dart';
import 'package:ledger_server/src/transactions/transaction_validation.dart';
import 'package:serverpod/serverpod.dart';

class TransactionService {
  static const _snapshot = TransactionSettings(
    isolationLevel: IsolationLevel.repeatableRead,
  );
  static const _write = TransactionSettings(
    isolationLevel: IsolationLevel.readCommitted,
  );

  static Future<TransactionPage> getAll(
    Session session,
    TransactionFilter filter,
  ) {
    final owner = requireAuthUserId(session);
    return session.db.transaction(
      (transaction) =>
          TransactionQueries.findPage(session, owner, filter, transaction),
      settings: _snapshot,
    );
  }

  static Future<TransactionDetails> get(Session session, int id) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final current = await _find(session, owner, id, transaction);
      final references = await TransactionReferences.load(session, owner, [
        current,
      ], transaction);
      return references.detailsFor(current);
    }, settings: _snapshot);
  }

  static Future<TransactionDetails> create(
    Session session,
    CreateTransactionRequest request,
  ) {
    final owner = requireAuthUserId(session);
    final candidate = _prepare(
      owner: owner,
      type: request.type,
      accountId: request.accountId,
      destinationAccountId: request.destinationAccountId,
      categoryId: request.categoryId,
      amount: request.amount,
      description: request.description,
      date: request.date,
    );
    return session.db.transaction((transaction) async {
      final references = await TransactionReferences.load(
        session,
        owner,
        [candidate],
        transaction,
        lockForWrite: true,
      );
      final next = references.detailsFor(candidate);
      _validateReferences(next);
      await _validateBalanceChanges(
        session,
        references.accounts,
        transaction,
        next: candidate,
      );
      final created = await LedgerTransaction.db.insertRow(
        session,
        candidate,
        transaction: transaction,
      );
      return references.detailsFor(created);
    }, settings: _write);
  }

  static Future<TransactionDetails> update(
    Session session,
    int id,
    UpdateTransactionRequest request,
  ) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final previous = await _find(
        session,
        owner,
        id,
        transaction,
        forUpdate: true,
      );
      final candidate = _prepare(
        owner: owner,
        type: request.type,
        accountId: request.accountId,
        destinationAccountId: request.destinationAccountId,
        categoryId: request.categoryId,
        amount: request.amount,
        description: request.description,
        date: request.date,
      );
      final references = await TransactionReferences.load(
        session,
        owner,
        [previous, candidate],
        transaction,
        lockForWrite: true,
      );
      final current = references.detailsFor(previous);
      final next = references.detailsFor(candidate);
      _validateReferences(next, previous: previous);
      if (_sameFields(previous, candidate)) return current;

      await _validateBalanceChanges(
        session,
        references.accounts,
        transaction,
        previous: previous,
        next: candidate,
      );
      final updated = await LedgerTransaction.db.updateWhere(
        session,
        where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
        columnValues: (t) => [
          t.type(candidate.type),
          t.accountId(candidate.accountId),
          t.destinationAccountId(candidate.destinationAccountId),
          t.categoryId(candidate.categoryId),
          t.amount(candidate.amount),
          t.description(candidate.description),
          t.date(candidate.date),
          t.updatedAt(DateTime.now().toUtc()),
        ],
        transaction: transaction,
      );
      return references.detailsFor(updated.single);
    }, settings: _write);
  }

  static Future<void> delete(Session session, int id) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final previous = await _find(
        session,
        owner,
        id,
        transaction,
        forUpdate: true,
      );
      final references = await TransactionReferences.load(
        session,
        owner,
        [previous],
        transaction,
        lockForWrite: true,
      );
      references.detailsFor(previous);
      await _validateBalanceChanges(
        session,
        references.accounts,
        transaction,
        previous: previous,
      );
      await LedgerTransaction.db.deleteWhere(
        session,
        where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
        transaction: transaction,
        noReturn: true,
      );
    }, settings: _write);
  }

  static Future<LedgerTransaction> _find(
    Session session,
    UuidValue owner,
    int id,
    Transaction transaction, {
    bool forUpdate = false,
  }) async {
    final row = await LedgerTransaction.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
      lockMode: forUpdate ? LockMode.forUpdate : null,
      transaction: transaction,
    );
    if (row == null) {
      throw TransactionException(
        reason: TransactionErrorReason.notFound,
        message: 'Transaction not found.',
      );
    }
    return row;
  }

  static LedgerTransaction _prepare({
    required UuidValue owner,
    required TransactionType type,
    required int accountId,
    required int? destinationAccountId,
    required int? categoryId,
    required int amount,
    required String? description,
    required DateTime date,
  }) {
    // Dart VM ints and PostgreSQL BIGINT have the same signed range.
    if (amount <= 0) {
      invalidTransactionInput('amount', 'Amount must be a positive integer.');
    }
    final text = description?.trim() ?? '';
    if (text.runes.length > 500 || text.contains('\u0000')) {
      invalidTransactionInput(
        'description',
        'Enter a description of at most 500 characters without null characters.',
      );
    }
    if (type == TransactionType.transfer) {
      if (destinationAccountId == null || destinationAccountId == accountId) {
        throw TransactionException(
          reason: TransactionErrorReason.invalidTransfer,
          message: 'A transfer requires a distinct destination account.',
          field: 'destinationAccountId',
        );
      }
      if (categoryId != null) {
        throw TransactionException(
          reason: TransactionErrorReason.invalidTransfer,
          message: 'Transfers cannot have a category.',
          field: 'categoryId',
        );
      }
    } else {
      if (categoryId == null) {
        invalidTransactionInput('categoryId', 'A category is required.');
      }
      if (destinationAccountId != null) {
        invalidTransactionInput(
          'destinationAccountId',
          'Only transfers can have a destination account.',
        );
      }
    }

    final now = DateTime.now().toUtc();
    return LedgerTransaction(
      authUserId: owner,
      type: type,
      accountId: accountId,
      destinationAccountId: destinationAccountId,
      categoryId: categoryId,
      amount: amount,
      description: text.isEmpty ? null : text,
      date: normalizeTransactionDay(date, 'date'),
      createdAt: now,
      updatedAt: now,
    );
  }

  static void _validateReferences(
    TransactionDetails next, {
    LedgerTransaction? previous,
  }) {
    final row = next.transaction;
    final expected = switch (row.type) {
      TransactionType.income => CategoryType.income,
      TransactionType.expense => CategoryType.expense,
      TransactionType.transfer => null,
    };
    if (next.category?.type != expected) {
      throw TransactionException(
        reason: TransactionErrorReason.categoryMismatch,
        message: 'Use a category that matches the transaction type.',
        field: 'categoryId',
      );
    }
    if (next.category?.isArchived == true &&
        row.categoryId != previous?.categoryId) {
      _archived(
        'categoryId',
        'Restore the category before using it in a new reference.',
      );
    }
    if (next.account.isArchived && row.accountId != previous?.accountId) {
      _archived(
        'accountId',
        'Restore the account before using it in a new reference.',
      );
    }
    if (next.destinationAccount?.isArchived == true &&
        row.destinationAccountId != previous?.destinationAccountId) {
      _archived(
        'destinationAccountId',
        'Restore the destination account before using it in a new reference.',
      );
    }
  }

  static bool _sameFields(LedgerTransaction a, LedgerTransaction b) =>
      a.type == b.type &&
      a.accountId == b.accountId &&
      a.destinationAccountId == b.destinationAccountId &&
      a.categoryId == b.categoryId &&
      a.amount == b.amount &&
      a.description == b.description &&
      a.date == b.date;

  static Future<void> _validateBalanceChanges(
    Session session,
    Map<int, Account> accounts,
    Transaction transaction, {
    LedgerTransaction? previous,
    LedgerTransaction? next,
  }) async {
    final deltas = <int, BigInt>{};

    void add(int id, BigInt amount) {
      deltas.update(id, (total) => total + amount, ifAbsent: () => amount);
    }

    void apply(LedgerTransaction row, BigInt amount) {
      add(row.accountId, row.type == TransactionType.income ? amount : -amount);
      if (row.destinationAccountId case final id?
          when row.type == TransactionType.transfer) {
        add(id, amount);
      }
    }

    if (previous != null) apply(previous, -BigInt.from(previous.amount));
    if (next != null) apply(next, BigInt.from(next.amount));
    deltas.removeWhere((_, delta) => delta == BigInt.zero);
    if (deltas.isEmpty) return;

    for (final id in deltas.keys) {
      if (accounts[id]!.isArchived) {
        _archived(
          null,
          'Restore the archived account before changing its balance.',
        );
      }
    }
    final movements = await AccountBalanceService.netMovements(
      session,
      deltas.keys.toList(),
      transaction: transaction,
    );
    for (final MapEntry(key: id, value: delta) in deltas.entries) {
      final balance =
          BigInt.from(accounts[id]!.initialBalance) +
          (movements[id] ?? BigInt.zero) +
          delta;
      if (!balance.isValidInt) {
        throw TransactionException(
          reason: TransactionErrorReason.balanceOutOfRange,
          message:
              'The resulting balance is outside the supported integer range.',
          field: 'amount',
        );
      }
    }
  }

  static Never _archived(String? field, String message) =>
      throw TransactionException(
        reason: TransactionErrorReason.archivedReference,
        message: message,
        field: field,
      );
}
