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
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/features/accounts/data/account_provider.dart';
import 'package:ledger/features/accounts/data/account_repository_impl.dart';
import 'package:ledger/features/accounts/domain/account_use_cases.dart';
import 'package:ledger/features/accounts/domain/get_accounts_use_case.dart';
import 'package:ledger/features/accounts/view/account_form_cubit.dart';
import 'package:ledger/features/accounts/view/account_form_screen.dart';
import 'package:ledger/features/accounts/view/accounts_cubit.dart';
import 'package:ledger/features/accounts/view/accounts_screen.dart';
import 'package:ledger/features/categories/data/category_provider.dart';
import 'package:ledger/features/categories/data/category_repository_impl.dart';
import 'package:ledger/features/categories/domain/category_use_cases.dart';
import 'package:ledger/features/categories/domain/get_categories_use_case.dart';
import 'package:ledger/features/categories/view/categories_cubit.dart';
import 'package:ledger/features/categories/view/category_form_cubit.dart';
import 'package:ledger/features/categories/view/category_form_screen.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger/features/transactions/view/transactions_cubit.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'dashboard_fixture.dart';
import 'transactions_fixture.dart';

class _AccountEndpoint extends Mock implements EndpointAccount {}

class _CategoryEndpoint extends Mock implements EndpointCategory {}

final Account _account = transactionRows.first.account;
final _accountSummary = AccountSummary(account: _account, balance: 33300);
final Category _category = transactionRows.first.category!;

AccountFormCubit _accountForm(
  MockAccountRepository repo,
  void Function() changed, {
  int? id,
}) => AccountFormCubit(
  id: id,
  get: GetAccountUseCase(repo),
  create: CreateAccountUseCase(repo),
  update: UpdateAccountUseCase(repo),
  onMutation: changed,
);

CategoryFormCubit _categoryForm(
  MockCategoryRepository repo,
  void Function() changed, {
  int? id,
}) => CategoryFormCubit(
  id: id,
  get: GetCategoryUseCase(repo),
  create: CreateCategoryUseCase(repo),
  update: UpdateCategoryUseCase(repo),
  onMutation: changed,
);

AccountsCubit _accounts(
  MockAccountRepository repo,
  MockTransactionRepository transactions,
  void Function() changed,
) => AccountsCubit(
  getAccounts: GetAccountsUseCase(repo),
  getTransactions: GetTransactionsUseCase(transactions),
  archive: ArchiveAccountUseCase(repo),
  restore: RestoreAccountUseCase(repo),
  onMutation: changed,
);

void _noop() {}
void _ignoreId(int? _) {}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    registerFallbackValue(TransactionFilter());
    registerFallbackValue((includeArchived: true, type: null as CategoryType?));
    registerFallbackValue(
      CreateAccountRequest(
        name: 'Wallet',
        type: AccountType.cash,
        icon: 'wallet',
        color: '#123456',
      ),
    );
    registerFallbackValue(
      CreateCategoryRequest(
        name: 'Food',
        type: CategoryType.expense,
        icon: 'category',
        color: '#123456',
      ),
    );
    registerFallbackValue(UpdateAccountRequest());
    registerFallbackValue(UpdateCategoryRequest());
  });

  test(
    'providers and repositories delegate management RPCs and preserve typed failures',
    () async {
      final client = MockLedgerClient();
      final accounts = _AccountEndpoint();
      final categories = _CategoryEndpoint();
      when(() => client.account).thenReturn(accounts);
      when(() => client.category).thenReturn(categories);
      when(() => accounts.get(1)).thenAnswer((_) async => _accountSummary);
      when(
        () => accounts.create(any()),
      ).thenAnswer((_) async => _accountSummary);
      when(
        () => accounts.update(1, any()),
      ).thenAnswer((_) async => _accountSummary);
      when(() => accounts.restore(1)).thenAnswer((_) async => _accountSummary);
      when(() => accounts.archive(1)).thenThrow(
        AccountException(
          reason: AccountErrorReason.nonZeroBalance,
          message: 'Only accounts with a zero balance can be archived.',
        ),
      );
      when(() => categories.get(1)).thenAnswer((_) async => _category);
      when(() => categories.create(any())).thenAnswer((_) async => _category);
      when(
        () => categories.update(1, any()),
      ).thenAnswer((_) async => _category);
      when(
        () => categories.archive(1),
      ).thenAnswer((_) async => _category.copyWith(isArchived: true));
      when(() => categories.restore(1)).thenThrow(
        CategoryException(
          reason: CategoryErrorReason.duplicateName,
          message: 'Duplicate name',
          field: 'name',
        ),
      );
      final ar = AccountRepositoryImpl(AccountProvider(client));
      final cr = CategoryRepositoryImpl(CategoryProvider(client));
      expect((await ar.get(1)).getRight().toNullable(), _accountSummary);
      expect(
        (await ar.create(
          CreateAccountRequest(
            name: 'Wallet',
            type: AccountType.cash,
            icon: 'wallet',
            color: '#123456',
          ),
        )).isRight(),
        isTrue,
      );
      expect(
        (await ar.update(1, UpdateAccountRequest(name: 'Renamed'))).isRight(),
        isTrue,
      );
      expect(
        (await ar.archive(1)).getLeft().toNullable()?.reason,
        'account.nonZeroBalance',
      );
      expect((await ar.restore(1)).isRight(), isTrue);
      expect((await cr.get(1)).getRight().toNullable(), _category);
      expect(
        (await cr.create(
          CreateCategoryRequest(
            name: 'Food',
            type: CategoryType.expense,
            icon: 'category',
            color: '#123456',
          ),
        )).isRight(),
        isTrue,
      );
      expect(
        (await cr.update(1, UpdateCategoryRequest(name: 'Renamed'))).isRight(),
        isTrue,
      );
      expect((await cr.archive(1)).getRight().toNullable()!.isArchived, isTrue);
      final failure = (await cr.restore(1)).getLeft().toNullable();
      expect(
        (failure?.reason, failure?.field),
        ('category.duplicateName', 'name'),
      );
    },
  );

  test(
    'account form validates names, accepts exact negatives, and patches only changed fields',
    () async {
      final repo = MockAccountRepository();
      final existing = _accountSummary.copyWith(
        account: _account.copyWith(initialBalance: -1234),
      );
      when(() => repo.get(1)).thenAnswer((_) async => right(existing));
      final creates = <CreateAccountRequest>[];
      when(() => repo.create(any())).thenAnswer((call) async {
        creates.add(call.positionalArguments.single as CreateAccountRequest);
        return right(existing);
      });
      final updates = <UpdateAccountRequest>[];
      when(() => repo.update(1, any())).thenAnswer((call) async {
        updates.add(call.positionalArguments.last as UpdateAccountRequest);
        return right(existing);
      });
      var changes = 0;
      final create = _accountForm(repo, () => changes++);
      final edit = _accountForm(repo, () => changes++, id: 1);
      addTearDown(create.close);
      addTearDown(edit.close);
      final amount = LedgerMoney.tryParse('-12,34', locale: 'uk');
      expect(amount, -1234);
      final draft = (
        name: '  ',
        type: _account.type,
        openingBalance: amount,
        icon: _account.icon,
        color: _account.color,
      );
      expect(await create.save(draft), isFalse);
      expect(create.state.errors.keys, contains('name'));
      expect(
        await create.save((
          name: ' Savings ',
          type: AccountType.savings,
          openingBalance: amount,
          icon: 'savings',
          color: '#123abc',
        )),
        isTrue,
      );
      expect(
        (
          creates.single.name,
          creates.single.initialBalance,
          creates.single.color,
        ),
        ('Savings', -1234, '#123ABC'),
      );

      await edit.initialize();
      expect(
        (edit.state.record!.account.initialBalance, edit.state.record!.balance),
        (-1234, 33300),
      );
      expect(
        await edit.save((
          name: ' Renamed ',
          type: _account.type,
          openingBalance: amount,
          icon: _account.icon,
          color: _account.color,
        )),
        isTrue,
      );
      final update = updates.single;
      expect(
        (
          update.name,
          update.initialBalance,
          update.type,
          update.icon,
          update.color,
        ),
        ('Renamed', null, null, null, null),
      );
      expect(changes, 2);
    },
  );

  test(
    'category creation surfaces duplicate errors and editing preserves the original type',
    () async {
      final repo = MockCategoryRepository();
      when(() => repo.get(1)).thenAnswer((_) async => right(_category));
      when(() => repo.create(any())).thenAnswer(
        (_) async => left(
          const ConflictFailure(
            'An active category of this type already uses that name.',
            reason: 'category.duplicateName',
            field: 'name',
          ),
        ),
      );
      final updates = <UpdateCategoryRequest>[];
      when(() => repo.update(1, any())).thenAnswer((call) async {
        updates.add(call.positionalArguments.last as UpdateCategoryRequest);
        return right(_category);
      });
      var changes = 0;
      final create = _categoryForm(repo, () => changes++);
      final edit = _categoryForm(repo, () => changes++, id: 1);
      addTearDown(create.close);
      addTearDown(edit.close);
      final draft = (
        name: _category.name,
        type: CategoryType.income,
        icon: _category.icon,
        color: _category.color,
      );
      expect(
        await create.save((
          name: ' ',
          type: draft.type,
          icon: draft.icon,
          color: draft.color,
        )),
        isFalse,
      );
      expect(await create.save(draft), isFalse);
      expect(create.state.errors['name'], contains('already uses'));
      expect(changes, 0);
      await edit.initialize();
      expect(
        await edit.save((
          name: 'Renamed',
          type: draft.type,
          icon: draft.icon,
          color: draft.color,
        )),
        isTrue,
      );
      expect(updates.single.toJson().keys, isNot(contains('type')));
      expect(changes, 1);
    },
  );

  test(
    'accounts retain balances when activity fails and use a bounded recent query',
    () async {
      final repo = MockAccountRepository();
      final transactions = MockTransactionRepository();
      final pending = Completer<Either<Failure, TransactionPage>>();
      when(() => repo.getAll(true)).thenAnswer(
        (_) async => right([
          _accountSummary,
          _accountSummary.copyWith(
            account: _account.copyWith(id: 2, name: 'Second'),
            balance: -5500,
          ),
        ]),
      );
      when(() => transactions.getAll(any())).thenAnswer((_) => pending.future);
      final cubit = _accounts(repo, transactions, _noop);
      addTearDown(cubit.close);
      final initialization = cubit.initialize();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.totalBalance, BigInt.from(27800));
      expect(cubit.state.loadingActivity, isTrue);
      pending.complete(left(transactionsTestFailure));
      await initialization;
      final query =
          verify(() => transactions.getAll(captureAny())).captured.single
              as TransactionFilter;
      expect((query.limit, query.sort), (3, TransactionSort.dateDescending));
      expect(cubit.state.activityFailure, transactionsTestFailure);
      expect(cubit.state.accounts, hasLength(2));
    },
  );

  test(
    'category archive and restore refresh the selected type and keep conflicts visible',
    () async {
      final repo = MockCategoryRepository();
      final changes = FinancialDataInvalidationService();
      var category = _category;
      when(() => repo.getAll(any())).thenAnswer((_) async => right([category]));
      when(() => repo.archive(1)).thenAnswer(
        (_) async => right(category = category.copyWith(isArchived: true)),
      );
      when(() => repo.restore(1)).thenAnswer(
        (_) async => left(
          const ConflictFailure(
            'Choose another name for the active category.',
            reason: 'category.duplicateName',
          ),
        ),
      );
      final cubit = CategoriesCubit(
        getCategories: GetCategoriesUseCase(repo),
        archive: ArchiveCategoryUseCase(repo),
        restore: RestoreCategoryUseCase(repo),
        onMutation: () =>
            changes.notify(dashboardFixtureOwner, references: true),
        invalidations: changes.referenceChangesFor(dashboardFixtureOwner),
      );
      addTearDown(changes.dispose);
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(cubit.state.active.single.name, category.name);
      expect(await cubit.setArchived(1, archived: true), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.active, isEmpty);
      expect(cubit.state.archived.single.name, category.name);
      cubit.selectType(CategoryType.income);
      final failure = await cubit.setArchived(1, archived: false);
      expect(failure?.reason, 'category.duplicateName');
      await cubit.refresh();
      expect(cubit.state.type, CategoryType.income);
    },
  );

  test(
    'account-specific history replaces the previous filters and refreshes reference names',
    () async {
      final refs = TransactionFixtureReferences();
      final transactions = MockTransactionRepository();
      final changes = FinancialDataInvalidationService();
      when(
        () => transactions.getAll(any()),
      ).thenAnswer((_) async => right(transactionPage([])));
      final cubit = TransactionsCubit(
        GetTransactionsUseCase(transactions),
        refs.useCase,
        invalidations: changes.changesFor(dashboardFixtureOwner),
        referenceInvalidations: changes.referenceChangesFor(
          dashboardFixtureOwner,
        ),
      );
      addTearDown(changes.dispose);
      addTearDown(cubit.close);
      await cubit.initialize(period: MonthPeriod(year: 2026, month: 12));
      await cubit.setAccountScope(2);
      expect(
        (cubit.state.filter.accountId, cubit.state.filter.startDate),
        (2, null),
      );
      cubit.setActive(false);
      when(() => refs.accounts.getAll(true)).thenAnswer(
        (_) async => right([
          _accountSummary.copyWith(
            account: _account.copyWith(name: 'New name', isArchived: true),
          ),
        ]),
      );
      changes.notify(dashboardFixtureOwner, references: true);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.references!.accounts.first.name, _account.name);
      cubit.setActive(true);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.references!.accounts.single.name, 'New name');
      expect(cubit.state.references!.accounts.single.isArchived, isTrue);
      expect(cubit.state.filter.accountId, 2);
    },
  );

  test(
    'an open transaction draft keeps edits while new references arrive',
    () async {
      final refs = TransactionFixtureReferences();
      final changes = FinancialDataInvalidationService();
      final cubit = transactionForm(
        MockTransactionRepository(),
        references: refs,
        referenceInvalidations: changes.referenceChangesFor(
          dashboardFixtureOwner,
        ),
      );
      addTearDown(changes.dispose);
      addTearDown(cubit.close);
      await cubit.initialize();
      cubit
        ..setAmount(175)
        ..setDescription('Unsaved note');
      when(
        () => refs.categories.getAll((includeArchived: false, type: null)),
      ).thenAnswer(
        (_) async => right([_category.copyWith(id: 8, name: 'New category')]),
      );
      changes.notify(dashboardFixtureOwner, references: true);
      await Future<void>.delayed(Duration.zero);
      expect(
        (cubit.state.amount, cubit.state.description),
        (175, 'Unsaved note'),
      );
      expect(cubit.state.references!.categories.single.name, 'New category');
    },
  );

  for (final width in [320.0, 390.0, 1024.0, 1440.0]) {
    testWidgets(
      'Accounts fits ${width.toInt()} px and confirms or cancels archive',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 850);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final repo = MockAccountRepository();
        final transactions = MockTransactionRepository();
        when(
          () => repo.getAll(true),
        ).thenAnswer((_) async => right([_accountSummary]));
        when(() => transactions.getAll(any())).thenAnswer(
          (_) async => right(transactionPage([transactionRows.first])),
        );
        when(() => repo.archive(1)).thenAnswer(
          (_) async => left(
            const ConflictFailure(
              'Only accounts with a zero balance can be archived.',
              reason: 'account.nonZeroBalance',
            ),
          ),
        );
        final cubit = _accounts(repo, transactions, _noop);
        addTearDown(cubit.close);
        await cubit.initialize();
        await tester.pumpWidget(
          MaterialApp(
            theme: width == 390 ? AppTheme.light : AppTheme.dark,
            home: Scaffold(
              body: LedgerShellLayout(
                wide: width >= 840,
                child: BlocProvider.value(
                  value: cubit,
                  child: AccountsScreen(
                    settings: transactionSettings.copyWith(
                      currency: width == 390 ? 'EUR' : 'USD',
                    ),
                    onCategories: _noop,
                    onAdd: _noop,
                    onEdit: _ignoreId,
                    onViewTransactions: _ignoreId,
                    onEditTransaction: _ignoreId,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Total Balance'), findsOneWidget);
        expect(find.textContaining(width == 390 ? '€' : r'$'), findsWidgets);
        expect(tester.takeException(), isNull);
        final menu = find.byWidgetPredicate(
          (w) => w is Tooltip && w.message == 'Actions for ${_account.name}',
        );
        await tester.tap(menu);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive Account'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        verifyNever(() => repo.archive(1));
        await tester.tap(menu);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive Account'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Archive'));
        await tester.pumpAndSettle();
        expect(
          find.text('Only accounts with a zero balance can be archived.'),
          findsOneWidget,
        );
        verify(() => repo.archive(1)).called(1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'account edit renders the opening balance and category edit locks the type',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final accountRepo = MockAccountRepository();
      when(() => accountRepo.get(1)).thenAnswer(
        (_) async => right(
          _accountSummary.copyWith(
            account: _account.copyWith(initialBalance: -1234),
          ),
        ),
      );
      final account = _accountForm(accountRepo, _noop, id: 1);
      addTearDown(account.close);
      await account.initialize();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: BlocProvider.value(
            value: account,
            child: AccountFormScreen(
              settings: transactionSettings,
              onClose: _noop,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('-12.34'), findsOneWidget);
      expect(find.text(r'Current balance: $333.00'), findsOneWidget);
      final categoryRepo = MockCategoryRepository();
      when(() => categoryRepo.get(1)).thenAnswer((_) async => right(_category));
      final category = _categoryForm(categoryRepo, _noop, id: 1);
      addTearDown(category.close);
      await category.initialize();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: BlocProvider.value(
            value: category,
            child: const CategoryFormScreen(onClose: _noop),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<LedgerSelect<CategoryType>>(
              find.byType(LedgerSelect<CategoryType>),
            )
            .onChanged,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
