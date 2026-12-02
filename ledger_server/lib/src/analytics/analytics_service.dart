import 'package:ledger_server/src/analytics/financial_reporting.dart';
import 'package:ledger_server/src/auth/session_user.dart';
import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

class AnalyticsService {
  static Future<AnalyticsSummary> getOverview(
    Session session,
    AnalyticsFilter filter,
  ) {
    final owner = requireAuthUserId(session);
    final window = FinancialReporting.window(filter.period);
    return session.db.transaction(
      (transaction) async {
        final accountId = filter.accountId;
        if (accountId != null) {
          final account = await Account.db.findFirstRow(
            session,
            where: (t) => t.authUserId.equals(owner) & t.id.equals(accountId),
            transaction: transaction,
          );
          if (account == null) {
            throw ReportingException(
              reason: ReportingErrorReason.accountNotFound,
              message: 'Account not found.',
              field: 'accountId',
            );
          }
        }
        final report = await FinancialReporting.read(
          session,
          filter.period,
          window,
          transaction,
          accountId: accountId,
        );
        return report.summary;
      },
      settings: const TransactionSettings(
        isolationLevel: IsolationLevel.repeatableRead,
      ),
    );
  }
}
