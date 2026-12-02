import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/analytics/domain/analytics_repository.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:mocktail/mocktail.dart';

import 'dashboard_fixture.dart';

class MockAnalyticsRepository extends Mock implements AnalyticsRepository {}

final class AnalyticsFixtureRepository implements AnalyticsRepository {
  final requested = <AnalyticsFilter>[];

  @override
  Future<Either<Failure, AnalyticsSummary>> getOverview(
    AnalyticsFilter filter,
  ) async {
    requested.add(filter);
    return right(analyticsFixture(filter.period));
  }
}

AnalyticsSummary analyticsFixture(MonthPeriod period, {bool empty = false}) {
  final at = DateTime.utc(period.year, period.month);
  return AnalyticsSummary(
    period: period,
    financialSummary: FinancialSummary(
      income: empty ? 0 : 10000,
      expenses: empty ? 0 : 22550,
      netCashFlow: empty ? 0 : -12550,
      savingsRate: empty ? 0 : -125.5,
    ),
    cashFlowHistory: [
      for (final offset in [0, -5, -4, -3, -2, -1])
        MonthlyCashFlow(
          period: LedgerCalendar.shiftMonth(period, offset),
          income: empty || offset == -4 ? 0 : 10000,
          expenses: empty || offset == -4 ? 0 : 22550,
          netCashFlow: empty || offset == -4 ? 0 : -12550,
        ),
    ],
    categoryBreakdown: [
      if (!empty)
        CategoryBreakdown(
          category: Category(
            id: 1,
            authUserId: dashboardFixtureOwner,
            name: 'Groceries',
            icon: 'shopping_cart',
            color: '#1356AC',
            type: CategoryType.expense,
            isArchived: true,
            createdAt: at,
            updatedAt: at,
          ),
          amount: 22550,
          percentage: 100,
        ),
    ],
  );
}
