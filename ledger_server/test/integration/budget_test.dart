import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

TypeMatcher<BudgetException> _error(BudgetErrorReason reason) =>
    isA<BudgetException>().having((error) => error.reason, 'reason', reason);

void main() {
  withServerpod('Ledger budgets', (sessionBuilder, endpoints) {
    final budgets = endpoints.budget;
    final categories = endpoints.category;
    final accounts = endpoints.account;
    final transactions = endpoints.transaction;
    final november = MonthPeriod(month: 11, year: 2026);
    final day = DateTime.utc(2026, 11, 12);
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

    CreateBudgetRequest request({
      int? categoryId,
      int amount = 1000,
      int month = 11,
      int year = 2026,
    }) => CreateBudgetRequest(
      categoryId: categoryId ?? groceries,
      amount: amount,
      month: month,
      year: year,
    );

    Future<TransactionDetails> expense({
      int? categoryId,
      int? accountId,
      int amount = 300,
      DateTime? date,
    }) => transactions.create(
      user,
      CreateTransactionRequest(
        type: TransactionType.expense,
        accountId: accountId ?? cash,
        categoryId: categoryId ?? groceries,
        amount: amount,
        date: date ?? day,
      ),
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

    test('rejects unauthenticated access to every budget method', () async {
      for (final call in <Future<Object?> Function()>[
        () => budgets.getOverview(sessionBuilder, november),
        () => budgets.getAll(sessionBuilder, november),
        () => budgets.get(sessionBuilder, 1),
        () => budgets.create(sessionBuilder, request()),
        () =>
            budgets.update(sessionBuilder, 1, UpdateBudgetRequest(amount: 100)),
      ]) {
        await expectLater(
          call(),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      }
      await expectLater(
        budgets.delete(sessionBuilder, 1),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'creates and retrieves an owned budget with current spending',
      () async {
        await expense();
        final created = await budgets.create(user, request());
        final row = created.budget;

        expect(row.authUserId, owner);
        expect(row.categoryId, groceries);
        expect(row.month, november.month);
        expect(row.year, november.year);
        expect(row.amount, 1000);
        expect(row.createdAt.isUtc, isTrue);
        expect(row.updatedAt, row.createdAt);
        expect(created.category.id, groceries);
        expect(created.spent, 300);
        expect(created.remaining, 700);
        expect(created.usagePercentage, closeTo(30, 1e-10));
        expect((await budgets.get(user, row.id!)).toJson(), created.toJson());
        expect(
          (await budgets.getAll(user, november)).single.toJson(),
          created.toJson(),
        );
      },
    );

    test(
      'updates only the limit and deletes without touching the category or transactions',
      () async {
        final spending = await expense();
        final created = await budgets.create(user, request());
        final id = created.budget.id!;
        final unchanged = await budgets.update(
          user,
          id,
          UpdateBudgetRequest(amount: 1000),
        );
        expect(unchanged.toJson(), created.toJson());

        final updated = await budgets.update(
          user,
          id,
          UpdateBudgetRequest(amount: 800),
        );
        expect(updated.budget.updatedAt.isUtc, isTrue);
        expect(
          updated.budget.updatedAt.isAfter(created.budget.updatedAt),
          isTrue,
        );
        expect(
          updated.budget.toJson(),
          created.budget
              .copyWith(amount: 800, updatedAt: updated.budget.updatedAt)
              .toJson(),
        );
        expect(updated.remaining, 500);
        expect(updated.usagePercentage, closeTo(37.5, 1e-10));
        await expectLater(
          budgets.update(user, id, UpdateBudgetRequest(amount: -1)),
          throwsA(_error(BudgetErrorReason.invalidInput)),
        );
        expect((await budgets.get(user, id)).toJson(), updated.toJson());

        await budgets.delete(user, id);
        expect(await Budget.db.findById(session, id), isNull);
        expect(
          (await categories.get(user, groceries)).toJson(),
          created.category.toJson(),
        );
        expect(
          (await transactions.get(user, spending.transaction.id!)).toJson(),
          spending.toJson(),
        );
        await expectLater(
          budgets.delete(user, id),
          throwsA(_error(BudgetErrorReason.notFound)),
        );
      },
    );

    test(
      'rejects duplicate category budgets only within the same reporting month',
      () async {
        final first = await budgets.create(user, request());
        await expectLater(
          budgets.create(user, request(amount: 1200)),
          throwsA(_error(BudgetErrorReason.duplicateBudget)),
        );

        final nextMonth = await budgets.create(user, request(month: 12));
        final nextYear = await budgets.create(user, request(year: 2027));
        final otherCategory = await budgets.create(
          user,
          request(categoryId: dining),
        );
        expect(nextMonth.budget.id, isNot(first.budget.id));
        expect(nextYear.budget.id, isNot(first.budget.id));
        expect((await budgets.getAll(user, november)).map((s) => s.budget.id), [
          first.budget.id,
          otherCategory.budget.id,
        ]);
      },
    );

    test(
      'arbitrates concurrent duplicates using the database unique index',
      () async {
        Future<Object> attempt(int amount) async {
          try {
            return await budgets.create(user, request(amount: amount));
          } on BudgetException catch (error) {
            return error;
          }
        }

        final results = await Future.wait([attempt(1000), attempt(2000)]);

        final winner = results.whereType<BudgetSummary>().single;
        expect(
          results.whereType<BudgetException>().single,
          _error(BudgetErrorReason.duplicateBudget),
        );
        expect(
          (await budgets.getAll(user, november)).single.toJson(),
          winner.toJson(),
        );
      },
    );

    test(
      'validates integer amounts and the supported calendar period',
      () async {
        for (final (candidate, field) in [
          (request(amount: 0), 'amount'),
          (request(amount: -100), 'amount'),
          (request(month: 0), 'month'),
          (request(month: 13), 'month'),
          (request(year: 0), 'year'),
          (request(year: 10000), 'year'),
        ]) {
          await expectLater(
            budgets.create(user, candidate),
            throwsA(
              _error(
                BudgetErrorReason.invalidInput,
              ).having((e) => e.field, 'field', field),
            ),
          );
        }
        await expectLater(
          budgets.getOverview(user, MonthPeriod(month: 13, year: 2026)),
          throwsA(_error(BudgetErrorReason.invalidInput)),
        );
        await expectLater(
          budgets.getAll(user, MonthPeriod(month: 1, year: -1)),
          throwsA(_error(BudgetErrorReason.invalidInput)),
        );
        expect(await budgets.getAll(user, november), isEmpty);
      },
    );

    test(
      'rejects income, unavailable, and foreign categories with a typed error',
      () async {
        final other = signedInAs(await createUser());
        final foreignCategory = await addCategory(other, 'Private groceries');
        for (final id in [salary, -1, foreignCategory]) {
          await expectLater(
            budgets.create(user, request(categoryId: id)),
            throwsA(
              _error(
                BudgetErrorReason.invalidCategory,
              ).having((e) => e.field, 'field', 'categoryId'),
            ),
          );
        }
        expect(await budgets.getAll(user, november), isEmpty);
      },
    );

    test(
      'scopes budgets, expenses and foreign ID errors to the authenticated owner',
      () async {
        final otherOwner = await createUser();
        final other = signedInAs(otherOwner);
        final foreignCategory = await addCategory(other, 'Foreign groceries');
        final foreignAccount = await addAccount(other, 'Foreign wallet');
        final foreign = await budgets.create(
          other,
          request(categoryId: foreignCategory),
        );
        final own = await budgets.create(user, request());
        await expense();
        await transactions.create(
          other,
          CreateTransactionRequest(
            type: TransactionType.expense,
            accountId: foreignAccount,
            categoryId: foreignCategory,
            amount: 100,
            date: day,
          ),
        );
        // The schema's ID-only foreign key permits this fixture. Aggregation must
        // still ignore it for the current owner, even with a matching category ID.
        await LedgerTransaction.db.insertRow(
          session,
          LedgerTransaction(
            authUserId: otherOwner,
            type: TransactionType.expense,
            accountId: foreignAccount,
            categoryId: groceries,
            amount: 999,
            date: day,
            createdAt: day,
            updatedAt: day,
          ),
        );

        final overview = await budgets.getOverview(user, november);
        expect(overview.budgets.single.budget.id, own.budget.id);
        expect(overview.totalSpent, 300);
        expect(overview.totalExpenses, 300);
        expect(overview.categoryBreakdown.single.category.id, groceries);
        for (final id in [foreign.budget.id!, -1]) {
          await expectLater(
            budgets.get(user, id),
            throwsA(_error(BudgetErrorReason.notFound)),
          );
          await expectLater(
            budgets.update(user, id, UpdateBudgetRequest(amount: 500)),
            throwsA(_error(BudgetErrorReason.notFound)),
          );
          await expectLater(
            budgets.delete(user, id),
            throwsA(_error(BudgetErrorReason.notFound)),
          );
        }
        final stillForeign = await budgets.get(other, foreign.budget.id!);
        expect(stillForeign.budget.toJson(), foreign.budget.toJson());
        expect(stillForeign.spent, 100);
      },
    );

    test(
      'includes archived history and permits historical limit edits',
      () async {
        await accounts.update(
          user,
          cash,
          UpdateAccountRequest(initialBalance: 300),
        );
        await expense();
        final created = await budgets.create(user, request());
        await accounts.archive(user, cash);
        await categories.archive(user, groceries);

        final updated = await budgets.update(
          user,
          created.budget.id!,
          UpdateBudgetRequest(amount: 500),
        );
        final overview = await budgets.getOverview(user, november);
        expect(updated.category.isArchived, isTrue);
        expect(updated.spent, 300);
        expect(updated.remaining, 200);
        expect(overview.budgets.single.toJson(), updated.toJson());
        expect(overview.categoryBreakdown.single.category.isArchived, isTrue);
        expect(overview.totalExpenses, 300);
        await expectLater(
          budgets.create(user, request(month: 12)),
          throwsA(_error(BudgetErrorReason.archivedCategory)),
        );
      },
    );

    test(
      'sums expenses across accounts, excludes income and transfers, and reports overspending',
      () async {
        final created = await budgets.create(user, request());
        await expense(amount: 850);
        await expense(accountId: reserve, amount: 400);
        await transactions.create(
          user,
          CreateTransactionRequest(
            type: TransactionType.income,
            accountId: cash,
            categoryId: salary,
            amount: 2500,
            date: day,
          ),
        );
        await transactions.create(
          user,
          CreateTransactionRequest(
            type: TransactionType.transfer,
            accountId: cash,
            destinationAccountId: reserve,
            amount: 750,
            date: day,
          ),
        );

        final updated = await budgets.get(user, created.budget.id!);
        expect(updated.spent, 1250);
        expect(updated.remaining, -250);
        expect(updated.usagePercentage, 125);
        final overview = await budgets.getOverview(user, november);
        expect(overview.totalExpenses, 1250);
        expect(overview.usagePercentage, 125);
        expect(overview.categoryBreakdown.single.percentage, 100);
      },
    );

    test(
      'uses UTC half-open month ranges across December and January',
      () async {
        final december = MonthPeriod(month: 12, year: 2026);
        final january = MonthPeriod(month: 1, year: 2027);
        await budgets.create(user, request(month: 12));
        await budgets.create(user, request(month: 1, year: 2027));
        final daysAndAmounts = [
          (DateTime.utc(2026, 11, 30, 23, 59, 59), 11),
          (DateTime.utc(2026, 12), 200),
          (DateTime.utc(2026, 12, 31, 23, 59, 59, 999, 999), 300),
          (DateTime.utc(2027), 600),
          (DateTime.utc(2027, 2), 700),
        ];
        for (final (date, amount) in daysAndAmounts) {
          await LedgerTransaction.db.insertRow(
            session,
            LedgerTransaction(
              authUserId: owner,
              type: TransactionType.expense,
              accountId: cash,
              categoryId: groceries,
              amount: amount,
              date: date,
              createdAt: day,
              updatedAt: day,
            ),
          );
        }

        final decemberOverview = await budgets.getOverview(user, december);
        final januaryOverview = await budgets.getOverview(user, january);
        expect(decemberOverview.totalSpent, 500);
        expect(decemberOverview.totalExpenses, 500);
        expect(januaryOverview.totalSpent, 600);
        expect(januaryOverview.totalExpenses, 600);
        expect((await budgets.getOverview(user, november)).totalExpenses, 11);
      },
    );

    test(
      'recalculates after transaction creation, replacement and deletion',
      () async {
        final groceryBudget = await budgets.create(user, request());
        final diningBudget = await budgets.create(
          user,
          request(categoryId: dining),
        );
        expect((await budgets.getOverview(user, november)).totalSpent, 0);

        final original = await expense(amount: 200);
        final id = original.transaction.id!;
        expect((await budgets.get(user, groceryBudget.budget.id!)).spent, 200);
        await transactions.update(
          user,
          id,
          UpdateTransactionRequest(
            type: TransactionType.expense,
            accountId: reserve,
            categoryId: dining,
            amount: 450,
            date: day,
          ),
        );
        final edited = await budgets.getOverview(user, november);
        expect(edited.budgets.map((b) => b.spent), [0, 450]);
        expect(edited.totalExpenses, 450);

        await transactions.delete(user, id);
        final deleted = await budgets.getOverview(user, november);
        expect(deleted.totalExpenses, 0);
        expect(deleted.totalSpent, 0);
        expect(deleted.budgets.map((b) => b.budget.toJson()), [
          groceryBudget.budget.toJson(),
          diningBudget.budget.toJson(),
        ]);
      },
    );

    test(
      'separates budgeted spending and all expenses with deterministic category shares',
      () async {
        final diningBudget = await budgets.create(
          user,
          request(categoryId: dining),
        );
        final groceryBudget = await budgets.create(user, request(amount: 500));
        await expense(categoryId: groceries, amount: 250);
        await expense(categoryId: dining, amount: 750);
        await expense(categoryId: housing, amount: 750);

        final overview = await budgets.getOverview(user, november);
        expect(overview.period.toJson(), november.toJson());
        expect(overview.budgets.map((b) => b.budget.id), [
          groceryBudget.budget.id,
          diningBudget.budget.id,
        ]);
        expect(overview.budgets.map((b) => b.spent), [250, 750]);
        expect(overview.totalBudget, 1500);
        expect(overview.totalSpent, 1000);
        expect(overview.remaining, 500);
        expect(overview.usagePercentage, closeTo(1000 / 1500 * 100, 1e-10));
        expect(overview.totalExpenses, 1750);
        expect(overview.categoryBreakdown.map((c) => c.category.id), [
          dining,
          housing,
          groceries,
        ]);
        expect(overview.categoryBreakdown.map((c) => c.amount), [
          750,
          750,
          250,
        ]);
        expect(
          overview.categoryBreakdown[1].percentage,
          closeTo(750 / 1750 * 100, 1e-10),
        );
        expect(
          overview.categoryBreakdown[2].percentage,
          closeTo(250 / 1750 * 100, 1e-10),
        );
      },
    );

    test(
      'returns zero totals for an empty month and actual expenses for an unbudgeted month',
      () async {
        final empty = await budgets.getOverview(user, november);
        expect(empty.budgets, isEmpty);
        expect(empty.categoryBreakdown, isEmpty);
        expect(empty.totalBudget, 0);
        expect(empty.totalSpent, 0);
        expect(empty.remaining, 0);
        expect(empty.usagePercentage, 0);
        expect(empty.totalExpenses, 0);

        await expense(amount: 700);
        final unbudgeted = await budgets.getOverview(user, november);
        expect(unbudgeted.budgets, isEmpty);
        expect(unbudgeted.totalSpent, 0);
        expect(unbudgeted.usagePercentage, 0);
        expect(unbudgeted.totalExpenses, 700);
        expect(unbudgeted.categoryBreakdown.single.percentage, 100);
        expect(
          (await budgets.getOverview(
            user,
            MonthPeriod(month: 12, year: 2026),
          )).totalExpenses,
          0,
        );
      },
    );

    test(
      'returns a typed error instead of wrapping overflowing overview totals',
      () async {
        const maximum = 9223372036854775807;
        final maximumBudget = await budgets.create(
          user,
          request(amount: maximum),
        );
        await budgets.create(user, request(categoryId: dining, amount: 1));
        expect(
          (await budgets.get(user, maximumBudget.budget.id!)).remaining,
          maximum,
        );
        await expectLater(
          budgets.getOverview(user, november),
          throwsA(_error(BudgetErrorReason.amountOutOfRange)),
        );
        expect(await budgets.getAll(user, november), hasLength(2));
      },
    );

    test(
      'orders new budget references with concurrent category archival',
      () async {
        final creation = () async {
          try {
            return await budgets.create(user, request());
          } on BudgetException catch (error) {
            return error;
          }
        }();
        final [written, archived] = await Future.wait([
          creation,
          categories.archive(user, groceries),
        ]);

        expect((archived as Category).isArchived, isTrue);
        if (written is BudgetSummary) {
          expect(written.category.isArchived, isFalse);
          expect(
            (await budgets.get(user, written.budget.id!)).category.isArchived,
            isTrue,
          );
        } else {
          expect(written, _error(BudgetErrorReason.archivedCategory));
          expect(await budgets.getAll(user, november), isEmpty);
        }
      },
    );

    test('serializes an amount change with concurrent deletion', () async {
      final id = (await budgets.create(user, request())).budget.id!;
      final update = () async {
        try {
          final summary = await budgets.update(
            user,
            id,
            UpdateBudgetRequest(amount: 500),
          );
          expect(summary.budget.amount, 500);
        } on BudgetException catch (error) {
          expect(error, _error(BudgetErrorReason.notFound));
        }
      }();
      await Future.wait([update, budgets.delete(user, id)]);

      await expectLater(
        budgets.get(user, id),
        throwsA(_error(BudgetErrorReason.notFound)),
      );
      expect((await categories.get(user, groceries)).id, groceries);
    });
  }, rollbackDatabase: RollbackDatabase.disabled);
}
