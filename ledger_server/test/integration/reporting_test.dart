import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

TypeMatcher<ReportingException> _error(ReportingErrorReason reason) =>
    isA<ReportingException>().having((error) => error.reason, 'reason', reason);

void _expectSummary(
  FinancialSummary summary, {
  required int income,
  required int expenses,
  required double savingsRate,
}) {
  expect(summary.income, income);
  expect(summary.expenses, expenses);
  expect(summary.netCashFlow, income - expenses);
  expect(summary.savingsRate, closeTo(savingsRate, 1e-10));
}

void main() {
  withServerpod('Ledger financial reporting', (sessionBuilder, endpoints) {
    final dashboard = endpoints.dashboard;
    final analytics = endpoints.analytics;
    final accounts = endpoints.account;
    final categories = endpoints.category;
    final transactions = endpoints.transaction;
    final budgets = endpoints.budget;
    final period = MonthPeriod(month: 1, year: 2027);
    final day = DateTime.utc(2027, 1, 12);
    late Session session;
    late UuidValue owner;
    late TestSessionBuilder user;
    late int cash;
    late int reserve;
    late int groceries;
    late int dining;
    late int housing;
    late int salary;

    Future<UuidValue> createUser() async =>
        (await AuthUser.db.insertRow(session, AuthUser(scopeNames: {}))).id!;

    TestSessionBuilder signedInAs(UuidValue id) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        id.toString(),
        {},
      ),
    );

    Future<int> addAccount(TestSessionBuilder builder, String name) async =>
        (await accounts.create(
          builder,
          CreateAccountRequest(
            name: name,
            type: AccountType.cash,
            icon: 'wallet',
            color: '#0F766E',
          ),
        )).account.id!;

    Future<int> addCategory(
      TestSessionBuilder builder,
      String name, {
      CategoryType type = CategoryType.expense,
    }) async => (await categories.create(
      builder,
      CreateCategoryRequest(
        name: name,
        type: type,
        icon: 'shopping_cart',
        color: '#15803D',
      ),
    )).id!;

    Future<TransactionDetails> movement(
      TransactionType type,
      int amount, {
      int? accountId,
      int? destinationId,
      int? categoryId,
      DateTime? date,
    }) => transactions.create(
      user,
      CreateTransactionRequest(
        type: type,
        accountId: accountId ?? cash,
        destinationAccountId: destinationId,
        categoryId:
            categoryId ??
            switch (type) {
              TransactionType.income => salary,
              TransactionType.expense => groceries,
              TransactionType.transfer => null,
            },
        amount: amount,
        date: date ?? day,
      ),
    );

    Future<BudgetSummary> addBudget(
      int categoryId,
      int amount, {
      int month = 1,
    }) => budgets.create(
      user,
      CreateBudgetRequest(
        categoryId: categoryId,
        amount: amount,
        month: month,
        year: 2027,
      ),
    );

    Future<AnalyticsSummary> analyze({int? accountId, MonthPeriod? selected}) =>
        analytics.getOverview(
          user,
          AnalyticsFilter(period: selected ?? period, accountId: accountId),
        );

    setUp(() async {
      session = sessionBuilder.build();
      addTearDown(session.close);
      owner = await createUser();
      user = signedInAs(owner);
      cash = await addAccount(user, 'Daily Wallet');
      reserve = await addAccount(user, 'Reserve');
      groceries = await addCategory(user, 'Groceries');
      dining = await addCategory(user, 'Dining');
      housing = await addCategory(user, 'Housing');
      salary = await addCategory(user, 'Salary', type: CategoryType.income);
    });

    test('rejects unauthenticated Dashboard and Analytics access', () async {
      await expectLater(
        dashboard.getOverview(sessionBuilder, period),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        analytics.getOverview(sessionBuilder, AnalyticsFilter(period: period)),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'returns six zero-filled months and empty previews for a newly initialized user',
      () async {
        final newUser = signedInAs(await createUser());
        await endpoints.userInitialization.ensureInitialized(newUser);
        final overview = await dashboard.getOverview(newUser, period);
        final report = await analytics.getOverview(
          newUser,
          AnalyticsFilter(period: period),
        );

        expect(overview.period.toJson(), period.toJson());
        expect(overview.totalBalance, 0);
        _expectSummary(
          overview.financialSummary,
          income: 0,
          expenses: 0,
          savingsRate: 0,
        );
        expect(
          overview.cashFlowHistory.map(
            (point) => (point.period.year, point.period.month),
          ),
          [
            (2026, 8),
            (2026, 9),
            (2026, 10),
            (2026, 11),
            (2026, 12),
            (2027, 1),
          ],
        );
        expect(
          overview.cashFlowHistory.map(
            (point) => (point.income, point.expenses, point.netCashFlow),
          ),
          everyElement((0, 0, 0)),
        );
        expect(overview.categoryBreakdown, isEmpty);
        expect(overview.recentTransactions, isEmpty);
        expect(overview.budgetPreviews, isEmpty);
        expect(
          report.financialSummary.toJson(),
          overview.financialSummary.toJson(),
        );
        expect(
          report.cashFlowHistory.map((point) => point.toJson()),
          overview.cashFlowHistory.map((point) => point.toJson()),
        );
        expect(report.categoryBreakdown, isEmpty);
      },
    );

    test(
      'calculates monthly cash flow and savings separately from current total balances',
      () async {
        await accounts.update(
          user,
          cash,
          UpdateAccountRequest(initialBalance: 1000),
        );
        await accounts.update(
          user,
          reserve,
          UpdateAccountRequest(initialBalance: -200),
        );
        await movement(
          TransactionType.income,
          300,
          date: DateTime.utc(2026, 12, 2),
        );
        await movement(
          TransactionType.expense,
          100,
          date: DateTime.utc(2026, 12, 3),
        );
        await movement(TransactionType.income, 600);
        await movement(TransactionType.expense, 275);
        await movement(TransactionType.transfer, 500, destinationId: reserve);
        await movement(
          TransactionType.transfer,
          35,
          accountId: reserve,
          destinationId: cash,
        );

        final overview = await dashboard.getOverview(user, period);
        _expectSummary(
          overview.financialSummary,
          income: 600,
          expenses: 275,
          savingsRate: 325 / 600 * 100,
        );
        expect(overview.totalBalance, 1325);
        expect((await accounts.get(user, cash)).balance, 1060);
        expect((await accounts.get(user, reserve)).balance, 265);
        final december = await dashboard.getOverview(
          user,
          MonthPeriod(month: 12, year: 2026),
        );
        expect(december.totalBalance, overview.totalBalance);
        _expectSummary(
          december.financialSummary,
          income: 300,
          expenses: 100,
          savingsRate: 200 / 300 * 100,
        );
      },
    );

    test(
      'returns negative savings on a deficit and zero savings when income is zero',
      () async {
        await movement(TransactionType.income, 200);
        await movement(TransactionType.expense, 500);
        await movement(
          TransactionType.expense,
          100,
          date: DateTime.utc(2026, 12),
        );

        _expectSummary(
          (await analyze()).financialSummary,
          income: 200,
          expenses: 500,
          savingsRate: -150,
        );
        final december = await analyze(
          selected: MonthPeriod(month: 12, year: 2026),
        );
        _expectSummary(
          december.financialSummary,
          income: 0,
          expenses: 100,
          savingsRate: 0,
        );
      },
    );

    test(
      'groups six months across a year boundary with half-open UTC reporting ranges',
      () async {
        await movement(
          TransactionType.income,
          900,
          date: DateTime.utc(2026, 7, 31),
        );
        await movement(TransactionType.income, 20, date: DateTime.utc(2026, 8));
        await movement(
          TransactionType.expense,
          30,
          date: DateTime.utc(2026, 10, 5),
        );
        await movement(
          TransactionType.income,
          40,
          date: DateTime.utc(2026, 12, 31),
        );
        await movement(
          TransactionType.transfer,
          600,
          destinationId: reserve,
          date: DateTime.utc(2026, 9),
        );
        await movement(TransactionType.income, 80, date: DateTime.utc(2027));
        final lastInstant = DateTime.utc(2027, 1, 31, 23, 59, 59, 999, 999);
        await LedgerTransaction.db.insertRow(
          session,
          LedgerTransaction(
            authUserId: owner,
            accountId: cash,
            categoryId: groceries,
            type: TransactionType.expense,
            amount: 60,
            date: lastInstant,
            createdAt: day,
            updatedAt: day,
          ),
        );
        await movement(
          TransactionType.expense,
          77,
          date: DateTime.utc(2027, 2),
        );

        final overview = await analyze();

        expect(
          overview.cashFlowHistory.map(
            (p) => (
              p.period.year,
              p.period.month,
              p.income,
              p.expenses,
              p.netCashFlow,
            ),
          ),
          [
            (2026, 8, 20, 0, 20),
            (2026, 9, 0, 0, 0),
            (2026, 10, 0, 30, -30),
            (2026, 11, 0, 0, 0),
            (2026, 12, 40, 0, 40),
            (2027, 1, 80, 60, 20),
          ],
        );
        _expectSummary(
          overview.financialSummary,
          income: 80,
          expenses: 60,
          savingsRate: 25,
        );
        expect(overview.categoryBreakdown.single.amount, 60);
        expect(overview.categoryBreakdown.single.percentage, 100);
      },
    );

    test(
      'validates the reporting period and the full six-month window',
      () async {
        for (final invalid in [
          MonthPeriod(month: 0, year: 2027),
          MonthPeriod(month: 13, year: 2027),
          MonthPeriod(month: 12, year: 0),
          MonthPeriod(month: 1, year: 10000),
          MonthPeriod(month: 5, year: 1),
        ]) {
          await expectLater(
            dashboard.getOverview(user, invalid),
            throwsA(_error(ReportingErrorReason.invalidPeriod)),
          );
          await expectLater(
            analyze(selected: invalid),
            throwsA(_error(ReportingErrorReason.invalidPeriod)),
          );
        }

        final earliest = await analyze(
          selected: MonthPeriod(month: 6, year: 1),
        );
        expect(
          earliest.cashFlowHistory.map((point) => point.period.year),
          everyElement(1),
        );
        expect(earliest.cashFlowHistory.map((point) => point.period.month), [
          1,
          2,
          3,
          4,
          5,
          6,
        ]);
      },
    );

    test(
      'applies an owned account filter consistently and excludes both transfer directions',
      () async {
        await movement(TransactionType.income, 500);
        await movement(TransactionType.expense, 250);
        await movement(TransactionType.income, 1000, accountId: reserve);
        await movement(
          TransactionType.expense,
          150,
          accountId: reserve,
          categoryId: dining,
        );
        await movement(TransactionType.expense, 50, accountId: reserve);
        await movement(TransactionType.transfer, 80, destinationId: reserve);
        await movement(
          TransactionType.transfer,
          100,
          accountId: reserve,
          destinationId: cash,
        );
        await movement(
          TransactionType.expense,
          50,
          date: DateTime.utc(2026, 12, 3),
        );
        await movement(
          TransactionType.income,
          200,
          accountId: reserve,
          date: DateTime.utc(2026, 12, 3),
        );

        final filtered = await analyze(accountId: reserve);
        _expectSummary(
          filtered.financialSummary,
          income: 1000,
          expenses: 200,
          savingsRate: 80,
        );
        expect(filtered.cashFlowHistory[4].income, 200);
        expect(filtered.cashFlowHistory[4].expenses, 0);
        expect(filtered.cashFlowHistory.last.expenses, 200);
        expect(filtered.categoryBreakdown.map((c) => c.category.id), [
          dining,
          groceries,
        ]);
        expect(filtered.categoryBreakdown.map((c) => c.amount), [150, 50]);
        expect(filtered.categoryBreakdown.map((c) => c.percentage), [
          75.0,
          25.0,
        ]);

        final all = await analyze();
        _expectSummary(
          all.financialSummary,
          income: 1500,
          expenses: 450,
          savingsRate: 70,
        );
        expect(all.cashFlowHistory[4].expenses, 50);
        expect(all.categoryBreakdown.map((c) => c.amount), [300, 150]);
      },
    );

    test(
      'includes archived account and category data in historical reports',
      () async {
        await accounts.update(
          user,
          cash,
          UpdateAccountRequest(initialBalance: 200),
        );
        final original = await movement(TransactionType.expense, 200);
        await addBudget(groceries, 100);
        await accounts.archive(user, cash);
        await categories.archive(user, groceries);

        final filtered = await analyze(accountId: cash);
        _expectSummary(
          filtered.financialSummary,
          income: 0,
          expenses: 200,
          savingsRate: 0,
        );
        expect(filtered.categoryBreakdown.single.category.isArchived, isTrue);
        final overview = await dashboard.getOverview(user, period);
        expect(overview.totalBalance, 0);
        expect(overview.budgetPreviews.single.category.isArchived, isTrue);
        expect(overview.budgetPreviews.single.spent, 200);
        expect(
          overview.recentTransactions.single.transaction.id,
          original.transaction.id,
        );
        expect(overview.recentTransactions.single.category?.isArchived, isTrue);
        expect(overview.recentTransactions.single.account.isArchived, isTrue);
      },
    );

    test(
      'isolates financial data and returns identical errors for foreign and missing accounts',
      () async {
        final other = signedInAs(await createUser());
        final foreignAccount = await addAccount(other, 'Foreign Wallet');
        final foreignCategory = await addCategory(other, 'Foreign Spending');
        await budgets.create(
          other,
          CreateBudgetRequest(
            categoryId: foreignCategory,
            amount: 10,
            month: 1,
            year: 2027,
          ),
        );
        await transactions.create(
          other,
          CreateTransactionRequest(
            type: TransactionType.expense,
            accountId: foreignAccount,
            categoryId: foreignCategory,
            amount: 750,
            date: day,
          ),
        );
        final owned = await movement(TransactionType.expense, 200);

        final overview = await dashboard.getOverview(user, period);
        expect(overview.totalBalance, -200);
        expect(
          overview.recentTransactions.single.transaction.id,
          owned.transaction.id,
        );
        expect(overview.budgetPreviews, isEmpty);
        expect(overview.financialSummary.expenses, 200);
        expect(overview.categoryBreakdown.single.category.id, groceries);
        for (final id in [foreignAccount, -1]) {
          await expectLater(
            analyze(accountId: id),
            throwsA(
              _error(
                ReportingErrorReason.accountNotFound,
              ).having((e) => e.message, 'message', 'Account not found.'),
            ),
          );
        }
      },
    );

    test(
      'orders category shares by spending and category ID, omitting zero spending',
      () async {
        await movement(TransactionType.expense, 400, categoryId: housing);
        await movement(TransactionType.expense, 200, categoryId: groceries);
        await movement(TransactionType.expense, 200, categoryId: dining);
        final unused = await addCategory(user, 'Unused');
        await addBudget(unused, 150);

        final overview = await dashboard.getOverview(user, period);

        expect(overview.categoryBreakdown.map((c) => c.category.id), [
          housing,
          groceries,
          dining,
        ]);
        expect(overview.categoryBreakdown.map((c) => c.amount), [
          400,
          200,
          200,
        ]);
        expect(overview.categoryBreakdown.map((c) => c.percentage), [
          50.0,
          25.0,
          25.0,
        ]);
        expect(overview.budgetPreviews.single.usagePercentage, 0);
      },
    );

    test(
      'returns only the latest five transactions from the selected month',
      () async {
        final latest = await movement(
          TransactionType.expense,
          100,
          date: DateTime.utc(2027, 1, 31),
        );
        await movement(
          TransactionType.expense,
          100,
          date: DateTime.utc(2027),
        );
        final income = await movement(
          TransactionType.income,
          100,
          date: DateTime.utc(2027, 1, 30),
        );
        final transfer = await movement(
          TransactionType.transfer,
          100,
          destinationId: reserve,
          date: DateTime.utc(2027, 1, 30),
        );
        final earlier = await movement(
          TransactionType.expense,
          100,
          date: DateTime.utc(2027, 1, 29),
        );
        final latestTie = await movement(
          TransactionType.expense,
          100,
          date: DateTime.utc(2027, 1, 31),
        );
        await movement(
          TransactionType.income,
          100,
          date: DateTime.utc(2027, 2),
        );
        await movement(
          TransactionType.income,
          100,
          date: DateTime.utc(2026, 12, 31),
        );

        final overview = await dashboard.getOverview(user, period);

        expect(overview.recentTransactions.map((row) => row.transaction.id), [
          latestTie.transaction.id,
          latest.transaction.id,
          transfer.transaction.id,
          income.transaction.id,
          earlier.transaction.id,
        ]);
        expect(overview.recentTransactions[2].destinationAccount?.id, reserve);
        expect(overview.recentTransactions[3].category?.id, salary);
      },
    );

    test(
      'ranks at most two budget previews by usage, including overspent budgets',
      () async {
        final winningTie = await addBudget(housing, 400);
        await addBudget(dining, 200);
        final overspent = await addBudget(groceries, 200);
        await addBudget(groceries, 1, month: 2);
        await movement(TransactionType.expense, 300, categoryId: groceries);
        await movement(TransactionType.expense, 100, categoryId: dining);
        await movement(TransactionType.expense, 200, categoryId: housing);
        await movement(
          TransactionType.expense,
          100,
          categoryId: groceries,
          date: DateTime.utc(2027, 2),
        );

        final overview = await dashboard.getOverview(user, period);

        expect(overview.budgetPreviews.map((b) => b.budget.id), [
          overspent.budget.id,
          winningTie.budget.id,
        ]);
        expect(overview.budgetPreviews.map((b) => b.usagePercentage), [
          150.0,
          50.0,
        ]);
        expect(overview.budgetPreviews.first.remaining, -100);
      },
    );

    test(
      'updates reports after transaction creation, replacement and deletion',
      () async {
        await addBudget(groceries, 200);
        final created = await movement(TransactionType.expense, 100);
        final id = created.transaction.id!;
        final afterCreate = await dashboard.getOverview(user, period);
        expect(afterCreate.totalBalance, -100);
        expect(afterCreate.categoryBreakdown.single.amount, 100);
        expect(afterCreate.budgetPreviews.single.spent, 100);

        await transactions.update(
          user,
          id,
          UpdateTransactionRequest(
            type: TransactionType.income,
            accountId: reserve,
            categoryId: salary,
            amount: 400,
            date: DateTime.utc(2027, 2, 2),
          ),
        );
        final afterEdit = await dashboard.getOverview(user, period);
        expect(afterEdit.totalBalance, 400);
        expect(afterEdit.financialSummary.expenses, 0);
        expect(afterEdit.categoryBreakdown, isEmpty);
        expect(afterEdit.recentTransactions, isEmpty);
        expect(afterEdit.budgetPreviews.single.spent, 0);
        final february = MonthPeriod(month: 2, year: 2027);
        expect(
          (await analyze(selected: february)).cashFlowHistory.last.income,
          400,
        );

        await transactions.delete(user, id);
        final afterDelete = await dashboard.getOverview(user, february);
        expect(afterDelete.totalBalance, 0);
        expect(afterDelete.financialSummary.income, 0);
        expect(afterDelete.recentTransactions, isEmpty);
      },
    );

    test(
      'keeps all Dashboard values internally consistent during transaction edits',
      () async {
        await addBudget(groceries, 100);
        final original = await movement(TransactionType.expense, 100);
        final id = original.transaction.id!;

        final writer = () async {
          for (final amount in [175, 225]) {
            await transactions.update(
              user,
              id,
              UpdateTransactionRequest(
                type: TransactionType.expense,
                accountId: cash,
                categoryId: groceries,
                amount: amount,
                date: day,
              ),
            );
          }
        }();
        final overviews = await Future.wait([
          for (var i = 0; i < 6; i++) dashboard.getOverview(user, period),
        ]);
        await writer;

        for (final overview in overviews) {
          final spent = overview.financialSummary.expenses;
          expect(spent, isIn([100, 175, 225]));
          expect(overview.totalBalance, -spent);
          expect(overview.cashFlowHistory.last.expenses, spent);
          expect(overview.categoryBreakdown.single.amount, spent);
          expect(overview.categoryBreakdown.single.percentage, 100);
          expect(overview.budgetPreviews.single.spent, spent);
          expect(overview.recentTransactions.single.transaction.amount, spent);
        }
        expect(
          (await dashboard.getOverview(user, period)).financialSummary.expenses,
          225,
        );
      },
    );

    test(
      'returns a typed error instead of wrapping an out-of-range total balance',
      () async {
        await accounts.update(
          user,
          cash,
          UpdateAccountRequest(initialBalance: 9223372036854775807),
        );
        await accounts.update(
          user,
          reserve,
          UpdateAccountRequest(initialBalance: 1),
        );
        await expectLater(
          dashboard.getOverview(user, period),
          throwsA(_error(ReportingErrorReason.amountOutOfRange)),
        );
        _expectSummary(
          (await analyze()).financialSummary,
          income: 0,
          expenses: 0,
          savingsRate: 0,
        );
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
