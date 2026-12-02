import 'package:ledger_client/ledger_client.dart';

final class DashboardProvider {
  const DashboardProvider(this._client);

  final Client _client;

  Future<DashboardSummary> getOverview(MonthPeriod period) =>
      _client.dashboard.getOverview(period);
}
