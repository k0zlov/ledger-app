import 'dart:async';
import 'dart:ui' show SemanticsRole, SemanticsValidationResult;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger/application.dart';
import 'package:ledger/core/infrastructure/local_preferences.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/navigation_service.dart';
import 'package:ledger/core/navigation/routes.dart';
import 'package:ledger/core/navigation/screen_factory.dart';
import 'package:ledger/core/services/financial_data_invalidation_service.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:ledger/di_container.dart';
import 'package:ledger/features/accounts/domain/account_repository.dart';
import 'package:ledger/features/accounts/view/accounts_cubit.dart';
import 'package:ledger/features/accounts/view/accounts_screen.dart';
import 'package:ledger/features/analytics/domain/analytics_repository.dart';
import 'package:ledger/features/analytics/view/analytics_cubit.dart';
import 'package:ledger/features/analytics/view/analytics_screen.dart';
import 'package:ledger/features/analytics/view/analytics_state.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger/features/auth/view/auth_cubit.dart';
import 'package:ledger/features/auth/view/auth_state.dart';
import 'package:ledger/features/budgets/domain/budget_repository.dart';
import 'package:ledger/features/budgets/view/budgets_cubit.dart';
import 'package:ledger/features/budgets/view/budgets_screen.dart';
import 'package:ledger/features/categories/domain/category_repository.dart';
import 'package:ledger/features/dashboard/domain/dashboard_repository.dart';
import 'package:ledger/features/dashboard/view/dashboard_cubit.dart';
import 'package:ledger/features/dashboard/view/dashboard_screen.dart';
import 'package:ledger/features/settings/domain/settings_repository.dart';
import 'package:ledger/features/settings/view/settings_screen.dart';
import 'package:ledger/features/transactions/domain/transaction_repository.dart';
import 'package:ledger/features/transactions/view/transaction_form_screen.dart';
import 'package:ledger/features/transactions/view/transactions_cubit.dart';
import 'package:ledger/features/transactions/view/transactions_screen.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'analytics_fixture.dart';
import 'auth_fixture.dart';
import 'dashboard_fixture.dart';
import 'transactions_fixture.dart';

class _BudgetRepository extends Mock implements BudgetRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(getIt.reset);
  setUpAll(() {
    registerFallbackValue(TransactionFilter());
    registerFallbackValue(
      CreateTransactionRequest(
        type: TransactionType.expense,
        accountId: 1,
        amount: 1,
        date: DateTime.utc(2026),
      ),
    );
    registerFallbackValue(UpdateUserSettingsRequest());
    registerFallbackValue(MonthPeriod(year: 2026, month: 11));
    registerFallbackValue((
      includeArchived: false,
      type: null as CategoryType?,
    ));
  });

  test(
    'dependency registration awaits infrastructure and owns one client and router',
    () async {
      final client = Client('http://localhost:8080/');
      final pending = Completer<Client>();
      var factoryCalls = 0;
      final initialization = registerDependencies(
        clientFactory: () {
          factoryCalls++;
          return pending.future;
        },
      );
      expect(getIt.isReadySync<Client>(), isFalse);
      pending.complete(client);
      await initialization;

      expect(factoryCalls, 1);
      expect(getIt<Client>(), same(client));
      expect(getIt<GoRouter>(), same(getIt<GoRouter>()));
      expect(getIt<NavigationService>(), same(getIt<NavigationService>()));
      final prefs = getIt<LocalPreferences>();
      expect(prefs.themeMode, AppThemeMode.system);
      expect(await prefs.cacheThemeMode(AppThemeMode.dark), isTrue);
      expect(prefs.themeMode, AppThemeMode.dark);
    },
  );

  testWidgets(
    'generated shell routes use ScreenFactory and the initialized user theme',
    (tester) async {
      final dashboard = DashboardFixtureRepository();
      final settingsRepository = MockSettingsRepository();
      final analytics = AnalyticsFixtureRepository();
      final transactions = MockTransactionRepository();
      final budget = _BudgetRepository();
      final requestedBudgetMonths = <int>[];
      when(() => budget.getOverview(any())).thenAnswer((invocation) async {
        final period = invocation.positionalArguments.single as MonthPeriod;
        requestedBudgetMonths.add(period.month);
        return right(
          BudgetOverview(
            period: period,
            budgets: [],
            totalBudget: 0,
            totalSpent: 0,
            remaining: 0,
            usagePercentage: 0,
            totalExpenses: 0,
            categoryBreakdown: [],
          ),
        );
      });
      final references = TransactionFixtureReferences();
      when(() => transactions.getAll(any())).thenAnswer(
        (_) async => right(transactionPage(transactionRows)),
      );
      when(() => transactions.create(any())).thenAnswer(
        (_) async => right(transactionRows.first),
      );
      await tester.runAsync(() async {
        await registerDependencies(
          clientFactory: () async => Client('http://localhost:8080/'),
        );
        await getIt<LocalPreferences>().cacheThemeMode(AppThemeMode.light);
        final repository = MockAuthRepository();
        final owner = UuidValue.fromString(
          '5cc1d5b4-bd45-4831-8709-17600cdd2fe1',
        );
        when(() => repository.userId).thenReturn(owner);
        when(
          () => repository.sessionChanges,
        ).thenAnswer((_) => const Stream.empty());
        when(
          () => repository.rejectedSessions,
        ).thenAnswer((_) => const Stream.empty());
        when(repository.restoreSession).thenAnswer((_) async => right(unit));
        when(repository.signOut).thenAnswer((_) async => right(unit));
        when(
          repository.initializeUser,
        ).thenAnswer((_) async => right(authUser(owner)));
        await getIt.unregister<AuthRepository>();
        getIt.registerSingleton<AuthRepository>(repository);
        await getIt.unregister<SettingsRepository>();
        getIt.registerSingleton<SettingsRepository>(settingsRepository);
        when(() => settingsRepository.update(any())).thenAnswer(
          (_) async => right(
            authUser(owner).settings.copyWith(
              locale: 'uk',
              currency: 'EUR',
              theme: AppThemeMode.system,
              dateFormat: DateFormatType.yearMonthDay,
            ),
          ),
        );
        await getIt.unregister<DashboardRepository>();
        getIt.registerSingleton<DashboardRepository>(dashboard);
        await getIt.unregister<AnalyticsRepository>();
        getIt.registerSingleton<AnalyticsRepository>(analytics);
        await getIt.unregister<BudgetRepository>();
        getIt.registerSingleton<BudgetRepository>(budget);
        await getIt.unregister<TransactionRepository>();
        getIt.registerSingleton<TransactionRepository>(transactions);
        await getIt.unregister<AccountRepository>();
        getIt.registerSingleton<AccountRepository>(references.accounts);
        await getIt.unregister<CategoryRepository>();
        getIt.registerSingleton<CategoryRepository>(references.categories);
      });
      final chrome = $appRoutes.whereType<ShellRoute>().single;
      expect(chrome.routes.whereType<StatefulShellRoute>(), hasLength(1));
      expect(const BootstrapRoute().location, '/');
      final router = getIt<GoRouter>();

      await tester.pumpWidget(ScreenFactory.renderApplication());
      getIt<NavigationService>().goToStart();
      await tester.pumpAndSettle();
      final app = tester.widget<Application>(find.byType(Application));
      expect(app.router, same(router));
      expect(app.themeMode, ThemeMode.dark);
      expect(router.state.uri.path, const DashboardRoute().location);
      expect(find.byType(LedgerApplicationShell), findsOneWidget);
      expect(
        tester
            .element(find.byType(LedgerApplicationShell))
            .ledgerTheme
            .colors
            .background,
        LedgerTheme.dark.colors.background,
      );
      expect(getIt<AuthCubit>(), same(getIt<AuthCubit>()));
      expect(getIt<LocalPreferences>().themeMode, AppThemeMode.light);
      final context = tester.element(find.byType(DashboardScreen));
      final cubit = BlocProvider.of<DashboardCubit>(context);
      await cubit.selectPeriod(MonthPeriod(year: 2026, month: 11));
      await tester.pumpAndSettle();

      router.go(const TransactionsRoute().location);
      await tester.pumpAndSettle();
      final list = tester
          .element(find.byType(TransactionsScreen))
          .read<TransactionsCubit>();
      expect(list.state.filter.startDate, isNull);
      router.go(const DashboardRoute().location);
      await tester.pumpAndSettle();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 1024);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpAndSettle();
      expect(
        BlocProvider.of<DashboardCubit>(
          tester.element(find.byType(DashboardScreen)),
        ),
        same(cubit),
      );
      expect(cubit.state.period.month, 11);
      expect(dashboard.requested, hasLength(2));

      await tester.ensureVisible(find.text('View All'));
      await tester.tap(find.text('View All'));
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(TransactionsScreen))
            .read<TransactionsCubit>(),
        same(list),
      );
      expect(list.state.filter.startDate, DateTime.utc(2026, 11));
      expect(list.state.filter.endDate, DateTime.utc(2026, 11, 30));
      getIt<FinancialDataInvalidationService>().notify(
        getIt<AuthCubit>().state is AuthReady
            ? (getIt<AuthCubit>().state as AuthReady).user.settings.authUserId
            : throw StateError('Expected an authenticated owner'),
      );
      await tester.pumpAndSettle();
      expect(dashboard.requested, hasLength(2));
      router.go(const DashboardRoute().location);
      await tester.pumpAndSettle();
      expect(dashboard.requested, hasLength(3));
      expect(dashboard.requested.last.month, 11);

      final add = find.descendant(
        of: find.byType(DashboardScreen),
        matching: find.text('Add Transaction'),
      );
      tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(DashboardScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      await _checkTransactionAccessibility(tester, add);
      final created =
          verify(
                () => transactions.create(captureAny()),
              ).captured.single
              as CreateTransactionRequest;
      expect(created.amount, 1250);
      expect(created.categoryId, transactionRows.first.category!.id);
      expect(created.accountId, 2);

      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byType(TransactionFormScreen), findsOneWidget);
      expect(find.byType(Dialog), findsOneWidget);
      tester.view.physicalSize = const Size(320, 740);
      await tester.pumpAndSettle();
      expect(find.byType(TransactionFormScreen), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionFormScreen), findsNothing);

      tester.view.physicalSize = const Size(1440, 1024);
      const january = BudgetsRoute(year: 2026, month: 1);
      router.go(january.location);
      await tester.pumpAndSettle();
      final budgets = tester
          .element(find.byType(BudgetsScreen))
          .read<BudgetsCubit>();
      expect(budgets.state.period.month, 1);
      router.go(const DashboardRoute().location);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View All Budgets'));
      await tester.tap(find.text('View All Budgets'));
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byType(BudgetsScreen)).read<BudgetsCubit>(),
        same(budgets),
      );
      expect(budgets.state.period.month, 11);
      expect(requestedBudgetMonths, [1, 11]);

      router.go(const AccountsRoute().location);
      await tester.pumpAndSettle();
      final accountCubit = tester
          .element(find.byType(AccountsScreen))
          .read<AccountsCubit>();
      final menu = find.byWidgetPredicate(
        (widget) => widget is Tooltip && widget.message == 'Actions for Wallet',
      );
      await tester.tap(menu);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(LedgerMenuItem, 'View Transactions'),
        findsOneWidget,
      );
      router.go(const DashboardRoute().location);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(LedgerMenuItem, 'View Transactions'),
        findsNothing,
      );
      router.go(const AccountsRoute().location);
      await tester.pumpAndSettle();
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(LedgerMenuItem, 'View Transactions'),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(TransactionsScreen))
            .read<TransactionsCubit>(),
        same(list),
      );
      expect(router.state.uri.queryParameters['account-id'], '1');
      expect(list.state.filter.accountId, 1);
      expect(list.state.filter.startDate, isNull);

      router.go(const ForecastRoute().location);
      await tester.pumpAndSettle();
      expect(find.text('Forecasting is unavailable'), findsOneWidget);
      expect(analytics.requested, isEmpty);
      await tester.tap(find.text('Overview'));
      await tester.pumpAndSettle();
      expect(analytics.requested, hasLength(1));
      final reporting = tester
          .element(find.byType(AnalyticsScreen))
          .read<AnalyticsCubit>();
      await reporting.selectPeriod(MonthPeriod(year: 2026, month: 11));
      await reporting.selectAccount(1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      final categoryRow = find.bySemanticsLabel(
        RegExp('View expense transactions for Groceries'),
      );
      await tester.ensureVisible(categoryRow);
      await tester.tap(categoryRow);
      await tester.pumpAndSettle();
      expect(
        tester
            .element(find.byType(TransactionsScreen))
            .read<TransactionsCubit>(),
        same(list),
      );
      expect(list.state.filter.accountId, 1);
      expect(list.state.filter.categoryId, 1);
      expect(list.state.filter.type, TransactionType.expense);
      expect(list.state.filter.startDate, DateTime.utc(2026, 11));
      expect(list.state.filter.endDate, DateTime.utc(2026, 11, 30));
      expect(analytics.requested, hasLength(3));

      router.go(
        const TransactionsRoute(year: 2026, month: 10, accountId: 1).location,
      );
      await tester.pumpAndSettle();
      expect(list.state.filter.accountId, 1);
      expect(list.state.filter.categoryId, isNull);
      expect(list.state.filter.startDate, DateTime.utc(2026, 10));
      expect(list.state.filter.endDate, DateTime.utc(2026, 10, 31));

      getIt<NavigationService>().goToTransactions(
        period: MonthPeriod(year: 2026, month: 11),
      );
      await tester.pumpAndSettle();
      expect(list.state.filter.accountId, isNull);
      expect(list.state.filter.categoryId, isNull);
      expect(list.state.filter.type, isNull);
      expect(list.state.filter.startDate, DateTime.utc(2026, 11));

      router.go(const AnalyticsRoute().location);
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byType(AnalyticsScreen)).read<AnalyticsCubit>(),
        same(reporting),
      );
      expect(reporting.state.tab, AnalyticsTab.categories);
      expect(reporting.state.accountId, 1);
      expect(analytics.requested, hasLength(3));
      await tester.ensureVisible(find.text('Forecast'));
      await tester.tap(find.text('Forecast'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const AnalyticsRoute().location);
      expect(find.text('Forecasting is unavailable'), findsOneWidget);
      expect(
        tester.element(find.byType(AnalyticsScreen)).read<AnalyticsCubit>(),
        same(reporting),
      );
      expect(reporting.state.accountId, 1);
      expect(reporting.state.period.month, 11);
      expect(analytics.requested, hasLength(3));
      router.go(const TransactionsRoute().location);
      await tester.pumpAndSettle();
      expect(list.state.filter.startDate, isNull);
      expect(list.state.filter.endDate, isNull);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      router.go(const DashboardRoute().location);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byType(TransactionsScreen), findsOneWidget);
      expect(find.byType(DashboardScreen), findsOneWidget);

      await tester.pumpAndSettle();
      final requests = (
        dashboard.requested.length,
        analytics.requested.length,
        requestedBudgetMonths.length,
      );
      unawaited(router.push<void>(const SettingsRoute().location));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await getIt<AuthCubit>().updateSettings(
        UpdateUserSettingsRequest(
          locale: 'uk',
          currency: 'EUR',
          theme: AppThemeMode.system,
          dateFormat: DateFormatType.yearMonthDay,
        ),
      );
      await tester.pumpAndSettle();
      final updated = tester.widget<Application>(find.byType(Application));
      expect(updated.locale, const Locale('uk'));
      expect(updated.themeMode, ThemeMode.system);
      expect(updated.router, same(router));
      expect(find.text('Налаштування'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(320, 740);
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is LedgerBottomItem &&
              widget.label == 'Операції' &&
              widget.iconOnly,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.element(find.byType(DashboardScreen)).read<DashboardCubit>(),
        same(cubit),
      );
      expect(cubit.state.period.month, 11);
      expect(
        tester
            .widget<DashboardScreen>(find.byType(DashboardScreen))
            .settings
            .currency,
        'EUR',
      );
      expect(
        (
          dashboard.requested.length,
          analytics.requested.length,
          requestedBudgetMonths.length,
        ),
        requests,
      );

      await tester.tap(find.byType(LedgerProfileMenu));
      await tester.pumpAndSettle();
      expect(find.text('Ledger Tester'), findsOneWidget);
      expect(find.text('tester@example.com'), findsOneWidget);
      await tester.tap(find.widgetWithText(LedgerMenuItem, 'Вийти'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const SignInRoute().location);
      expect(
        find.byType(LedgerApplicationShell, skipOffstage: false),
        findsNothing,
      );
      expect(list.isClosed, isTrue);
      expect(cubit.isClosed, isTrue);
      expect(accountCubit.isClosed, isTrue);
      expect(budgets.isClosed, isTrue);
      expect(reporting.isClosed, isTrue);
    },
  );
}

Future<void> _checkTransactionAccessibility(
  WidgetTester tester,
  Finder add,
) async {
  final handle = tester.ensureSemantics();
  try {
    await tester.pump();
    expect(
      tester
          .getSemantics(_withRole(SemanticsRole.navigation))
          .getSemanticsData()
          .role,
      SemanticsRole.navigation,
    );
    expect(
      tester
          .getSemantics(_withRole(SemanticsRole.main))
          .getSemanticsData()
          .role,
      SemanticsRole.main,
    );
    expect(
      tester
          .getSemantics(
            find.descendant(
              of: find.byType(DashboardScreen),
              matching: find.text('Dashboard'),
            ),
          )
          .getSemanticsData()
          .headingLevel,
      1,
    );
    expect(
      tester.getSemantics(
        find.bySemanticsLabel('Ledger Tester, tester@example.com'),
      ),
      isSemantics(isButton: true, hasTapAction: true),
    );
    final charts = find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.image == true,
    );
    expect(charts, findsWidgets);
    expect(
      tester.getSemantics(charts.first),
      isSemantics(isImage: true),
    );
    expect(
      tester.getSemantics(charts.first).label,
      startsWith('Income vs Expenses. Jun, Income ₴0.00'),
    );

    final dashboardAdd = find.ancestor(
      of: add,
      matching: find.byType(LedgerButton),
    );
    final addControl = find.descendant(
      of: dashboardAdd,
      matching: find.byType(TextButton),
    );
    final focusRing = tester.element(addControl).ledgerTheme.colors.focusRing;
    Color? focusedBorder() => tester
        .widget<TextButton>(addControl)
        .style!
        .side!
        .resolve({WidgetState.focused})
        ?.color;
    expect(focusedBorder(), isNot(focusRing));
    await _moveFocusTo(tester, dashboardAdd);
    expect(focusedBorder(), focusRing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(TransactionFormScreen), findsOneWidget);
    expect(
      tester.getSemantics(_withRole(SemanticsRole.form)),
      isSemantics(label: 'Add Transaction'),
    );

    final form = find.byType(TransactionFormScreen);
    final save = find.descendant(
      of: form,
      matching: find.widgetWithText(LedgerButton, 'Add Transaction'),
    );
    await _moveFocusTo(tester, save);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final amount = find.descendant(
      of: find.byType(LedgerAmountField),
      matching: find.byType(TextField),
    );
    final semantics = tester.getSemantics(amount);
    expect(
      semantics,
      isSemantics(label: 'Amount', isTextField: true, isRequired: true),
    );
    expect(
      semantics.getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    expect(semantics.getSemanticsData().hint, isNotEmpty);

    await _moveFocusTo(tester, amount);
    tester.testTextInput.enterText('12.50');
    await tester.pumpAndSettle();
    for (final (label, option) in [
      ('Category', 'Groceries'),
      ('Account', 'Savings'),
    ]) {
      final select = find.byWidgetPredicate(
        (widget) => widget is LedgerSelect<int> && widget.label == label,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(
          label: label,
          isButton: true,
          isRequired: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData()
            .hint,
        startsWith('Required field.'),
      );
      await _moveFocusTo(tester, select);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      final item = find.widgetWithText(LedgerMenuItem, option);
      expect(item, findsOneWidget);
      await _moveFocusTo(tester, item, key: LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(value: option),
      );
    }
    await _moveFocusTo(tester, save);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(form, findsNothing);
  } finally {
    handle.dispose();
  }
}

Finder _withRole(SemanticsRole role) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.role == role,
);

Future<void> _moveFocusTo(
  WidgetTester tester,
  Finder target, {
  LogicalKeyboardKey key = LogicalKeyboardKey.tab,
}) async {
  bool isFocused() {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context is! Element) return false;
    final targets = target.evaluate().toSet();
    if (targets.contains(context)) return true;
    var found = false;
    context.visitAncestorElements((element) {
      found = targets.contains(element);
      return !found;
    });
    return found;
  }

  for (var i = 0; i < 30 && !isFocused(); i++) {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }
  expect(
    isFocused(),
    isTrue,
    reason: 'Could not reach $target by pressing ${key.debugName}',
  );
}
