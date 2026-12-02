import 'package:ledger_server/src/accounts/account_balance_service.dart';
import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/shared/record_display_fields.dart';
import 'package:serverpod/serverpod.dart';

class AccountService {
  static const _snapshot = TransactionSettings(
    isolationLevel: IsolationLevel.repeatableRead,
  );
  static const _write = TransactionSettings(
    isolationLevel: IsolationLevel.readCommitted,
  );

  static Future<List<AccountSummary>> getAll(
    Session session, {
    bool includeArchived = false,
  }) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final accounts = await Account.db.find(
        session,
        where: (t) => includeArchived
            ? t.authUserId.equals(owner)
            : t.authUserId.equals(owner) & t.isArchived.equals(false),
        orderBy: (t) => t.id,
        transaction: transaction,
      );
      return AccountBalanceService.summarize(
        session,
        accounts,
        transaction: transaction,
      );
    }, settings: _snapshot);
  }

  static Future<AccountSummary> get(Session session, int id) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final account = await _find(session, owner, id, transaction);
      return _summarize(session, account, transaction);
    }, settings: _snapshot);
  }

  static Future<AccountSummary> create(
    Session session,
    CreateAccountRequest request,
  ) async {
    final owner = requireAuthUserId(session);
    final now = DateTime.now().toUtc();
    final account = await Account.db.insertRow(
      session,
      Account(
        authUserId: owner,
        name: validateName(request.name, _invalid),
        type: request.type,
        initialBalance: request.initialBalance,
        icon: validateIcon(request.icon, _invalid),
        color: validateColor(request.color, _invalid),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return AccountSummary(account: account, balance: account.initialBalance);
  }

  static Future<AccountSummary> update(
    Session session,
    int id,
    UpdateAccountRequest request,
  ) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final current = await _find(
        session,
        owner,
        id,
        transaction,
        forUpdate: true,
      );
      if (current.isArchived) {
        throw AccountException(
          reason: AccountErrorReason.archived,
          message: 'Restore the account before editing it.',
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
      final columns = Account.t.updateTable;
      final changes = [
        if (name != current.name) columns.name(name),
        if (request.type case final type? when type != current.type)
          columns.type(type),
        if (request.initialBalance case final opening?
            when opening != current.initialBalance)
          columns.initialBalance(opening),
        if (icon != current.icon) columns.icon(icon),
        if (color != current.color) columns.color(color),
      ];
      final updated = changes.isEmpty
          ? current
          : await _update(session, owner, id, changes, transaction);
      return _summarize(session, updated, transaction);
    }, settings: _write);
  }

  static Future<AccountSummary> archive(Session session, int id) =>
      _setArchived(session, id, true);

  static Future<AccountSummary> restore(Session session, int id) =>
      _setArchived(session, id, false);

  static Future<AccountSummary> _setArchived(
    Session session,
    int id,
    bool archived,
  ) {
    final owner = requireAuthUserId(session);
    return session.db.transaction((transaction) async {
      final account = await _find(
        session,
        owner,
        id,
        transaction,
        forUpdate: true,
      );
      final summary = await _summarize(session, account, transaction);
      if (account.isArchived == archived) return summary;
      if (archived && summary.balance != 0) {
        throw AccountException(
          reason: AccountErrorReason.nonZeroBalance,
          message: 'Only accounts with a zero balance can be archived.',
        );
      }

      final updated = await _update(
        session,
        owner,
        id,
        [Account.t.updateTable.isArchived(archived)],
        transaction,
      );
      return AccountSummary(account: updated, balance: summary.balance);
    }, settings: _write);
  }

  static Future<Account> _find(
    Session session,
    UuidValue owner,
    int id,
    Transaction transaction, {
    bool forUpdate = false,
  }) async {
    final account = await Account.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
      lockMode: forUpdate ? LockMode.forUpdate : null,
      transaction: transaction,
    );
    if (account == null) {
      throw AccountException(
        reason: AccountErrorReason.notFound,
        message: 'Account not found.',
      );
    }
    return account;
  }

  static Future<Account> _update(
    Session session,
    UuidValue owner,
    int id,
    List<ColumnValue<Object?, Object?>> changes,
    Transaction transaction,
  ) async {
    final rows = await Account.db.updateWhere(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.equals(id),
      columnValues: (t) => [...changes, t.updatedAt(DateTime.now().toUtc())],
      transaction: transaction,
    );
    return rows.single;
  }

  static Future<AccountSummary> _summarize(
    Session session,
    Account account,
    Transaction transaction,
  ) async => (await AccountBalanceService.summarize(session, [
    account,
  ], transaction: transaction)).single;

  static Never _invalid(String field, String message) => throw AccountException(
    reason: AccountErrorReason.invalidInput,
    field: field,
    message: message,
  );
}
