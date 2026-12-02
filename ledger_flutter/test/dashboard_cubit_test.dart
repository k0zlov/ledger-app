import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/dashboard/data/dashboard_provider.dart';
import 'package:ledger/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:ledger/features/dashboard/domain/dashboard_repository.dart';
import 'package:ledger/features/dashboard/domain/get_dashboard_overview_use_case.dart';
import 'package:ledger/features/dashboard/view/dashboard_cubit.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:mocktail/mocktail.dart';

import 'dashboard_fixture.dart';

class _Client extends Mock implements Client {}

class _DashboardEndpoint extends Mock implements EndpointDashboard {}

class _Repository extends Mock implements DashboardRepository {}

const _network = NetworkFailure('Try again.', reason: 'network.unavailable');
final _month = MonthPeriod(month: 12, year: 2026);

void main() {
  test(
    'provider, repository, and use case return the generated overview',
    () async {
      final client = _Client();
      final endpoint = _DashboardEndpoint();
      final overview = dashboardFixture(_month);
      when(() => client.dashboard).thenReturn(endpoint);
      when(
        () => endpoint.getOverview(_month),
      ).thenAnswer((_) async => overview);
      final useCase = GetDashboardOverviewUseCase(
        DashboardRepositoryImpl(DashboardProvider(client)),
      );

      expect((await useCase(_month)).getRight().toNullable(), same(overview));
      verify(() => endpoint.getOverview(_month)).called(1);
    },
  );

  test(
    'repository maps typed reporting exceptions using the shared mapper',
    () async {
      final client = _Client();
      final endpoint = _DashboardEndpoint();
      when(() => client.dashboard).thenReturn(endpoint);
      when(() => endpoint.getOverview(_month)).thenThrow(
        ReportingException(
          reason: ReportingErrorReason.invalidPeriod,
          message: 'Invalid month.',
          field: 'month',
        ),
      );
      final result = await DashboardRepositoryImpl(
        DashboardProvider(client),
      ).getOverview(_month);

      expect(
        result.getLeft().toNullable(),
        const ValidationFailure(
          'Invalid month.',
          reason: 'reporting.invalidPeriod',
          field: 'month',
        ),
      );
    },
  );

  test(
    'initializes the current local month once and accepts an empty overview',
    () async {
      final repository = DashboardFixtureRepository();
      final cubit = DashboardCubit(
        GetDashboardOverviewUseCase(repository),
        now: () => DateTime(2026, 12, 1, 1),
      );
      addTearDown(cubit.close);

      expect(cubit.state.loading, isTrue);
      await cubit.initialize();
      await cubit.initialize();

      expect(repository.requested, hasLength(1));
      expect(cubit.state.period.year, 2026);
      expect(cubit.state.period.month, 12);
      expect(cubit.state.overview?.totalBalance, 0);
      expect(cubit.state.overview?.recentTransactions, isEmpty);
      expect(cubit.state.failure, isNull);
    },
  );

  test('retry reloads the failed reporting period', () async {
    final repository = _Repository();
    final cubit = DashboardCubit(
      GetDashboardOverviewUseCase(repository),
      now: () => DateTime(2026, 12),
    );
    addTearDown(cubit.close);
    final period = cubit.state.period;
    final overview = dashboardFixture(period);
    when(
      () => repository.getOverview(period),
    ).thenAnswer((_) async => left(_network));

    await cubit.initialize();
    expect(cubit.state.failure, _network);
    expect(cubit.state.overview, isNull);
    when(
      () => repository.getOverview(period),
    ).thenAnswer((_) async => right(overview));

    await cubit.retry();
    expect(cubit.state.overview, same(overview));
    expect(cubit.state.failure, isNull);
    verify(() => repository.getOverview(period)).called(2);
  });

  test(
    'rapid month changes discard both old data and out-of-order responses',
    () async {
      final repository = _Repository();
      final cubit = DashboardCubit(
        GetDashboardOverviewUseCase(repository),
        now: () => DateTime(2026, 12),
      );
      addTearDown(cubit.close);
      final initial = cubit.state.period;
      final earlier = MonthPeriod(month: 11, year: 2026);
      final latest = MonthPeriod(month: 10, year: 2026);
      final earlierResult = Completer<Either<Failure, DashboardSummary>>();
      final latestResult = Completer<Either<Failure, DashboardSummary>>();
      when(
        () => repository.getOverview(initial),
      ).thenAnswer((_) async => right(dashboardFixture(initial)));
      // The Cubit copies the mutable generated period at the selection boundary.
      registerFallbackValue(_month);
      when(
        () => repository.getOverview(
          any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 11)),
        ),
      ).thenAnswer((_) => earlierResult.future);
      when(
        () => repository.getOverview(
          any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 10)),
        ),
      ).thenAnswer((_) => latestResult.future);

      await cubit.initialize();
      final firstRequest = cubit.selectPeriod(earlier);
      expect(cubit.state.period.month, 11);
      expect(cubit.state.overview, isNull);
      final lastRequest = cubit.selectPeriod(latest);
      final lastOverview = dashboardFixture(latest, populated: true);
      latestResult.complete(right(lastOverview));
      await lastRequest;
      earlierResult.complete(left(_network));
      await firstRequest;
      expect(cubit.state.period.month, 10);
      expect(cubit.state.overview, same(lastOverview));
      expect(cubit.state.failure, isNull);
    },
  );

  test('background refresh preserves current data on failure', () async {
    final repository = _Repository();
    final cubit = DashboardCubit(
      GetDashboardOverviewUseCase(repository),
      now: () => DateTime(2026, 12),
    );
    addTearDown(cubit.close);
    final period = cubit.state.period;
    final overview = dashboardFixture(period, populated: true);
    final refreshed = Completer<Either<Failure, DashboardSummary>>();
    when(
      () => repository.getOverview(period),
    ).thenAnswer((_) async => right(overview));
    await cubit.initialize();
    when(
      () => repository.getOverview(period),
    ).thenAnswer((_) => refreshed.future);

    final pending = cubit.refresh();
    await cubit.refresh();
    expect(cubit.state.refreshing, isTrue);
    expect(cubit.state.overview, same(overview));
    refreshed.complete(left(_network));
    await pending;
    expect(cubit.state.overview, same(overview));
    expect(cubit.state.failure, _network);
    expect(cubit.state.refreshing, isFalse);
    verify(() => repository.getOverview(period)).called(2);
  });
}
