import 'package:go_router/go_router.dart';

import 'package:ledger/core/navigation/routes.dart';
import 'package:ledger_client/ledger_client.dart';

final class NavigationService {
  NavigationService({required this._router});

  final GoRouter _router;
  // Reapply the filter even when the history URL already carries it.
  int _handoff = 0;

  void goToStart() => _router.go(const DashboardRoute().location);

  void goToAccountTransactions(int? accountId) => _router.go(
    TransactionsRoute(accountId: accountId, handoff: ++_handoff).location,
  );

  void goToBudgets(MonthPeriod period) => _router.go(
    BudgetsRoute(
      year: period.year,
      month: period.month,
      handoff: ++_handoff,
    ).location,
  );

  void goToCategoryTransactions(
    MonthPeriod period,
    int? accountId,
    int categoryId,
  ) => _router.go(
    TransactionsRoute(
      year: period.year,
      month: period.month,
      accountId: accountId,
      categoryId: categoryId,
      handoff: ++_handoff,
    ).location,
  );

  void goToTransactions({MonthPeriod? period}) => _router.go(
    TransactionsRoute(
      year: period?.year,
      month: period?.month,
      handoff: period == null ? null : ++_handoff,
    ).location,
  );
}
