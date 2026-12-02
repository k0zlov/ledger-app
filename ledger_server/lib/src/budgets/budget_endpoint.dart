import 'package:ledger_server/src/budgets/budget_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class BudgetEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<BudgetOverview> getOverview(Session session, MonthPeriod period) =>
      BudgetService.getOverview(session, period);

  Future<List<BudgetSummary>> getAll(Session session, MonthPeriod period) =>
      BudgetService.getAll(session, period);

  Future<BudgetSummary> get(Session session, int id) =>
      BudgetService.get(session, id);

  Future<BudgetSummary> create(Session session, CreateBudgetRequest request) =>
      BudgetService.create(session, request);

  Future<BudgetSummary> update(
    Session session,
    int id,
    UpdateBudgetRequest request,
  ) => BudgetService.update(session, id, request);

  Future<void> delete(Session session, int id) =>
      BudgetService.delete(session, id);
}
