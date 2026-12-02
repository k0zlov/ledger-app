import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/shared/financial_amounts.dart';
import 'package:ledger_server/src/transactions/expense_aggregation.dart';

class BudgetCalculations {
  static BudgetSummary summarize(
    Budget budget,
    Category category,
    BigInt spent,
  ) {
    final spentAmount = _money(spent);
    return BudgetSummary(
      budget: budget,
      category: category,
      spent: spentAmount,
      remaining: _money(BigInt.from(budget.amount) - spent),
      usagePercentage: percentageOf(spentAmount, budget.amount),
    );
  }

  static BudgetOverview overview({
    required MonthPeriod period,
    required List<BudgetSummary> budgets,
    required Map<int, Category> categories,
    required Map<int?, BigInt> expenses,
  }) {
    var totalBudget = BigInt.zero;
    var totalSpent = BigInt.zero;
    for (final summary in budgets) {
      totalBudget += BigInt.from(summary.budget.amount);
      totalSpent += BigInt.from(summary.spent);
    }
    final totalExpenses = _money(
      expenses.values.fold(BigInt.zero, (total, amount) => total + amount),
    );
    final budgetAmount = _money(totalBudget);
    final spentAmount = _money(totalSpent);
    return BudgetOverview(
      period: period,
      budgets: budgets,
      totalBudget: budgetAmount,
      totalSpent: spentAmount,
      remaining: _money(totalBudget - totalSpent),
      usagePercentage: percentageOf(spentAmount, budgetAmount),
      totalExpenses: totalExpenses,
      categoryBreakdown: ExpenseAggregation.breakdown(
        expenses: expenses,
        categories: categories,
        totalExpenses: totalExpenses,
        toMoney: _money,
      ),
    );
  }

  static int _money(BigInt amount) => checkedMoney(
    amount,
    () => throw BudgetException(
      reason: BudgetErrorReason.amountOutOfRange,
      message: 'The calculated amount is outside the supported integer range.',
    ),
  );
}
