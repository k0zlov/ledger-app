import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/dashboard/domain/dashboard_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final dashboardFixtureOwner = UuidValue.fromString(
  '981bcf4a-0020-4385-b21a-1729fadd9637',
);

final class DashboardFixtureRepository implements DashboardRepository {
  DashboardFixtureRepository({this.populated = false});

  final bool populated;
  final requested = <MonthPeriod>[];

  @override
  Future<Either<Failure, DashboardSummary>> getOverview(
    MonthPeriod period,
  ) async {
    requested.add(period);
    return right(dashboardFixture(period, populated: populated));
  }
}

DashboardSummary dashboardFixture(
  MonthPeriod period, {
  bool populated = false,
}) {
  final date = DateTime.utc(period.year, period.month, 28);
  final source = Account(
    id: 1,
    authUserId: dashboardFixtureOwner,
    name: 'Wallet',
    type: AccountType.cash,
    initialBalance: 0,
    icon: 'wallet',
    color: '#123456',
    createdAt: date,
    updatedAt: date,
  );
  final category = Category(
    id: 1,
    authUserId: dashboardFixtureOwner,
    name: 'Groceries',
    type: CategoryType.expense,
    icon: 'shopping_cart',
    color: '#4588EB',
    createdAt: date,
    updatedAt: date,
  );
  TransactionDetails transaction(
    int index,
    TransactionType type,
    String? description,
  ) => TransactionDetails(
    transaction: LedgerTransaction(
      id: index,
      authUserId: dashboardFixtureOwner,
      accountId: 1,
      destinationAccountId: type == TransactionType.transfer ? 2 : null,
      categoryId: type == TransactionType.expense ? 1 : null,
      amount: 12500,
      date: DateTime.utc(period.year, period.month, 28 - index),
      createdAt: date,
      updatedAt: date,
      type: type,
      description: description,
    ),
    account: source,
    destinationAccount: type == TransactionType.transfer
        ? source.copyWith(id: 2, name: 'Savings')
        : null,
    category: type == TransactionType.expense ? category : null,
  );

  return DashboardSummary(
    period: period,
    totalBalance: populated ? 10345000 : 0,
    financialSummary: FinancialSummary(
      income: populated ? 200000 : 0,
      expenses: populated ? 12500 : 0,
      netCashFlow: populated ? 187500 : 0,
      savingsRate: populated ? 93.75 : 0,
    ),
    cashFlowHistory: [
      for (final offset in [0, -3, -1, -2, -4, -5])
        MonthlyCashFlow(
          period: LedgerCalendar.shiftMonth(period, offset),
          income: populated ? 200000 : 0,
          expenses: populated ? 12500 : 0,
          netCashFlow: populated ? 187500 : 0,
        ),
    ],
    categoryBreakdown: [
      if (populated)
        CategoryBreakdown(category: category, amount: 12500, percentage: 100),
    ],
    recentTransactions: [
      if (populated) ...[
        transaction(1, TransactionType.expense, 'Market'),
        transaction(2, TransactionType.income, 'Salary'),
        transaction(3, TransactionType.transfer, 'Move to savings'),
        transaction(4, TransactionType.expense, null),
        transaction(5, TransactionType.expense, 'Fifth transaction'),
      ],
    ],
    budgetPreviews: [
      if (populated)
        BudgetSummary(
          budget: Budget(
            id: 1,
            authUserId: dashboardFixtureOwner,
            categoryId: 1,
            amount: 10000,
            month: period.month,
            year: period.year,
            createdAt: date,
            updatedAt: date,
          ),
          category: category,
          spent: 12500,
          remaining: -2500,
          usagePercentage: 125,
        ),
    ],
  );
}
