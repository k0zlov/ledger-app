import 'package:ledger_client/ledger_client.dart';

final class AnalyticsProvider {
  const AnalyticsProvider(this._client);

  final Client _client;

  Future<AnalyticsSummary> getOverview(AnalyticsFilter filter) =>
      _client.analytics.getOverview(filter);
}
