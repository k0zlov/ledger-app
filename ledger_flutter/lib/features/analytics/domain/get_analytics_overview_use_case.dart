import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/use_cases/use_case.dart';
import 'package:ledger/features/analytics/domain/analytics_repository.dart';
import 'package:ledger_client/ledger_client.dart';

final class GetAnalyticsOverviewUseCase
    implements UseCase<AnalyticsSummary, AnalyticsFilter> {
  const GetAnalyticsOverviewUseCase(this._repository);

  final AnalyticsRepository _repository;

  @override
  Future<Either<Failure, AnalyticsSummary>> call(
    AnalyticsFilter params,
  ) async => (await _repository.getOverview(params)).flatMap(
    (overview) => LedgerCalendar.sameMonth(overview.period, params.period)
        ? right(overview)
        : left(
            const ServerFailure(
              'Ledger returned a different reporting month. Try again.',
              reason: 'analytics.periodMismatch',
            ),
          ),
  );
}
