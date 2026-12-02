import 'package:ledger_server/src/analytics/analytics_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class AnalyticsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<AnalyticsSummary> getOverview(
    Session session,
    AnalyticsFilter filter,
  ) => AnalyticsService.getOverview(session, filter);
}
