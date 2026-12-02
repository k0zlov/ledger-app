import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

TypeMatcher<TransactionException> _error(TransactionErrorReason reason) =>
    isA<TransactionException>().having(
      (error) => error.reason,
      'reason',
      reason,
    );

void main() {
  withServerpod('Ledger transactions', (sessionBuilder, endpoints) {
    final transactions = endpoints.transaction;
    final accounts = endpoints.account;
    final categories = endpoints.category;
    final day = DateTime.utc(2026, 11, 29);
    late Session session;
    late UuidValue owner;
    late TestSessionBuilder user;
    late int cash;
    late int reserve;
    late int groceries;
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
      String name,
      CategoryType type,
    ) async => (await categories.create(
      builder,
      CreateCategoryRequest(
        name: name,
        type: type,
        icon: 'shopping_cart',
        color: '#15803D',
      ),
    )).id!;

    CreateTransactionRequest request({
      TransactionType type = TransactionType.expense,
      int? accountId,
      int? destinationId,
      int? categoryId,
      int amount = 100,
      String? description,
      DateTime? date,
    }) => CreateTransactionRequest(
      type: type,
      accountId: accountId ?? cash,
      destinationAccountId: destinationId,
      categoryId: categoryId,
      amount: amount,
      description: description,
      date: date ?? day,
    );

    UpdateTransactionRequest replacement({
      TransactionType type = TransactionType.expense,
      int? accountId,
      int? destinationId,
      int? categoryId,
      int amount = 100,
      String? description,
      DateTime? date,
    }) => UpdateTransactionRequest(
      type: type,
      accountId: accountId ?? cash,
      destinationAccountId: destinationId,
      categoryId: categoryId,
      amount: amount,
      description: description,
      date: date ?? day,
    );

    Future<int> balance(int id) async => (await accounts.get(user, id)).balance;

    Iterable<int?> ids(TransactionPage page) =>
        page.items.map((item) => item.transaction.id);

    setUp(() async {
      session = sessionBuilder.build();
      addTearDown(session.close);
      owner = await createUser();
      user = signedInAs(owner);
      cash = await addAccount(user, 'Daily Wallet');
      reserve = await addAccount(user, 'Rainy Day');
      groceries = await addCategory(user, 'Groceries', CategoryType.expense);
      salary = await addCategory(user, 'Salary', CategoryType.income);
    });

    test('rejects unauthenticated access to every method', () async {
      for (final call in <Future<Object?> Function()>[
        () => transactions.getAll(sessionBuilder, TransactionFilter()),
        () => transactions.get(sessionBuilder, 1),
        () =>
            transactions.create(sessionBuilder, request(categoryId: groceries)),
        () => transactions.update(
          sessionBuilder,
          1,
          replacement(categoryId: groceries),
        ),
      ]) {
        await expectLater(
          call(),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      }
      await expectLater(
        transactions.delete(sessionBuilder, 1),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test(
      'creates income, expenses and single-row transfers with exact balance effects',
      () async {
        final income = await transactions.create(
          user,
          request(
            type: TransactionType.income,
            categoryId: salary,
            amount: 1250,
            description: '  November pay  ',
            date: DateTime.utc(2026, 11, 29, 23, 59),
          ),
        );
        expect(income.transaction.authUserId, owner);
        expect(income.transaction.date, day);
        expect(income.transaction.date.isUtc, isTrue);
        expect(income.transaction.createdAt.isUtc, isTrue);
        expect(income.transaction.updatedAt, income.transaction.createdAt);
        expect(income.transaction.description, 'November pay');
        expect(income.account.id, cash);
        expect(income.category?.id, salary);
        expect(income.destinationAccount, isNull);
        expect(await balance(cash), 1250);

        final expense = await transactions.create(
          user,
          request(categoryId: groceries, amount: 1400, description: '   '),
        );
        expect(expense.transaction.description, isNull);
        expect(expense.category?.id, groceries);
        expect(await balance(cash), -150);

        final transfer = await transactions.create(
          user,
          request(
            type: TransactionType.transfer,
            destinationId: reserve,
            amount: 275,
          ),
        );
        expect(transfer.account.id, cash);
        expect(transfer.destinationAccount?.id, reserve);
        expect(transfer.category, isNull);
        expect(await balance(cash), -425);
        expect(await balance(reserve), 275);
        expect(
          await LedgerTransaction.db.count(
            session,
            where: (t) => t.authUserId.equals(owner),
          ),
          3,
        );
        expect(
          (await transactions.get(user, transfer.transaction.id!)).toJson(),
          transfer.toJson(),
        );
      },
    );

    test(
      'keeps transaction reads and mutations scoped to the authenticated owner',
      () async {
        final other = signedInAs(await createUser());
        final account = await addAccount(other, 'Other wallet');
        final category = await addCategory(
          other,
          'Other groceries',
          CategoryType.expense,
        );
        final foreign = await transactions.create(
          other,
          request(accountId: account, categoryId: category),
        );
        final foreignId = foreign.transaction.id!;
        final own = await transactions.create(
          user,
          request(categoryId: groceries),
        );

        expect(ids(await transactions.getAll(user, TransactionFilter())), [
          own.transaction.id,
        ]);
        expect(
          (await transactions.getAll(
            user,
            TransactionFilter(accountId: account),
          )).totalCount,
          0,
        );
        for (final id in [foreignId, -1]) {
          await expectLater(
            transactions.get(user, id),
            throwsA(_error(TransactionErrorReason.notFound)),
          );
          await expectLater(
            transactions.update(user, id, replacement(categoryId: groceries)),
            throwsA(_error(TransactionErrorReason.notFound)),
          );
          await expectLater(
            transactions.delete(user, id),
            throwsA(_error(TransactionErrorReason.notFound)),
          );
        }
        expect(
          (await transactions.get(other, foreignId)).toJson(),
          foreign.toJson(),
        );
      },
    );

    test(
      'rejects amounts, dates and descriptions outside the supported input range',
      () async {
        final invalid = [
          (request(categoryId: groceries, amount: 0), 'amount'),
          (request(categoryId: groceries, amount: -5), 'amount'),
          (request(categoryId: groceries, date: DateTime.utc(10000)), 'date'),
          (
            request(categoryId: groceries, description: 'x' * 501),
            'description',
          ),
          (
            request(categoryId: groceries, description: 'bad\u0000text'),
            'description',
          ),
        ];
        for (final (candidate, field) in invalid) {
          await expectLater(
            transactions.create(user, candidate),
            throwsA(
              _error(
                TransactionErrorReason.invalidInput,
              ).having((e) => e.field, 'field', field),
            ),
          );
        }
        expect(
          (await transactions.getAll(user, TransactionFilter())).totalCount,
          0,
        );
      },
    );

    test(
      'rejects nonexistent and foreign account and category references alike',
      () async {
        final other = signedInAs(await createUser());
        final otherAccount = await addAccount(other, 'Private wallet');
        final otherCategory = await addCategory(
          other,
          'Private category',
          CategoryType.expense,
        );
        for (final id in [-1, otherAccount]) {
          await expectLater(
            transactions.create(
              user,
              request(accountId: id, categoryId: groceries),
            ),
            throwsA(
              _error(
                TransactionErrorReason.invalidReference,
              ).having((e) => e.field, 'field', 'accountId'),
            ),
          );
          await expectLater(
            transactions.create(
              user,
              request(type: TransactionType.transfer, destinationId: id),
            ),
            throwsA(
              _error(
                TransactionErrorReason.invalidReference,
              ).having((e) => e.field, 'field', 'destinationAccountId'),
            ),
          );
        }
        for (final id in [-1, otherCategory]) {
          await expectLater(
            transactions.create(user, request(categoryId: id)),
            throwsA(
              _error(
                TransactionErrorReason.invalidReference,
              ).having((e) => e.field, 'field', 'categoryId'),
            ),
          );
        }
        expect(
          (await transactions.getAll(user, TransactionFilter())).totalCount,
          0,
        );
      },
    );

    test(
      'rejects mismatched categories and invalid transaction configurations',
      () async {
        for (final (candidate, expected) in [
          (
            request(categoryId: salary),
            TransactionErrorReason.categoryMismatch,
          ),
          (
            request(type: TransactionType.income, categoryId: groceries),
            TransactionErrorReason.categoryMismatch,
          ),
          (request(), TransactionErrorReason.invalidInput),
          (
            request(categoryId: groceries, destinationId: reserve),
            TransactionErrorReason.invalidInput,
          ),
          (
            request(type: TransactionType.transfer),
            TransactionErrorReason.invalidTransfer,
          ),
          (
            request(type: TransactionType.transfer, destinationId: cash),
            TransactionErrorReason.invalidTransfer,
          ),
          (
            request(
              type: TransactionType.transfer,
              destinationId: reserve,
              categoryId: groceries,
            ),
            TransactionErrorReason.invalidTransfer,
          ),
        ]) {
          await expectLater(
            transactions.create(user, candidate),
            throwsA(_error(expected)),
          );
        }
        expect(
          (await transactions.getAll(user, TransactionFilter())).totalCount,
          0,
        );
      },
    );

    test(
      'replaces editable fields and clears obsolete links across transaction types',
      () async {
        final original = await transactions.create(
          user,
          request(categoryId: groceries, description: 'Old description'),
        );
        final id = original.transaction.id!;
        final transfer = await transactions.update(
          user,
          id,
          replacement(
            type: TransactionType.transfer,
            destinationId: reserve,
            amount: 225,
          ),
        );
        expect(transfer.transaction.id, id);
        expect(transfer.transaction.authUserId, owner);
        expect(transfer.transaction.createdAt, original.transaction.createdAt);
        expect(
          transfer.transaction.updatedAt.isAfter(
            original.transaction.updatedAt,
          ),
          isTrue,
        );
        expect(transfer.transaction.updatedAt.isUtc, isTrue);
        expect(transfer.transaction.categoryId, isNull);
        expect(transfer.transaction.description, isNull);
        expect(transfer.destinationAccount?.id, reserve);
        expect(await balance(cash), -225);
        expect(await balance(reserve), 225);

        final changed = await transactions.update(
          user,
          id,
          replacement(
            type: TransactionType.income,
            accountId: reserve,
            amount: 500,
            categoryId: salary,
            description: '  New income  ',
            date: DateTime.utc(2026, 11, 30, 20),
          ),
        );
        expect(changed.transaction.destinationAccountId, isNull);
        expect(changed.destinationAccount, isNull);
        expect(changed.category?.id, salary);
        expect(changed.transaction.description, 'New income');
        expect(changed.transaction.date, DateTime.utc(2026, 11, 30));
        expect(await balance(cash), 0);
        expect(await balance(reserve), 500);

        final identical = await transactions.update(
          user,
          id,
          replacement(
            type: TransactionType.income,
            accountId: reserve,
            amount: 500,
            categoryId: salary,
            description: '  New income  ',
            date: DateTime.utc(2026, 11, 30, 22),
          ),
        );
        expect(identical.toJson(), changed.toJson());
      },
    );

    test('failed update validation preserves the row and balances', () async {
      final original = await transactions.create(
        user,
        request(categoryId: groceries, description: 'Keep'),
      );
      final id = original.transaction.id!;
      await expectLater(
        transactions.update(
          user,
          id,
          replacement(
            type: TransactionType.income,
            accountId: reserve,
            categoryId: groceries,
            amount: 800,
          ),
        ),
        throwsA(_error(TransactionErrorReason.categoryMismatch)),
      );

      expect((await transactions.get(user, id)).toJson(), original.toJson());
      expect(await balance(cash), -100);
      expect(await balance(reserve), 0);
    });

    test(
      'physically deletes transactions and reverses effects without deleting references',
      () async {
        final income = await transactions.create(
          user,
          request(
            type: TransactionType.income,
            amount: 500,
            categoryId: salary,
          ),
        );
        final expense = await transactions.create(
          user,
          request(amount: 175, categoryId: groceries),
        );
        final transfer = await transactions.create(
          user,
          request(
            type: TransactionType.transfer,
            amount: 75,
            destinationId: reserve,
          ),
        );
        expect(await balance(cash), 250);
        expect(await balance(reserve), 75);

        await transactions.delete(user, transfer.transaction.id!);
        expect(await balance(cash), 325);
        expect(await balance(reserve), 0);
        await transactions.delete(user, expense.transaction.id!);
        expect(await balance(cash), 500);
        await transactions.delete(user, income.transaction.id!);
        expect(await balance(cash), 0);
        expect(
          await LedgerTransaction.db.count(
            session,
            where: (t) => t.authUserId.equals(owner),
          ),
          0,
        );
        expect((await categories.get(user, groceries)).id, groceries);
        expect((await categories.get(user, salary)).id, salary);
      },
    );

    test(
      'rejects out-of-range resulting balances without persisting a transaction',
      () async {
        const maximum = 9223372036854775807;
        await accounts.update(
          user,
          cash,
          UpdateAccountRequest(initialBalance: maximum - 1),
        );
        await transactions.create(
          user,
          request(type: TransactionType.income, categoryId: salary, amount: 1),
        );
        await expectLater(
          transactions.create(
            user,
            request(
              type: TransactionType.income,
              categoryId: salary,
              amount: 1,
            ),
          ),
          throwsA(_error(TransactionErrorReason.balanceOutOfRange)),
        );
        expect(await balance(cash), maximum);
        expect(
          (await transactions.getAll(user, TransactionFilter())).totalCount,
          1,
        );
      },
    );

    test(
      'combines filters and searches descriptions, categories and both account names',
      () async {
        final expense = await transactions.create(
          user,
          request(
            categoryId: groceries,
            description: r'  Morning 100%_\ market  ',
            amount: 300,
          ),
        );
        final later = await transactions.create(
          user,
          request(
            categoryId: groceries,
            description: 'Morning 100XX market',
            date: DateTime.utc(2026, 11, 30),
          ),
        );
        final outgoing = await transactions.create(
          user,
          request(type: TransactionType.transfer, destinationId: reserve),
        );
        final incoming = await transactions.create(
          user,
          request(
            type: TransactionType.transfer,
            accountId: reserve,
            destinationId: cash,
          ),
        );

        for (final term in ['%_', r'\ market', '  MORNING 100%  ']) {
          expect(
            ids(
              await transactions.getAll(user, TransactionFilter(search: term)),
            ),
            [expense.transaction.id],
          );
        }
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(search: 'gRoCeRiEs'),
            ),
          ),
          [later.transaction.id, expense.transaction.id],
        );
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(search: 'RAINY day'),
            ),
          ),
          [incoming.transaction.id, outgoing.transaction.id],
        );
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(
                search: 'Daily Wallet',
                type: TransactionType.transfer,
              ),
            ),
          ),
          [incoming.transaction.id, outgoing.transaction.id],
        );
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(accountId: reserve),
            ),
          ),
          [incoming.transaction.id, outgoing.transaction.id],
        );
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(search: "x' OR true --"),
            ),
          ),
          isEmpty,
        );

        final page = await transactions.getAll(
          user,
          TransactionFilter(
            search: 'MARKET',
            type: TransactionType.expense,
            accountId: cash,
            categoryId: groceries,
            startDate: DateTime.utc(2026, 11, 29, 20),
            endDate: DateTime.utc(2026, 11, 29, 1),
            limit: 1,
          ),
        );
        expect(ids(page), [expense.transaction.id]);
        expect(page.totalCount, 1);
        expect(page.hasMore, isFalse);
      },
    );

    test(
      'paginates in deterministic date and amount order and keeps total count on empty pages',
      () async {
        final a = (await transactions.create(
          user,
          request(categoryId: groceries),
        )).transaction.id!;
        final b = (await transactions.create(
          user,
          request(
            categoryId: groceries,
            amount: 500,
            date: DateTime.utc(2026, 11, 28),
          ),
        )).transaction.id!;
        final c = (await transactions.create(
          user,
          request(categoryId: groceries, amount: 500),
        )).transaction.id!;

        final first = await transactions.getAll(
          user,
          TransactionFilter(limit: 2),
        );
        final last = await transactions.getAll(
          user,
          TransactionFilter(offset: 2, limit: 2),
        );
        final pastEnd = await transactions.getAll(
          user,
          TransactionFilter(offset: 5),
        );
        expect(ids(first), [c, a]);
        expect(first.totalCount, 3);
        expect(first.hasMore, isTrue);
        expect(ids(last), [b]);
        expect(last.totalCount, 3);
        expect(last.hasMore, isFalse);
        expect(pastEnd.items, isEmpty);
        expect(pastEnd.totalCount, 3);
        expect(pastEnd.hasMore, isFalse);
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(sort: TransactionSort.dateAscending),
            ),
          ),
          [b, a, c],
        );
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(sort: TransactionSort.amountDescending),
            ),
          ),
          [c, b, a],
        );
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(sort: TransactionSort.amountAscending),
            ),
          ),
          [a, b, c],
        );
      },
    );

    test(
      'includes the whole end day and rejects invalid pagination and date ranges',
      () async {
        final legacy = await LedgerTransaction.db.insertRow(
          session,
          LedgerTransaction(
            authUserId: owner,
            type: TransactionType.expense,
            accountId: cash,
            categoryId: groceries,
            amount: 1,
            date: DateTime.utc(2026, 11, 29, 23, 59),
            createdAt: day,
            updatedAt: day,
          ),
        );
        await transactions.create(
          user,
          request(categoryId: groceries, date: DateTime.utc(2026, 11, 30)),
        );

        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(startDate: day, endDate: day, limit: 100),
            ),
          ),
          [legacy.id],
        );
        for (final (filter, field) in [
          (TransactionFilter(offset: -1), 'offset'),
          (TransactionFilter(limit: 0), 'limit'),
          (TransactionFilter(limit: 101), 'limit'),
          (
            TransactionFilter(
              startDate: day,
              endDate: DateTime.utc(2026, 11, 28),
            ),
            'endDate',
          ),
          (TransactionFilter(startDate: DateTime.utc(0)), 'startDate'),
        ]) {
          await expectLater(
            transactions.getAll(user, filter),
            throwsA(
              _error(
                TransactionErrorReason.invalidInput,
              ).having((e) => e.field, 'field', field),
            ),
          );
        }
      },
    );

    test(
      'keeps archived history readable, searchable and editable without changing balances',
      () async {
        await accounts.update(
          user,
          cash,
          UpdateAccountRequest(initialBalance: 100),
        );
        final original = await transactions.create(
          user,
          request(categoryId: groceries),
        );
        final id = original.transaction.id!;
        await accounts.archive(user, cash);
        await categories.archive(user, groceries);

        final read = await transactions.get(user, id);
        expect(read.account.isArchived, isTrue);
        expect(read.category?.isArchived, isTrue);
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(search: 'groceries'),
            ),
          ),
          [id],
        );
        expect(
          ids(
            await transactions.getAll(
              user,
              TransactionFilter(search: 'daily wallet'),
            ),
          ),
          [id],
        );

        final edited = await transactions.update(
          user,
          id,
          replacement(categoryId: groceries, description: '  Receipt  '),
        );
        expect(edited.transaction.description, 'Receipt');
        expect(edited.category?.isArchived, isTrue);
        for (final candidate in [
          replacement(categoryId: groceries, amount: 101),
          replacement(categoryId: groceries, accountId: reserve),
        ]) {
          await expectLater(
            transactions.update(user, id, candidate),
            throwsA(_error(TransactionErrorReason.archivedReference)),
          );
        }
        await expectLater(
          transactions.delete(user, id),
          throwsA(_error(TransactionErrorReason.archivedReference)),
        );
        expect((await transactions.get(user, id)).toJson(), edited.toJson());
        expect(await balance(cash), 0);
        expect(await balance(reserve), 0);

        await accounts.restore(user, cash);
        await transactions.delete(user, id);
        expect(await balance(cash), 100);
      },
    );

    test(
      'retains an archived category only while its type still matches',
      () async {
        final original = await transactions.create(
          user,
          request(categoryId: groceries),
        );
        final id = original.transaction.id!;
        await categories.archive(user, groceries);

        final edited = await transactions.update(
          user,
          id,
          replacement(categoryId: groceries, amount: 225),
        );
        expect(edited.category?.isArchived, isTrue);
        expect(await balance(cash), -225);

        await expectLater(
          transactions.update(
            user,
            id,
            replacement(type: TransactionType.income, categoryId: groceries),
          ),
          throwsA(_error(TransactionErrorReason.categoryMismatch)),
        );
        expect((await transactions.get(user, id)).toJson(), edited.toJson());
      },
    );

    test(
      'rejects creating and replacing references to archived accounts or categories',
      () async {
        final archivedCategory = await addCategory(
          user,
          'Archived spending',
          CategoryType.expense,
        );
        final archivedAccount = await addAccount(user, 'Archived wallet');
        await categories.archive(user, archivedCategory);
        await accounts.archive(user, archivedAccount);

        for (final (candidate, field) in [
          (request(categoryId: archivedCategory), 'categoryId'),
          (
            request(accountId: archivedAccount, categoryId: groceries),
            'accountId',
          ),
          (
            request(
              type: TransactionType.transfer,
              destinationId: archivedAccount,
            ),
            'destinationAccountId',
          ),
        ]) {
          await expectLater(
            transactions.create(user, candidate),
            throwsA(
              _error(
                TransactionErrorReason.archivedReference,
              ).having((e) => e.field, 'field', field),
            ),
          );
        }
        final original = await transactions.create(
          user,
          request(categoryId: groceries),
        );
        final id = original.transaction.id!;
        for (final candidate in [
          replacement(categoryId: archivedCategory),
          replacement(accountId: archivedAccount, categoryId: groceries),
          replacement(
            type: TransactionType.transfer,
            destinationId: archivedAccount,
          ),
        ]) {
          await expectLater(
            transactions.update(user, id, candidate),
            throwsA(_error(TransactionErrorReason.archivedReference)),
          );
        }
        expect((await transactions.get(user, id)).toJson(), original.toJson());
      },
    );

    test(
      'protects an archived transfer destination while allowing an unchanged contribution',
      () async {
        final otherSource = await addAccount(user, 'Other source');
        await accounts.update(
          user,
          reserve,
          UpdateAccountRequest(initialBalance: -100),
        );
        final transfer = await transactions.create(
          user,
          request(type: TransactionType.transfer, destinationId: reserve),
        );
        final id = transfer.transaction.id!;
        await accounts.archive(user, reserve);

        final moved = await transactions.update(
          user,
          id,
          replacement(
            type: TransactionType.transfer,
            accountId: otherSource,
            destinationId: reserve,
          ),
        );
        expect(moved.destinationAccount?.isArchived, isTrue);
        expect(await balance(cash), 0);
        expect(await balance(otherSource), -100);
        expect(await balance(reserve), 0);
        await expectLater(
          transactions.update(
            user,
            id,
            replacement(
              type: TransactionType.transfer,
              accountId: otherSource,
              destinationId: reserve,
              amount: 101,
            ),
          ),
          throwsA(_error(TransactionErrorReason.archivedReference)),
        );
        await expectLater(
          transactions.delete(user, id),
          throwsA(_error(TransactionErrorReason.archivedReference)),
        );
        expect((await transactions.get(user, id)).toJson(), moved.toJson());
      },
    );

    test('serializes new transactions with account archival', () async {
      final write = () async {
        try {
          return await transactions.create(
            user,
            request(categoryId: groceries),
          );
        } on TransactionException catch (error) {
          return error;
        }
      }();
      final archive = () async {
        try {
          return await accounts.archive(user, cash);
        } on AccountException catch (error) {
          return error;
        }
      }();
      final [written, archived] = await Future.wait([write, archive]);

      if (archived is AccountSummary) {
        expect(written, _error(TransactionErrorReason.archivedReference));
        expect(archived.account.isArchived, isTrue);
        expect(await balance(cash), 0);
      } else {
        expect(
          archived,
          isA<AccountException>().having(
            (e) => e.reason,
            'reason',
            AccountErrorReason.nonZeroBalance,
          ),
        );
        expect(written, isA<TransactionDetails>());
        expect(await balance(cash), -100);
      }
    });

    test('serializes transaction deletion with account archival', () async {
      await accounts.update(
        user,
        cash,
        UpdateAccountRequest(initialBalance: 100),
      );
      final original = await transactions.create(
        user,
        request(categoryId: groceries),
      );
      final id = original.transaction.id!;

      final deletion = () async {
        try {
          await transactions.delete(user, id);
          return null;
        } on TransactionException catch (error) {
          return error;
        }
      }();
      final archive = () async {
        try {
          return await accounts.archive(user, cash);
        } on AccountException catch (error) {
          return error;
        }
      }();
      final [deleted, archived] = await Future.wait([deletion, archive]);

      if (archived is AccountSummary) {
        expect(deleted, _error(TransactionErrorReason.archivedReference));
        expect((await transactions.get(user, id)).account.isArchived, isTrue);
        expect(await balance(cash), 0);
      } else {
        expect(
          archived,
          isA<AccountException>().having(
            (e) => e.reason,
            'reason',
            AccountErrorReason.nonZeroBalance,
          ),
        );
        expect(deleted, isNull);
        expect(await balance(cash), 100);
      }
    });

    test(
      'orders category archiving with the insertion of a new reference',
      () async {
        final write = () async {
          try {
            return await transactions.create(
              user,
              request(categoryId: groceries),
            );
          } on TransactionException catch (error) {
            return error;
          }
        }();
        final [written, archived] = await Future.wait([
          write,
          categories.archive(user, groceries),
        ]);

        expect((archived as Category).isArchived, isTrue);
        if (written is TransactionDetails) {
          expect(written.category?.isArchived, isFalse);
          expect(
            (await transactions.get(
              user,
              written.transaction.id!,
            )).category?.isArchived,
            isTrue,
          );
        } else {
          expect(written, _error(TransactionErrorReason.archivedReference));
          expect(
            (await transactions.getAll(user, TransactionFilter())).totalCount,
            0,
          );
        }
      },
    );

    test(
      'concurrent opposing transfers use deterministic account locking',
      () async {
        await Future.wait([
          transactions.create(
            user,
            request(
              type: TransactionType.transfer,
              destinationId: reserve,
            ),
          ),
          transactions.create(
            user,
            request(
              type: TransactionType.transfer,
              accountId: reserve,
              destinationId: cash,
              amount: 175,
            ),
          ),
        ]);

        expect(await balance(cash), 75);
        expect(await balance(reserve), -75);
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
