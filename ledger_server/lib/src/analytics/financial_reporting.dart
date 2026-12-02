import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/shared/financial_amounts.dart';
import 'package:ledger_server/src/shared/month_bounds.dart';
import 'package:ledger_server/src/transactions/expense_aggregation.dart';
import 'package:serverpod/serverpod.dart';

typedef ReportingWindow = ({
  DateTime firstMonth,
  DateTime monthStart,
  DateTime end,
});

class FinancialReporting {
  static const _historyMonths = 6;

  static ReportingWindow window(MonthPeriod period) {
    final (start, end) = monthBounds(
      period.month,
      period.year,
      months: _historyMonths,
      invalid: (field, message) => throw ReportingException(
        reason: ReportingErrorReason.invalidPeriod,
        message: message,
        field: field,
      ),
    );
    return (
      firstMonth: start,
      monthStart: DateTime.utc(period.year, period.month),
      end: end,
    );
  }

  static Future<
    ({
      AnalyticsSummary summary,
      Map<int?, BigInt> expenses,
      Map<int, Category> categories,
    })
  >
  read(
    Session session,
    MonthPeriod period,
    ReportingWindow window,
    Transaction transaction, {
    int? accountId,
    Set<int> budgetCategoryIds = const {},
  }) async {
    final history = await _history(session, window, transaction, accountId);
    final month = history.last;
    final expenses = await ExpenseAggregation.byCategory(
      session,
      start: window.monthStart,
      end: window.end,
      accountId: accountId,
      transaction: transaction,
    );
    final categories = await ExpenseAggregation.loadCategories(session, {
      ...budgetCategoryIds,
      for (final id in expenses.keys) ?id,
    }, transaction);

    return (
      summary: AnalyticsSummary(
        period: period,
        financialSummary: FinancialSummary(
          income: month.income,
          expenses: month.expenses,
          netCashFlow: month.netCashFlow,
          savingsRate: percentageOf(month.netCashFlow, month.income),
        ),
        cashFlowHistory: history,
        categoryBreakdown: ExpenseAggregation.breakdown(
          expenses: expenses,
          categories: categories,
          totalExpenses: month.expenses,
          toMoney: money,
        ),
      ),
      expenses: expenses,
      categories: categories,
    );
  }

  static Future<List<MonthlyCashFlow>> _history(
    Session session,
    ReportingWindow window,
    Transaction transaction,
    int? accountId,
  ) async {
    final owner = requireAuthUserId(session);
    final accountFilter = accountId == null
        ? ''
        : 'AND "accountId" = @account_id';
    final rows = await session.db.unsafeQuery(
      '''
      SELECT EXTRACT(YEAR FROM date)::int, EXTRACT(MONTH FROM date)::int,
        COALESCE(SUM(amount) FILTER (WHERE type = 'income'), 0)::text,
        COALESCE(SUM(amount) FILTER (WHERE type = 'expense'), 0)::text
      FROM transactions
      WHERE "authUserId" = CAST(@owner AS uuid)
        AND date >= CAST(@start AS timestamp)
        AND date < CAST(@end AS timestamp)
        AND type IN ('income', 'expense')
        $accountFilter
      GROUP BY 1, 2
      ''',
      parameters: QueryParameters.named({
        'owner': owner.toString(),
        'start': window.firstMonth,
        'end': window.end,
        'account_id': ?accountId,
      }),
      transaction: transaction,
    );
    final totals = {
      for (final row in rows)
        (row[0] as int, row[1] as int): (
          BigInt.parse(row[2] as String),
          BigInt.parse(row[3] as String),
        ),
    };
    return [
      for (var index = 0; index < _historyMonths; index++)
        _point(
          DateTime.utc(window.firstMonth.year, window.firstMonth.month + index),
          totals,
        ),
    ];
  }

  static MonthlyCashFlow _point(
    DateTime month,
    Map<(int, int), (BigInt, BigInt)> totals,
  ) {
    final (income, expenses) =
        totals[(month.year, month.month)] ?? (BigInt.zero, BigInt.zero);
    return MonthlyCashFlow(
      period: MonthPeriod(month: month.month, year: month.year),
      income: money(income),
      expenses: money(expenses),
      netCashFlow: money(income - expenses),
    );
  }

  static int money(BigInt amount) => checkedMoney(
    amount,
    () => throw ReportingException(
      reason: ReportingErrorReason.amountOutOfRange,
      message: 'The calculated amount is outside the supported integer range.',
    ),
  );
}
