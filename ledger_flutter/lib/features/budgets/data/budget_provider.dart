import 'package:ledger_client/ledger_client.dart';

final class BudgetProvider {
  const BudgetProvider(this._client);

  final Client _client;

  Future<BudgetOverview> getOverview(MonthPeriod period) =>
      _client.budget.getOverview(period);

  Future<BudgetSummary> get(int id) => _client.budget.get(id);

  Future<BudgetSummary> create(CreateBudgetRequest request) =>
      _client.budget.create(request);

  Future<BudgetSummary> update(int id, UpdateBudgetRequest request) =>
      _client.budget.update(id, request);

  Future<void> delete(int id) => _client.budget.delete(id);
}
