import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/shared/financial_amounts.dart';
import 'package:serverpod/serverpod.dart';

class ExpenseAggregation {
  /// Sums owned expenses by category over the half-open UTC range.
  /// A null key represents expenses without a category.
  static Future<Map<int?, BigInt>> byCategory(
    Session session, {
    required DateTime start,
    required DateTime end,
    required Transaction transaction,
    Set<int>? categoryIds,
    int? accountId,
  }) async {
    final owner = requireAuthUserId(session);
    if (categoryIds?.isEmpty ?? false) return {};

    final categoryFilter = categoryIds == null
        ? ''
        : 'AND "categoryId" = ANY(CAST(@category_ids AS bigint[]))';
    final accountFilter = accountId == null
        ? ''
        : 'AND "accountId" = @account_id';
    final rows = await session.db.unsafeQuery(
      '''
      SELECT "categoryId", SUM(amount)::text
      FROM transactions
      WHERE "authUserId" = CAST(@owner AS uuid)
        AND type = 'expense'
        AND date >= CAST(@start AS timestamp)
        AND date < CAST(@end AS timestamp)
        $categoryFilter
        $accountFilter
      GROUP BY "categoryId"
      ''',
      parameters: QueryParameters.named({
        'owner': owner.toString(),
        'start': start,
        'end': end,
        'category_ids': ?categoryIds?.toList(),
        'account_id': ?accountId,
      }),
      transaction: transaction,
    );
    return {
      for (final row in rows) row[0] as int?: BigInt.parse(row[1] as String),
    };
  }

  static Future<Map<int, Category>> loadCategories(
    Session session,
    Set<int> ids,
    Transaction transaction,
  ) async {
    final owner = requireAuthUserId(session);
    if (ids.isEmpty) return {};
    final categories = await Category.db.find(
      session,
      where: (t) => t.authUserId.equals(owner) & t.id.inSet(ids),
      transaction: transaction,
    );
    return {for (final category in categories) category.id!: category};
  }

  static List<CategoryBreakdown> breakdown({
    required Map<int?, BigInt> expenses,
    required Map<int, Category> categories,
    required int totalExpenses,
    required int Function(BigInt) toMoney,
  }) {
    final breakdown = <CategoryBreakdown>[];
    for (final MapEntry(key: id, value: expense) in expenses.entries) {
      final category = categories[id];
      if (category == null || expense == BigInt.zero) continue;
      final amount = toMoney(expense);
      breakdown.add(
        CategoryBreakdown(
          category: category,
          amount: amount,
          percentage: percentageOf(amount, totalExpenses),
        ),
      );
    }
    breakdown.sort((a, b) {
      final byAmount = b.amount.compareTo(a.amount);
      return byAmount == 0
          ? a.category.id!.compareTo(b.category.id!)
          : byAmount;
    });
    return breakdown;
  }
}
