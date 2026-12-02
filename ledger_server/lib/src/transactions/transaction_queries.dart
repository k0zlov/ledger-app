import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/transactions/transaction_references.dart';
import 'package:ledger_server/src/transactions/transaction_validation.dart';
import 'package:serverpod/serverpod.dart';

class TransactionQueries {
  /// Reads only the requested number of recent rows in the caller's snapshot.
  static Future<List<TransactionDetails>> recentInRange(
    Session session, {
    required DateTime start,
    required DateTime end,
    required int limit,
    required Transaction transaction,
  }) async {
    final owner = requireAuthUserId(session);
    final rows = await LedgerTransaction.db.find(
      session,
      where: (t) =>
          t.authUserId.equals(owner) & (t.date >= start) & (t.date < end),
      orderByList: (t) => [t.date.desc(), t.id.desc()],
      limit: limit,
      transaction: transaction,
    );
    return _details(session, owner, rows, transaction);
  }

  /// Counts and pages using the caller's snapshot, then resolves only page rows.
  static Future<TransactionPage> findPage(
    Session session,
    UuidValue owner,
    TransactionFilter filter,
    Transaction transaction,
  ) async {
    if (filter.offset < 0) {
      invalidTransactionInput('offset', 'Offset must be zero or greater.');
    }
    if (filter.limit < 1 || filter.limit > 100) {
      invalidTransactionInput('limit', 'Limit must be between 1 and 100.');
    }

    final start = filter.startDate == null
        ? null
        : normalizeTransactionDay(filter.startDate!, 'startDate');
    final end = filter.endDate == null
        ? null
        : normalizeTransactionDay(filter.endDate!, 'endDate');
    if (start != null && end != null && end.isBefore(start)) {
      invalidTransactionInput(
        'endDate',
        'End date must be on or after the start date.',
      );
    }
    final search = filter.search?.trim() ?? '';
    if (search.contains('\u0000')) {
      invalidTransactionInput('search', 'Search must contain valid text.');
    }

    final predicates = [
      't."authUserId" = CAST(@owner AS uuid)',
      if (filter.type != null) 't.type = @type',
      if (filter.accountId != null)
        '(t."accountId" = @account_id OR t."destinationAccountId" = @account_id)',
      if (filter.categoryId != null) 't."categoryId" = @category_id',
      if (start != null) 't.date >= CAST(@start AS timestamp)',
      if (end != null) "t.date < CAST(@end AS timestamp) + INTERVAL '1 day'",
      if (search.isNotEmpty) _searchPredicate,
    ];
    final parameters = <String, Object?>{
      'owner': owner.toString(),
      'type': ?filter.type?.name,
      'account_id': ?filter.accountId,
      'category_id': ?filter.categoryId,
      'start': ?start,
      'end': ?end,
      if (search.isNotEmpty) 'pattern': '%${_escapeLike(search)}%',
    };
    final where = predicates.join(' AND ');
    final count = await session.db.unsafeQuery(
      'SELECT COUNT(*) FROM transactions AS t WHERE $where',
      parameters: QueryParameters.named(parameters),
      transaction: transaction,
    );
    final totalCount = count.single.single as int;
    if (filter.offset >= totalCount) {
      return TransactionPage(items: [], totalCount: totalCount, hasMore: false);
    }

    final order = switch (filter.sort) {
      TransactionSort.dateDescending => 't.date DESC, t.id DESC',
      TransactionSort.dateAscending => 't.date ASC, t.id ASC',
      TransactionSort.amountDescending => 't.amount DESC, t.id DESC',
      TransactionSort.amountAscending => 't.amount ASC, t.id ASC',
    };
    final page = await session.db.unsafeQuery(
      '''
      SELECT t.id FROM transactions AS t WHERE $where
      ORDER BY $order LIMIT @limit OFFSET @offset
      ''',
      parameters: QueryParameters.named({
        ...parameters,
        'limit': filter.limit,
        'offset': filter.offset,
      }),
      transaction: transaction,
    );
    final ids = {for (final row in page) row.single as int};
    final rows = await LedgerTransaction.db.find(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.inSet(ids),
      transaction: transaction,
    );
    final byId = {for (final row in rows) row.id!: row};
    final details = await _details(session, owner, [
      for (final id in ids) byId[id]!,
    ], transaction);
    return TransactionPage(
      items: details,
      totalCount: totalCount,
      hasMore: ids.length < totalCount - filter.offset,
    );
  }

  static Future<List<TransactionDetails>> _details(
    Session session,
    UuidValue owner,
    List<LedgerTransaction> rows,
    Transaction transaction,
  ) async {
    final references = await TransactionReferences.load(
      session,
      owner,
      rows,
      transaction,
    );
    return [for (final row in rows) references.detailsFor(row)];
  }

  static String _escapeLike(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');

  static const _searchPredicate = '''
    (t.description ILIKE @pattern ESCAPE chr(92)
     OR EXISTS (
       SELECT 1 FROM categories AS c
       WHERE c.id = t."categoryId" AND c."authUserId" = t."authUserId"
         AND c.name ILIKE @pattern ESCAPE chr(92)
     )
     OR EXISTS (
       SELECT 1 FROM accounts AS a
       WHERE (a.id = t."accountId" OR a.id = t."destinationAccountId")
         AND a."authUserId" = t."authUserId"
         AND a.name ILIKE @pattern ESCAPE chr(92)
     ))
    ''';
}
