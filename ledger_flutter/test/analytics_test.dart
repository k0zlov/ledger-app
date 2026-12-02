import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/services/financial_data_invalidation_service.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/ui_kit/charts/ledger_charts.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/features/accounts/domain/get_accounts_use_case.dart';
import 'package:ledger/features/analytics/data/analytics_provider.dart';
import 'package:ledger/features/analytics/data/analytics_repository_impl.dart';
import 'package:ledger/features/analytics/domain/analytics_repository.dart';
import 'package:ledger/features/analytics/domain/get_analytics_overview_use_case.dart';
import 'package:ledger/features/analytics/view/analytics_cubit.dart';
import 'package:ledger/features/analytics/view/analytics_screen.dart';
import 'package:ledger/features/analytics/view/analytics_state.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'analytics_fixture.dart';
import 'auth_fixture.dart';
import 'dashboard_fixture.dart';
import 'transactions_fixture.dart';

class _Endpoint extends Mock implements EndpointAnalytics {}

final _december = MonthPeriod(year: 2026, month: 12);
final _november = MonthPeriod(year: 2026, month: 11);
final UuidValue _owner = dashboardFixtureOwner;

final _archivedAccount = Account(
  id: 1,
  authUserId: _owner,
  name: 'Historical Cash',
  icon: 'wallet',
  color: '#1356AC',
  type: AccountType.cash,
  isArchived: true,
  initialBalance: 0,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

AnalyticsCubit _cubit(
  AnalyticsRepository repository, {
  MockAccountRepository? accounts,
  FinancialDataInvalidationService? invalidations,
}) {
  final accountRepository = accounts ?? MockAccountRepository();
  if (accounts == null) {
    when(() => accountRepository.getAll(true)).thenAnswer(
      (_) async =>
          right([AccountSummary(account: _archivedAccount, balance: 0)]),
    );
  }
  return AnalyticsCubit(
    GetAnalyticsOverviewUseCase(repository),
    GetAccountsUseCase(accountRepository),
    now: () => DateTime(2026, 12),
    invalidations: invalidations?.analyticsChangesFor(_owner),
    referenceInvalidations: invalidations?.referenceChangesFor(_owner),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    registerFallbackValue(AnalyticsFilter(period: _december));
  });

  test(
    'generated RPC, typed account failure and mismatched reporting month',
    () async {
      final client = MockLedgerClient();
      final endpoint = _Endpoint();
      final filter = AnalyticsFilter(period: _december, accountId: 1);
      final overview = analyticsFixture(_december);
      when(() => client.analytics).thenReturn(endpoint);
      when(
        () => endpoint.getOverview(filter),
      ).thenAnswer((_) async => overview);
      final get = GetAnalyticsOverviewUseCase(
        AnalyticsRepositoryImpl(AnalyticsProvider(client)),
      );
      expect((await get(filter)).getRight().toNullable(), same(overview));
      when(
        () => endpoint.getOverview(filter),
      ).thenAnswer((_) async => analyticsFixture(_november));
      expect((await get(filter)).getLeft().toNullable(), isA<ServerFailure>());
      when(() => endpoint.getOverview(filter)).thenThrow(
        ReportingException(
          reason: ReportingErrorReason.accountNotFound,
          message: 'Account not found.',
          field: 'accountId',
        ),
      );
      expect(
        (await get(filter)).getLeft().toNullable(),
        isA<NotFoundFailure>().having(
          (failure) => failure.field,
          'field',
          'accountId',
        ),
      );
    },
  );

  test(
    'rapid reporting and account changes discard stale results; tabs reuse data',
    () async {
      final repo = MockAnalyticsRepository();
      final december = Completer<Either<Failure, AnalyticsSummary>>();
      final november = Completer<Either<Failure, AnalyticsSummary>>();
      final requested = <AnalyticsFilter>[];
      when(() => repo.getOverview(any())).thenAnswer((invocation) async {
        final filter = invocation.positionalArguments.single as AnalyticsFilter;
        requested.add(filter);
        if (filter.accountId == 1) return right(analyticsFixture(_november));
        return filter.period.month == 12 ? december.future : november.future;
      });
      final cubit = _cubit(repo);
      addTearDown(cubit.close);
      final initializing = cubit.initialize();
      expect(cubit.state.period.month, 12);
      expect(cubit.state.accountId, isNull);
      final changing = cubit.selectPeriod(_november);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.overview, isNull);
      expect(cubit.state.accounts.single.isArchived, isTrue);
      await cubit.selectAccount(1);
      expect(cubit.state.overview, isNotNull);
      december.complete(right(analyticsFixture(_december, empty: true)));
      november.complete(right(analyticsFixture(_november, empty: true)));
      await Future.wait([initializing, changing]);
      expect(cubit.state.overview?.financialSummary.netCashFlow, -12550);
      expect(requested.map((f) => (f.period.month, f.accountId)), [
        (12, null),
        (11, null),
        (11, 1),
      ]);
      cubit
        ..selectTab(AnalyticsTab.categories)
        ..selectTab(AnalyticsTab.forecast)
        ..selectTab(AnalyticsTab.overview);
      expect(requested, hasLength(3));
    },
  );

  test(
    'accounts failure is independent, refresh retains data, retry resets missing account',
    () async {
      final repo = MockAnalyticsRepository();
      final accounts = MockAccountRepository();
      final summary = analyticsFixture(_december);
      when(
        () => repo.getOverview(any()),
      ).thenAnswer((_) async => right(summary));
      when(
        () => accounts.getAll(true),
      ).thenAnswer((_) async => left(transactionsTestFailure));
      final cubit = _cubit(repo, accounts: accounts);
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(cubit.state.accountsFailure, transactionsTestFailure);
      expect(cubit.state.overview, summary);
      when(() => accounts.getAll(true)).thenAnswer(
        (_) async =>
            right([AccountSummary(account: _archivedAccount, balance: 0)]),
      );
      await cubit.loadAccounts();
      await cubit.selectAccount(1);
      final request = Completer<Either<Failure, AnalyticsSummary>>();
      when(() => repo.getOverview(any())).thenAnswer((_) => request.future);
      final refresh = cubit.refresh();
      expect(cubit.state.refreshing, isTrue);
      expect(cubit.state.overview, same(summary));
      request.complete(left(transactionsTestFailure));
      await refresh;
      expect(cubit.state.failure, transactionsTestFailure);
      expect(cubit.state.overview, same(summary));
      when(() => repo.getOverview(any())).thenAnswer((invocation) async {
        final filter = invocation.positionalArguments.single as AnalyticsFilter;
        return filter.accountId == null
            ? right(summary)
            : left(
                const NotFoundFailure(
                  'Missing account',
                  reason: 'reporting.accountNotFound',
                ),
              );
      });
      cubit.setActive(true);
      await cubit.retry();
      expect(cubit.state.accountId, isNull);
      expect(cubit.state.accountUnavailable, isTrue);
      expect(cubit.state.accounts, isEmpty);
      expect(cubit.state.failure, isNull);
    },
  );

  test(
    'financial invalidation coalesces while inactive and ignores budgets and other owners',
    () async {
      final repo = AnalyticsFixtureRepository();
      final invalidation = FinancialDataInvalidationService();
      addTearDown(invalidation.dispose);
      final accounts = MockAccountRepository();
      when(() => accounts.getAll(true)).thenAnswer(
        (_) async =>
            right([AccountSummary(account: _archivedAccount, balance: 0)]),
      );
      final cubit = _cubit(
        repo,
        invalidations: invalidation,
        accounts: accounts,
      );
      await cubit.initialize();
      cubit.setActive(true);
      invalidation
        ..notify(_owner, budgetsOnly: true)
        ..notify(
          UuidValue.fromString('5cc1d5b4-bd45-4831-8709-17600cdd2fe1'),
          references: true,
        );
      await Future<void>.delayed(Duration.zero);
      expect(repo.requested, hasLength(1));
      cubit.setActive(false);
      invalidation
        ..notify(_owner)
        ..notify(_owner, references: true);
      await Future<void>.delayed(Duration.zero);
      expect(repo.requested, hasLength(1));
      when(() => accounts.getAll(true)).thenAnswer(
        (_) async => right([
          AccountSummary(
            account: _archivedAccount.copyWith(
              isArchived: false,
              name: 'Restored Cash',
            ),
            balance: 0,
          ),
        ]),
      );
      cubit.setActive(true);
      await Future<void>.delayed(Duration.zero);
      expect(repo.requested, hasLength(2));
      expect(cubit.state.accounts.single.name, 'Restored Cash');
      expect(cubit.state.accounts.single.isArchived, isFalse);
      verify(() => accounts.getAll(true)).called(2);
      await cubit.close();
      invalidation.notify(_owner, references: true);
      await Future<void>.delayed(Duration.zero);
      expect(repo.requested, hasLength(2));
    },
  );

  for (final width in [320.0, 390.0, 840.0, 1024.0, 1440.0]) {
    testWidgets('reports historical data and preserves layout at $width', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 1320);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repo = AnalyticsFixtureRepository();
      final cubit = _cubit(repo);
      addTearDown(cubit.close);
      final desktop = width >= 840;
      final settings = authUser(_owner).settings.copyWith(
        currency: 'EUR',
        locale: 'de',
      );
      await cubit.initialize();
      await _mount(tester, cubit, desktop: desktop, settings: settings);
      final signed = LedgerMoney.format(-12550, currency: 'EUR', locale: 'de');
      expect(find.text(signed), findsOneWidget);
      expect(find.textContaining(RegExp(r'-125,5\s*%')), findsOneWidget);
      final line = tester.widget<LedgerLineChart>(find.byType(LedgerLineChart));
      final bar = tester.widget<LedgerBarChart>(find.byType(LedgerBarChart));
      expect(line.series.single.amounts, [
        22550,
        0,
        22550,
        22550,
        22550,
        22550,
      ]);
      expect(bar.series.first.amounts, [10000, 0, 10000, 10000, 10000, 10000]);
      expect(bar.labels, line.labels);
      if (!desktop) {
        expect(
          tester.getTopLeft(find.byType(LedgerLineChart)).dy,
          lessThan(tester.getTopLeft(find.byType(LedgerBarChart)).dy),
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'archived options, same-summary category drill-down and theme changes',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1440, 1024);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repo = AnalyticsFixtureRepository();
      final cubit = _cubit(repo);
      addTearDown(cubit.close);
      await cubit.initialize();
      final settings = authUser(_owner).settings;
      final key = GlobalKey();
      (int, int?, int)? drillDown;
      await _mount(
        tester,
        cubit,
        desktop: true,
        settings: settings,
        key: key,
        onCategory: (period, account, category) =>
            drillDown = (period.month, account, category),
      );
      final control = tester.widget<LedgerSelect<int>>(
        find.byType(LedgerSelect<int>),
      );
      expect(control.options.map((o) => o.label), [
        'All Accounts',
        'Historical Cash (Archived)',
      ]);
      control.onChanged?.call(1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      final row = find.bySemanticsLabel(
        RegExp('View expense transactions for Groceries'),
      );
      await tester.ensureVisible(row);
      await tester.tap(row);
      expect(drillDown, (12, 1, 1));
      expect(repo.requested, hasLength(2));
      await _mount(
        tester,
        cubit,
        desktop: true,
        settings: settings,
        key: key,
        dark: true,
      );
      expect(find.text('Category Breakdown'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(AnalyticsScreen))).brightness,
        Brightness.dark,
      );
      expect(repo.requested, hasLength(2));
    },
  );

  testWidgets('empty reports draw six zero months without a fake donut slice', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 1024);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repo = MockAnalyticsRepository();
    when(
      () => repo.getOverview(any()),
    ).thenAnswer((_) async => right(analyticsFixture(_december, empty: true)));
    final cubit = _cubit(repo);
    addTearDown(cubit.close);
    await cubit.initialize();
    await _mount(
      tester,
      cubit,
      desktop: true,
      settings: authUser(_owner).settings,
    );
    expect(find.text('No expenses for these filters'), findsOneWidget);
    expect(
      tester.widget<LedgerDonutChart>(find.byType(LedgerDonutChart)).slices,
      isEmpty,
    );
    final chart = tester.widget<LedgerLineChart>(find.byType(LedgerLineChart));
    expect(chart.series.single.amounts, List.filled(6, 0));
    expect(find.text('0%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _mount(
  WidgetTester tester,
  AnalyticsCubit cubit, {
  required bool desktop,
  required UserSettings settings,
  void Function(MonthPeriod, int?, int)? onCategory,
  Key? key,
  bool dark = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      home: Scaffold(
        body: LedgerShellLayout(
          wide: desktop,
          child: BlocProvider.value(
            value: cubit,
            child: AnalyticsScreen(
              key: key,
              settings: settings,
              onCategory: onCategory ?? (_, _, _) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
