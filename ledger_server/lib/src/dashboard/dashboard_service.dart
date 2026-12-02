import 'package:ledger_server/src/accounts/account_balance_service.dart';
import 'package:ledger_server/src/analytics/financial_reporting.dart';
import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/budgets/budget_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:ledger_server/src/transactions/transaction_queries.dart';
import 'package:serverpod/serverpod.dart';

class DashboardService {
  static Future<DashboardSummary> getOverview(
    Session session,
    MonthPeriod period,
  ) {
    final owner = requireAuthUserId(session);
    final window = FinancialReporting.window(period);
    return session.db.transaction(
      (transaction) async {
        final budgets = await BudgetService.findPeriod(
          session,
          period,
          transaction,
        );
        final report = await FinancialReporting.read(
          session,
          period,
          window,
          transaction,
          budgetCategoryIds: {for (final budget in budgets) budget.categoryId},
        );
        final previews = BudgetService.summarizePeriod(
          budgets,
          report.categories,
          report.expenses,
        )..sort(_byUsage);
        final recent = await TransactionQueries.recentInRange(
          session,
          start: window.monthStart,
          end: window.end,
          limit: 5,
          transaction: transaction,
        );

        final accounts = await Account.db.find(
          session,
          where: (t) => t.authUserId.equals(owner),
          transaction: transaction,
        );
        final balances = await AccountBalanceService.summarize(
          session,
          accounts,
          transaction: transaction,
        );
        final total = balances.fold(
          BigInt.zero,
          (sum, balance) => sum + BigInt.from(balance.balance),
        );

        return DashboardSummary(
          period: period,
          totalBalance: FinancialReporting.money(total),
          financialSummary: report.summary.financialSummary,
          cashFlowHistory: report.summary.cashFlowHistory,
          categoryBreakdown: report.summary.categoryBreakdown,
          recentTransactions: recent,
          budgetPreviews: previews.take(2).toList(),
        );
      },
      settings: const TransactionSettings(
        isolationLevel: IsolationLevel.repeatableRead,
      ),
    );
  }

  static int _byUsage(BudgetSummary a, BudgetSummary b) {
    // Compare the spending ratios exactly before applying the ID tie-breaker.
    final left = BigInt.from(a.spent) * BigInt.from(b.budget.amount);
    final right = BigInt.from(b.spent) * BigInt.from(a.budget.amount);
    final order = right.compareTo(left);
    return order != 0 ? order : a.budget.id!.compareTo(b.budget.id!);
  }
}
