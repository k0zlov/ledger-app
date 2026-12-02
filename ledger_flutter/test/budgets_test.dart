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
import 'package:ledger/core/ui_kit/display/ledger_cards.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_actions.dart';
import 'package:ledger/features/budgets/data/budget_provider.dart';
import 'package:ledger/features/budgets/data/budget_repository_impl.dart';
import 'package:ledger/features/budgets/domain/budget_repository.dart';
import 'package:ledger/features/budgets/domain/budget_use_cases.dart';
import 'package:ledger/features/budgets/view/budget_form_cubit.dart';
import 'package:ledger/features/budgets/view/budgets_cubit.dart';
import 'package:ledger/features/budgets/view/budgets_screen.dart';
import 'package:ledger/features/categories/domain/get_categories_use_case.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'auth_fixture.dart';
import 'dashboard_fixture.dart';
import 'transactions_fixture.dart';

class _Repository extends Mock implements BudgetRepository {}

class _Endpoint extends Mock implements EndpointBudget {}

final _december = MonthPeriod(year: 2026, month: 12);
final _november = MonthPeriod(year: 2026, month: 11);
final UuidValue _owner = dashboardFixtureOwner;
final _date = DateTime.utc(2026, 12);

Category _category(
  int id,
  String name, {
  bool archived = false,
  CategoryType type = CategoryType.expense,
}) => Category(
  id: id,
  authUserId: _owner,
  name: name,
  icon: 'shopping_cart',
  color: '#4588EB',
  type: type,
  isArchived: archived,
  createdAt: _date,
  updatedAt: _date,
);

BudgetSummary _budget({bool archived = false}) => BudgetSummary(
  budget: Budget(
    id: 9,
    authUserId: _owner,
    categoryId: 1,
    amount: 10000,
    year: 2026,
    month: 12,
    createdAt: _date,
    updatedAt: _date,
  ),
  category: _category(1, 'Groceries', archived: archived),
  spent: 12500,
  remaining: -2500,
  usagePercentage: 125,
);

BudgetOverview _overview(
  MonthPeriod period, {
  bool populated = false,
  bool expenses = false,
}) => BudgetOverview(
  period: period,
  budgets: populated ? [_budget()] : [],
  totalBudget: populated ? 10000 : 0,
  totalSpent: populated ? 12500 : 0,
  remaining: populated ? -2500 : 0,
  usagePercentage: populated ? 125 : 0,
  totalExpenses: populated || expenses ? 17500 : 0,
  categoryBreakdown: [
    if (populated)
      CategoryBreakdown(
        category: _budget().category,
        amount: 12500,
        percentage: 71.4,
      ),
    if (populated || expenses)
      CategoryBreakdown(
        category: _category(2, 'Education'),
        amount: populated ? 5000 : 17500,
        percentage: populated ? 28.6 : 100,
      ),
  ],
);

BudgetsCubit _list(
  BudgetRepository repo, {
  FinancialDataInvalidationService? invalidation,
}) => BudgetsCubit(
  getOverview: GetBudgetOverviewUseCase(repo),
  delete: DeleteBudgetUseCase(repo),
  onMutation: () => invalidation?.notify(_owner),
  invalidations: invalidation?.changesFor(_owner),
  now: () => DateTime(2026, 12),
);

BudgetFormCubit _form(
  BudgetRepository repo,
  MockCategoryRepository categories, {
  int? id,
  void Function()? onMutation,
}) => BudgetFormCubit(
  period: _december,
  id: id,
  get: GetBudgetUseCase(repo),
  getOverview: GetBudgetOverviewUseCase(repo),
  getCategories: GetCategoriesUseCase(categories),
  create: CreateBudgetUseCase(repo),
  update: UpdateBudgetUseCase(repo),
  delete: DeleteBudgetUseCase(repo),
  onMutation: onMutation ?? () {},
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    registerFallbackValue(_december);
    registerFallbackValue(
      CreateBudgetRequest(categoryId: 2, amount: 100, year: 2026, month: 12),
    );
    registerFallbackValue(UpdateBudgetRequest(amount: 100));
  });

  test(
    'provider uses generated RPCs and maps duplicate, missing and delete results',
    () async {
      final client = MockLedgerClient();
      final endpoint = _Endpoint();
      final overview = _overview(_december);
      final summary = _budget();
      when(() => client.budget).thenReturn(endpoint);
      when(
        () => endpoint.getOverview(_december),
      ).thenAnswer((_) async => overview);
      when(() => endpoint.get(9)).thenAnswer((_) async => summary);
      when(() => endpoint.get(5)).thenThrow(
        BudgetException(reason: BudgetErrorReason.notFound, message: 'Missing'),
      );
      when(() => endpoint.create(any())).thenThrow(
        BudgetException(
          reason: BudgetErrorReason.duplicateBudget,
          message: 'Already budgeted',
          field: 'categoryId',
        ),
      );
      when(() => endpoint.delete(9)).thenAnswer((_) async {});
      final repo = BudgetRepositoryImpl(BudgetProvider(client));
      expect(
        (await GetBudgetOverviewUseCase(repo)(
          _december,
        )).getRight().toNullable(),
        same(overview),
      );
      expect(
        (await GetBudgetUseCase(repo)(9)).getRight().toNullable(),
        same(summary),
      );
      expect(
        (await repo.get(5)).getLeft().toNullable(),
        isA<NotFoundFailure>(),
      );
      final duplicate = await CreateBudgetUseCase(repo)(
        CreateBudgetRequest(categoryId: 2, amount: 100, year: 2026, month: 12),
      );
      expect(
        duplicate.getLeft().toNullable(),
        isA<ConflictFailure>().having((f) => f.field, 'field', 'categoryId'),
      );
      expect(
        (await DeleteBudgetUseCase(repo)(9)).getRight().toNullable(),
        unit,
      );
    },
  );

  test('initial month, stale results, refresh cache and retry', () async {
    final repo = _Repository();
    final old = Completer<Either<Failure, BudgetOverview>>();
    final pending = Completer<Either<Failure, BudgetOverview>>();
    final november = _overview(_november);
    when(
      () => repo.getOverview(
        any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 12)),
      ),
    ).thenAnswer((_) => old.future);
    when(
      () => repo.getOverview(
        any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 11)),
      ),
    ).thenAnswer((_) async => right(november));
    final cubit = _list(repo);
    addTearDown(cubit.close);
    expect(cubit.state.period.month, 12);
    final initializing = cubit.initialize();
    expect(cubit.state.loading, isTrue);
    await cubit.selectPeriod(_november);
    expect(cubit.state.overview, same(november));
    old.complete(right(_overview(_december, populated: true)));
    await initializing;
    expect(cubit.state.overview, same(november));

    when(
      () => repo.getOverview(
        any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 11)),
      ),
    ).thenAnswer((_) => pending.future);
    final refreshing = cubit.refresh();
    expect(cubit.state.refreshing, isTrue);
    expect(cubit.state.overview, same(november));
    pending.complete(left(transactionsTestFailure));
    await refreshing;
    expect(cubit.state.failure, transactionsTestFailure);
    expect(cubit.state.overview, same(november));

    when(
      () => repo.getOverview(
        any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 11)),
      ),
    ).thenAnswer((_) async => right(_overview(_december)));
    await cubit.retry();
    expect(cubit.state.failure, isA<ServerFailure>());
    expect(cubit.state.overview, same(november));
    when(
      () => repo.getOverview(
        any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 11)),
      ),
    ).thenAnswer((_) async => right(november));
    await cubit.retry();
    expect(cubit.state.failure, isNull);
  });

  test(
    'owner-scoped invalidation refreshes only when active, after confirmed deletion and before disposal',
    () async {
      final repo = _Repository();
      final invalidation = FinancialDataInvalidationService();
      addTearDown(invalidation.dispose);
      when(
        () => repo.getOverview(any()),
      ).thenAnswer((_) async => right(_overview(_december)));
      when(
        () => repo.delete(9),
      ).thenAnswer((_) async => left(transactionsTestFailure));
      final cubit = _list(repo, invalidation: invalidation);
      await cubit.initialize();
      cubit.setActive(false);
      invalidation
        ..notify(_owner)
        ..notify(_owner, references: true);
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.getOverview(any())).called(1);
      cubit.setActive(true);
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.getOverview(any())).called(1);
      invalidation.notify(
        UuidValue.fromString('5cc1d5b4-bd45-4831-8709-17600cdd2fe1'),
      );
      expect(await cubit.delete(9), transactionsTestFailure);
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => repo.getOverview(any()));
      when(() => repo.delete(9)).thenAnswer((_) async => right(unit));
      expect(await cubit.delete(9), isNull);
      await Future<void>.delayed(Duration.zero);
      verify(() => repo.getOverview(any())).called(1);
      await cubit.close();
      invalidation.notify(_owner);
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => repo.getOverview(any()));
    },
  );

  test(
    'creation refreshes eligible expenses by month, parses cents and preserves drafts on duplicate',
    () async {
      final repo = _Repository();
      final categories = MockCategoryRepository();
      const filter = (includeArchived: false, type: CategoryType.expense);
      when(() => categories.getAll(filter)).thenAnswer(
        (_) async => right([
          _category(1, 'Groceries'),
          _category(2, 'Education'),
          _category(3, 'Old', archived: true),
          _category(4, 'Salary', type: CategoryType.income),
        ]),
      );
      when(
        () => repo.getOverview(
          any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 12)),
        ),
      ).thenAnswer((_) async => right(_overview(_december, populated: true)));
      when(
        () => repo.getOverview(
          any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 11)),
        ),
      ).thenAnswer((_) async => right(_overview(_november)));
      when(() => repo.create(any())).thenAnswer(
        (_) async => left(
          const ConflictFailure(
            'Already budgeted',
            reason: 'budget.duplicateBudget',
            field: 'categoryId',
          ),
        ),
      );
      var mutations = 0;
      final form = _form(repo, categories, onMutation: () => mutations++);
      addTearDown(form.close);
      await form.initialize();
      expect(form.state.categories.map((category) => category.id), [2]);
      expect(
        await form.save(LedgerMoney.tryParse('1.005')),
        isFalse,
      );
      expect(form.state.amountError, isNotNull);
      expect(form.state.categoryError, isNotNull);
      form.selectCategory(1);
      expect(form.state.categoryId, isNull);
      await form.selectPeriod(_november);
      expect(form.state.categories.map((category) => category.id), [1, 2]);
      form.selectCategory(1);
      final amount = LedgerMoney.tryParse('10.01');
      expect(await form.save(amount), isFalse);
      expect(form.state.categoryId, 1);
      expect(form.state.categoryError, 'Already budgeted');
      expect(mutations, 0);
      when(() => repo.create(any())).thenAnswer((_) async => right(_budget()));
      expect(await form.save(amount), isTrue);
      final requests = verify(
        () => repo.create(captureAny()),
      ).captured.cast<CreateBudgetRequest>();
      expect(requests.map((r) => (r.categoryId, r.amount, r.year, r.month)), [
        (1, 1001, 2026, 11),
        (1, 1001, 2026, 11),
      ]);
      expect(mutations, 1);
    },
  );

  test(
    'editing reads the stored period and archived category and updates amount only',
    () async {
      final repo = _Repository();
      final categories = MockCategoryRepository();
      final archived = _budget(archived: true);
      when(() => repo.get(9)).thenAnswer((_) async => right(archived));
      when(
        () => repo.update(9, any()),
      ).thenAnswer((_) async => right(archived));
      when(() => repo.delete(9)).thenAnswer((_) async => right(unit));
      var mutations = 0;
      final form = _form(
        repo,
        categories,
        id: 9,
        onMutation: () => mutations++,
      );
      addTearDown(form.close);
      await form.initialize();
      await form.selectPeriod(_november);
      form.selectCategory(2);
      expect(form.state.original?.category.isArchived, isTrue);
      expect((form.state.period.month, form.state.categoryId), (12, 1));
      expect(await form.save(11001), isTrue);
      final request =
          verify(() => repo.update(9, captureAny())).captured.single
              as UpdateBudgetRequest;
      expect(request.amount, 11001);
      expect(await form.delete(), isTrue);
      expect(mutations, 2);
      verifyZeroInteractions(categories);
      verifyNever(() => repo.getOverview(any()));
    },
  );

  for (final (width, wide) in [
    (320.0, false),
    (390.0, false),
    (1024.0, true),
    (1440.0, true),
  ]) {
    testWidgets('budget overview renders real totals at width $width', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 1040);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repo = _Repository();
      when(
        () => repo.getOverview(any()),
      ).thenAnswer((_) async => right(_overview(_december, populated: true)));
      final cubit = _list(repo);
      addTearDown(cubit.close);
      await cubit.initialize();
      await _show(tester, cubit, wide: wide);
      expect(find.text('125% used'), findsOneWidget);
      expect(find.textContaining(r'-$25.00'), findsWidgets);
      expect(
        find.text('Spending by Category'),
        wide ? findsOneWidget : findsNothing,
      );
      expect(
        find.textContaining(r'$175.00 total'),
        wide ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'cancelled deletion preserves data and zero budget can coexist with expenses',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1440, 1040);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repo = _Repository();
      when(
        () => repo.getOverview(
          any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 12)),
        ),
      ).thenAnswer((_) async => right(_overview(_december, populated: true)));
      when(
        () => repo.getOverview(
          any(that: isA<MonthPeriod>().having((p) => p.month, 'month', 11)),
        ),
      ).thenAnswer((_) async => right(_overview(_november, expenses: true)));
      final cubit = _list(repo);
      addTearDown(cubit.close);
      await cubit.initialize();
      await _show(tester, cubit, wide: true);
      await tester.tap(find.byType(LedgerRecordMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Budget'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Budget?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => repo.delete(any()));
      expect(find.text('125% used'), findsOneWidget);

      await cubit.selectPeriod(_november);
      await tester.pumpAndSettle();
      expect(find.text('No budgets this month'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.textContaining(r'$175.00 total'), findsOneWidget);
      expect(find.text('125% used'), findsNothing);
      expect(find.textContaining('NaN'), findsNothing);
    },
  );

  test('budget status distinguishes on track, nearing, at limit and over', () {
    expect([0, 75, 90, 100, 125].map(ledgerBudgetStatus), [
      LedgerBudgetStatus.onTrack,
      LedgerBudgetStatus.onTrack,
      LedgerBudgetStatus.approachingLimit,
      LedgerBudgetStatus.atLimit,
      LedgerBudgetStatus.exceeded,
    ]);
  });
}

Future<void> _show(
  WidgetTester tester,
  BudgetsCubit cubit, {
  required bool wide,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: LedgerShellLayout(
          wide: wide,
          child: BlocProvider.value(
            value: cubit,
            child: BudgetsScreen(
              settings: authUser(_owner).settings.copyWith(currency: 'USD'),
              onCreate: (_) {},
              onEdit: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
