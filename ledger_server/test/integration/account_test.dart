import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

TypeMatcher<AccountException> _accountError(AccountErrorReason reason) =>
    isA<AccountException>().having((error) => error.reason, 'reason', reason);

CreateAccountRequest _request({
  String name = 'Cash',
  String icon = 'wallet',
  String color = '#0f766e',
  int? initialBalance,
}) => CreateAccountRequest(
  name: name,
  type: AccountType.cash,
  icon: icon,
  color: color,
  initialBalance: initialBalance,
);

void main() {
  withServerpod('Ledger accounts', (sessionBuilder, endpoints) {
    final accounts = endpoints.account;
    final date = DateTime.utc(2026, 11, 29);
    late Session session;
    late UuidValue owner;
    late TestSessionBuilder user;

    Future<UuidValue> createUser() async =>
        (await AuthUser.db.insertRow(session, AuthUser(scopeNames: {}))).id!;

    TestSessionBuilder signedInAs(UuidValue id) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        id.toString(),
        {},
      ),
    );

    Future<void> addMovement(
      int accountId,
      TransactionType type,
      int amount, {
      int? destinationId,
      int? categoryId,
      UuidValue? transactionOwner,
    }) async {
      await LedgerTransaction.db.insertRow(
        session,
        LedgerTransaction(
          authUserId: transactionOwner ?? owner,
          accountId: accountId,
          destinationAccountId: destinationId,
          categoryId: categoryId,
          type: type,
          amount: amount,
          date: date,
          createdAt: date,
          updatedAt: date,
        ),
      );
    }

    setUp(() async {
      session = sessionBuilder.build();
      addTearDown(session.close);
      owner = await createUser();
      user = signedInAs(owner);
    });

    test('rejects unauthenticated requests to every method', () async {
      for (final call in <Future<Object?> Function()>[
        () => accounts.getAll(sessionBuilder),
        () => accounts.get(sessionBuilder, 1),
        () => accounts.create(sessionBuilder, _request()),
        () => accounts.update(sessionBuilder, 1, UpdateAccountRequest()),
        () => accounts.archive(sessionBuilder, 1),
        () => accounts.restore(sessionBuilder, 1),
      ]) {
        await expectLater(
          call(),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      }
    });

    test(
      'creates and retrieves an active account with a zero opening balance by default',
      () async {
        final created = await accounts.create(user, _request(name: '  Cash  '));
        final account = created.account;

        expect(account.authUserId, owner);
        expect(account.name, 'Cash');
        expect(account.type, AccountType.cash);
        expect(account.color, '#0F766E');
        expect(account.icon, 'wallet');
        expect(account.initialBalance, 0);
        expect(created.balance, 0);
        expect(account.isArchived, isFalse);
        expect(account.createdAt.isUtc, isTrue);
        expect(account.updatedAt, account.createdAt);
        expect(
          (await accounts.get(user, account.id!)).toJson(),
          created.toJson(),
        );
        expect((await accounts.getAll(user)).single.toJson(), created.toJson());
      },
    );

    test(
      'supports negative opening balances and partial corrections',
      () async {
        final created = await accounts.create(
          user,
          _request(initialBalance: -4500),
        );
        final id = created.account.id!;
        expect(created.balance, -4500);

        final renamed = await accounts.update(
          user,
          id,
          UpdateAccountRequest(name: '  Wallet  '),
        );
        expect(renamed.balance, -4500);
        expect(renamed.account.updatedAt.isUtc, isTrue);
        expect(
          renamed.account.updatedAt.isAfter(created.account.updatedAt),
          isTrue,
        );
        expect(
          renamed.account.toJson(),
          created.account
              .copyWith(name: 'Wallet', updatedAt: renamed.account.updatedAt)
              .toJson(),
        );

        final corrected = await accounts.update(
          user,
          id,
          UpdateAccountRequest(initialBalance: 0, type: AccountType.bank),
        );
        expect(corrected.balance, 0);
        expect(corrected.account.type, AccountType.bank);
        expect(corrected.account.initialBalance, 0);
        expect(
          (await accounts.update(user, id, UpdateAccountRequest())).toJson(),
          corrected.toJson(),
        );
        final unchanged = await accounts.update(
          user,
          id,
          UpdateAccountRequest(
            name: ' Wallet ',
            color: '#0f766e',
            initialBalance: 0,
          ),
        );
        expect(unchanged.toJson(), corrected.toJson());
      },
    );

    test(
      'sums income, expenses, and both transfer legs across multiple accounts',
      () async {
        final first = await accounts.create(
          user,
          _request(initialBalance: 10000),
        );
        final second = await accounts.create(
          user,
          _request(name: 'Second', initialBalance: -1000),
        );
        final third = await accounts.create(
          user,
          _request(name: 'Third', initialBalance: 250),
        );
        final firstId = first.account.id!;
        final secondId = second.account.id!;
        final groceries = await endpoints.category.create(
          user,
          CreateCategoryRequest(
            name: 'Groceries',
            type: CategoryType.expense,
            icon: 'shopping_cart',
            color: '#15803D',
          ),
        );
        final salary = await endpoints.category.create(
          user,
          CreateCategoryRequest(
            name: 'Salary',
            type: CategoryType.income,
            icon: 'payments',
            color: '#15803D',
          ),
        );
        await addMovement(
          firstId,
          TransactionType.income,
          2500,
          categoryId: salary.id,
        );
        await addMovement(
          firstId,
          TransactionType.expense,
          975,
          categoryId: groceries.id,
        );
        await addMovement(
          firstId,
          TransactionType.transfer,
          2475,
          destinationId: secondId,
        );
        await addMovement(
          secondId,
          TransactionType.transfer,
          500,
          destinationId: firstId,
        );
        await endpoints.category.archive(user, groceries.id!);

        final summaries = await accounts.getAll(user);

        expect(
          {
            for (final summary in summaries)
              summary.account.id: summary.balance,
          },
          {
            firstId: 9550,
            secondId: 975,
            third.account.id: 250,
          },
        );
        expect((await accounts.get(user, firstId)).balance, 9550);
        expect((await accounts.get(user, secondId)).balance, 975);
      },
    );

    test(
      'keeps movement totals exact beyond the range of an individual stored amount',
      () async {
        const maximum = 9223372036854775807;
        final created = await accounts.create(
          user,
          _request(initialBalance: -10),
        );
        final id = created.account.id!;
        await addMovement(id, TransactionType.income, maximum);
        await addMovement(id, TransactionType.income, 5);

        expect((await accounts.get(user, id)).balance, maximum - 5);
        await expectLater(
          accounts.update(user, id, UpdateAccountRequest(initialBalance: 0)),
          throwsA(_accountError(AccountErrorReason.balanceOutOfRange)),
        );
        expect((await accounts.get(user, id)).account.initialBalance, -10);
      },
    );

    test(
      'archives a calculated zero balance and restores idempotently',
      () async {
        final created = await accounts.create(
          user,
          _request(initialBalance: -2500),
        );
        final id = created.account.id!;
        await addMovement(id, TransactionType.income, 2500);

        final archived = await accounts.archive(user, id);
        expect(archived.account.isArchived, isTrue);
        expect(archived.balance, 0);
        expect((await accounts.archive(user, id)).toJson(), archived.toJson());
        expect((await accounts.get(user, id)).toJson(), archived.toJson());
        expect(await accounts.getAll(user), isEmpty);
        expect(
          (await accounts.getAll(user, includeArchived: true)).single.toJson(),
          archived.toJson(),
        );
        await expectLater(
          accounts.update(user, id, UpdateAccountRequest(name: 'New')),
          throwsA(_accountError(AccountErrorReason.archived)),
        );

        final restored = await accounts.restore(user, id);
        expect(restored.account.isArchived, isFalse);
        expect(restored.balance, 0);
        expect((await accounts.restore(user, id)).toJson(), restored.toJson());
        expect(
          (await accounts.update(
            user,
            id,
            UpdateAccountRequest(name: 'New'),
          )).account.name,
          'New',
        );
      },
    );

    test('rejects archiving a non-zero calculated balance', () async {
      final created = await accounts.create(user, _request());
      final id = created.account.id!;
      await addMovement(id, TransactionType.expense, 1);

      await expectLater(
        accounts.archive(user, id),
        throwsA(_accountError(AccountErrorReason.nonZeroBalance)),
      );
      final active = await accounts.get(user, id);
      expect(active.balance, -1);
      expect(active.account.toJson(), created.account.toJson());
    });

    test('validates names, icons, and colors before writing', () async {
      for (final (request, field) in [
        (_request(name: '   '), 'name'),
        (_request(name: 'x' * 101), 'name'),
        (_request(icon: 'Bad/Icon'), 'icon'),
        (_request(color: '#a0f'), 'color'),
      ]) {
        await expectLater(
          accounts.create(user, request),
          throwsA(
            _accountError(
              AccountErrorReason.invalidInput,
            ).having((e) => e.field, 'field', field),
          ),
        );
      }
      expect(await accounts.getAll(user), isEmpty);

      final created = await accounts.create(user, _request());
      await expectLater(
        accounts.update(
          user,
          created.account.id!,
          UpdateAccountRequest(name: 'Changed', color: 'red'),
        ),
        throwsA(_accountError(AccountErrorReason.invalidInput)),
      );
      expect(
        (await accounts.get(user, created.account.id!)).toJson(),
        created.toJson(),
      );
    });

    test(
      'scopes accounts and transaction movements to the session owner',
      () async {
        final otherOwner = await createUser();
        final other = signedInAs(otherOwner);
        final owned = await accounts.create(user, _request());
        final foreign = await accounts.create(
          other,
          _request(initialBalance: 50),
        );
        final ownedId = owned.account.id!;
        final foreignId = foreign.account.id!;

        // The ID-only foreign keys permit these fixtures. The balance query must
        // independently restrict both source and destination legs to the owner.
        await addMovement(
          ownedId,
          TransactionType.income,
          999,
          transactionOwner: otherOwner,
        );
        await addMovement(
          foreignId,
          TransactionType.transfer,
          25,
          destinationId: ownedId,
          transactionOwner: otherOwner,
        );
        expect(
          (await accounts.getAll(user, includeArchived: true)).single.toJson(),
          owned.toJson(),
        );
        expect((await accounts.get(user, ownedId)).balance, 0);

        for (final call in <Future<Object?> Function()>[
          () => accounts.get(user, foreignId),
          () => accounts.get(user, -1),
          () => accounts.update(
            user,
            foreignId,
            UpdateAccountRequest(name: 'Changed'),
          ),
          () => accounts.archive(user, foreignId),
          () => accounts.restore(user, foreignId),
        ]) {
          await expectLater(
            call(),
            throwsA(_accountError(AccountErrorReason.notFound)),
          );
        }
        final stillForeign = await accounts.get(other, foreignId);
        expect(stillForeign.account.toJson(), foreign.account.toJson());
        expect(stillForeign.balance, 25);
      },
    );

    test('retains both concurrent partial updates', () async {
      final id = (await accounts.create(user, _request())).account.id!;
      await Future.wait([
        accounts.update(user, id, UpdateAccountRequest(name: 'Bank')),
        accounts.update(user, id, UpdateAccountRequest(initialBalance: -200)),
      ]);

      final result = await accounts.get(user, id);
      expect(result.account.name, 'Bank');
      expect(result.balance, -200);
    });

    test('serializes archive with an opening balance correction', () async {
      final id = (await accounts.create(user, _request())).account.id!;
      Future<AccountErrorReason?> reason(Future<AccountSummary> call) async {
        try {
          await call;
          return null;
        } on AccountException catch (error) {
          return error.reason;
        }
      }

      final outcomes = await Future.wait([
        reason(accounts.archive(user, id)),
        reason(
          accounts.update(user, id, UpdateAccountRequest(initialBalance: 100)),
        ),
      ]);
      final result = await accounts.get(user, id);
      if (result.account.isArchived) {
        expect(outcomes, [null, AccountErrorReason.archived]);
        expect(result.balance, 0);
      } else {
        expect(outcomes, [AccountErrorReason.nonZeroBalance, null]);
        expect(result.balance, 100);
      }
    });
  }, rollbackDatabase: RollbackDatabase.disabled);
}
