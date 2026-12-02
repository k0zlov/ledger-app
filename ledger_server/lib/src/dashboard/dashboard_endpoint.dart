import 'package:ledger_server/src/dashboard/dashboard_service.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class DashboardEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<DashboardSummary> getOverview(Session session, MonthPeriod period) =>
      DashboardService.getOverview(session, period);
}
