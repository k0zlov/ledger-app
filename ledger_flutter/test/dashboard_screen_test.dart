import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/charts/ledger_charts.dart';
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/features/dashboard/domain/get_dashboard_overview_use_case.dart';
import 'package:ledger/features/dashboard/view/dashboard_cubit.dart';
import 'package:ledger/features/dashboard/view/dashboard_screen.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

import 'dashboard_fixture.dart';

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets(
    'desktop shows backend amounts, chronological charts, and overspending',
    (tester) async {
      _viewport(tester, const Size(1132, 1024));
      final (cubit, repository) = await _load(populated: true);
      MonthPeriod? viewAll;
      await tester.pumpWidget(
        _app(
          cubit,
          desktop: true,
          settings: _settings(
            currency: 'USD',
            dateFormat: DateFormatType.yearMonthDay,
          ),
          onViewTransactions: (period) => viewAll = period,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LedgerKpiCard), findsNWidgets(4));
      expect(find.text(r'$103,450.00'), findsOneWidget);
      expect(find.text('Forecast unavailable'), findsOneWidget);
      final bar = tester.widget<LedgerBarChart>(find.byType(LedgerBarChart));
      expect(bar.labels, ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']);
      expect(bar.series.first.amounts, List.filled(6, 200000));
      final budget = tester.widget<LedgerBudgetCard>(
        find.byType(LedgerBudgetCard),
      );
      expect(budget.status, LedgerBudgetStatus.exceeded);
      expect(find.text('125% used'), findsOneWidget);
      expect(find.text(r'-$25.00 remaining'), findsOneWidget);
      expect(find.textContaining('Groceries · 2026-12-27'), findsOneWidget);
      expect(find.text('Move to savings'), findsOneWidget);
      expect(find.text('Fifth transaction'), findsOneWidget);
      await tester.tap(find.text('View All'));
      expect((viewAll?.year, viewAll?.month), (2026, 12));
      expect(repository.requested, hasLength(1));
    },
  );

  testWidgets(
    'mobile uses the line chart, compact period picker, and the transaction creation callback',
    (tester) async {
      _viewport(tester, const Size(320, 844));
      final (cubit, repository) = await _load(populated: true);
      var add = false;
      await tester.pumpWidget(
        _app(
          cubit,
          desktop: false,
          settings: _settings(),
          onAdd: () => add = true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LedgerKpiCard), findsNWidgets(3));
      expect(find.byType(LedgerLineChart), findsOneWidget);
      expect(find.byType(LedgerDonutChart), findsNothing);
      expect(find.text('Budgets & Forecast'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(_tooltip('Reporting month (December 2026)'));
      await tester.pumpAndSettle();
      expect(find.text('Reporting Month'), findsOneWidget);
      await tester.tap(find.text('Nov').last);
      await tester.pumpAndSettle();
      expect(cubit.state.period.month, 11);
      expect(repository.requested, hasLength(2));
      await tester.tap(_tooltip('Add Transaction'));
      await tester.pumpAndSettle();
      expect(add, isTrue);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _app(
          cubit,
          desktop: false,
          settings: _settings(currency: 'EUR', locale: 'uk'),
        ),
      );
      await tester.pumpAndSettle();
      final axisLabel = find.textContaining('тис.').first;
      final label = tester.widget<Text>(axisLabel);
      expect(
        tester.getSize(axisLabel).width,
        greaterThanOrEqualTo(
          TextPainter.computeWidth(
            text: TextSpan(text: label.data, style: label.style),
            textDirection: TextDirection.ltr,
          ),
        ),
      );
      expect(repository.requested, hasLength(2));
    },
  );

  testWidgets(
    'empty overview renders zero chart values and reacts to theme and preferences',
    (tester) async {
      _viewport(tester, const Size(1132, 1060));
      final (cubit, repository) = await _load();
      final light = _settings();
      await tester.pumpWidget(_app(cubit, desktop: true, settings: light));
      await tester.pumpAndSettle();
      expect(find.text('No expense categories this month'), findsOneWidget);
      expect(find.text('No transactions this month'), findsOneWidget);
      expect(find.text('No budgets configured for this month'), findsOneWidget);
      expect(
        tester
            .widget<LedgerBarChart>(find.byType(LedgerBarChart))
            .series
            .first
            .amounts,
        List.filled(6, 0),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        _app(
          cubit,
          desktop: true,
          dark: true,
          settings: _settings(currency: 'EUR', locale: 'uk'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(LedgerMoney.format(0, currency: 'EUR', locale: 'uk')),
        findsNWidgets(4),
      );
      final screen = tester.element(find.byType(DashboardScreen));
      expect(
        screen.ledgerTheme.colors.background,
        LedgerTheme.dark.colors.background,
      );
      expect(repository.requested, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _tooltip(String label) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == label,
);

void _viewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<(DashboardCubit, DashboardFixtureRepository)> _load({
  bool populated = false,
}) async {
  final repository = DashboardFixtureRepository(populated: populated);
  final cubit = DashboardCubit(
    GetDashboardOverviewUseCase(repository),
    now: () => DateTime(2026, 12),
  );
  addTearDown(cubit.close);
  await cubit.initialize();
  return (cubit, repository);
}

UserSettings _settings({
  String currency = 'UAH',
  String locale = 'en',
  DateFormatType dateFormat = DateFormatType.dayMonthYear,
}) => UserSettings(
  authUserId: dashboardFixtureOwner,
  currency: currency,
  locale: locale,
  dateFormat: dateFormat,
  updatedAt: DateTime.utc(2026),
);

void _ignore() {}

void _ignorePeriod(MonthPeriod _) {}

Widget _app(
  DashboardCubit cubit, {
  required bool desktop,
  required UserSettings settings,
  bool dark = false,
  VoidCallback onAdd = _ignore,
  ValueChanged<MonthPeriod> onViewTransactions = _ignorePeriod,
}) => MaterialApp(
  theme: dark ? AppTheme.dark : AppTheme.light,
  home: Scaffold(
    body: LedgerShellLayout(
      wide: desktop,
      child: BlocProvider.value(
        value: cubit,
        child: DashboardScreen(
          settings: settings,
          onViewTransactions: onViewTransactions,
          onAddTransaction: onAdd,
          onEditTransaction: (_) {},
        ),
      ),
    ),
  ),
);
