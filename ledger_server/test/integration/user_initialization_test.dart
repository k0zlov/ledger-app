import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod(
    'Ledger user initialization',
    (sessionBuilder, endpoints) {
      late Session session;
      late UuidValue owner;
      final endpoint = endpoints.userInitialization;

      Future<UuidValue> createUser() async {
        final user = await AuthUser.db.insertRow(
          session,
          AuthUser(scopeNames: {}),
        );
        return user.id!;
      }

      TestSessionBuilder signedInAs(UuidValue userId) =>
          sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              userId.toString(),
              {},
            ),
          );

      Future<void> expectRecordCounts(
        UuidValue userId, {
        required int settings,
        required int accounts,
        required int categories,
      }) async {
        expect(
          await UserSettings.db.count(
            session,
            where: (t) => t.authUserId.equals(userId),
          ),
          settings,
        );
        expect(
          await Account.db.count(
            session,
            where: (t) => t.authUserId.equals(userId),
          ),
          accounts,
        );
        expect(
          await Category.db.count(
            session,
            where: (t) => t.authUserId.equals(userId),
          ),
          categories,
        );
      }

      setUp(() async {
        session = sessionBuilder.build();
        addTearDown(session.close);
        owner = await createUser();
      });

      test('rejects an unauthenticated request', () async {
        await expectLater(
          endpoint.ensureInitialized(sessionBuilder),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
        await expectRecordCounts(
          owner,
          settings: 0,
          accounts: 0,
          categories: 0,
        );
      });

      test('creates the complete defaults for a new user', () async {
        final settings = await endpoint.ensureInitialized(signedInAs(owner));

        expect(settings.id, isNotNull);
        expect(settings.authUserId, owner);
        expect(settings.currency, 'UAH');
        expect(settings.locale, 'en');
        expect(settings.theme, AppThemeMode.system);
        expect(settings.dateFormat, DateFormatType.dayMonthYear);
        expect(settings.budgetAlertsEnabled, isTrue);
        expect(settings.monthlyReportsEnabled, isFalse);
        expect(settings.updatedAt.isUtc, isTrue);
        final storedSettings = await UserSettings.db.find(
          session,
          where: (t) => t.authUserId.equals(owner),
        );
        expect(storedSettings.single.toJson(), settings.toJson());

        final accounts = await Account.db.find(
          session,
          where: (t) => t.authUserId.equals(owner),
        );
        final account = accounts.single;
        expect(account.name, 'Cash');
        expect(account.type, AccountType.cash);
        expect(account.initialBalance, 0);
        expect(account.isArchived, isFalse);
        expect(account.icon, 'wallet');
        expect(account.color, '#0F766E');
        expect(account.createdAt, settings.updatedAt);
        expect(account.updatedAt, settings.updatedAt);

        final categories = await Category.db.find(
          session,
          where: (t) => t.authUserId.equals(owner),
        );
        expect(
          categories
              .where((c) => c.type == CategoryType.expense)
              .map((c) => c.name),
          unorderedEquals([
            'Housing',
            'Groceries',
            'Dining',
            'Transportation',
            'Shopping',
            'Health',
            'Entertainment',
            'Education',
            'Other',
          ]),
        );
        expect(
          categories
              .where((c) => c.type == CategoryType.income)
              .map((c) => c.name),
          unorderedEquals([
            'Salary',
            'Freelance',
            'Investments',
            'Gifts',
            'Other',
          ]),
        );
        for (final category in categories) {
          expect(category.icon, matches(r'^[a-z][a-z_]*$'));
          expect(category.color, matches(r'^#[0-9A-F]{6}$'));
          expect(category.isArchived, isFalse);
          expect(category.createdAt, settings.updatedAt);
          expect(category.updatedAt, settings.updatedAt);
        }
        expect(
          await LedgerTransaction.db.count(
            session,
            where: (t) => t.authUserId.equals(owner),
          ),
          0,
        );
        expect(
          await Budget.db.count(
            session,
            where: (t) => t.authUserId.equals(owner),
          ),
          0,
        );
      });

      test(
        'returns the same settings on repeat calls without duplicating rows',
        () async {
          final user = signedInAs(owner);
          final first = await endpoint.ensureInitialized(user);
          final second = await endpoint.ensureInitialized(user);

          expect(second.toJson(), first.toJson());
          await expectRecordCounts(
            owner,
            settings: 1,
            accounts: 1,
            categories: 14,
          );
        },
      );

      test('preserves changes to settings, accounts, and categories', () async {
        final user = signedInAs(owner);
        final settings = await endpoint.ensureInitialized(user);
        final editedSettings = await UserSettings.db.updateRow(
          session,
          settings.copyWith(currency: 'USD', theme: AppThemeMode.dark),
        );
        final account = (await Account.db.find(
          session,
          where: (t) => t.authUserId.equals(owner),
        )).single;
        final editedAccount = await Account.db.updateRow(
          session,
          account.copyWith(name: 'Wallet', initialBalance: 1500),
        );
        final categories = await Category.db.find(
          session,
          where: (t) => t.authUserId.equals(owner),
        );
        final groceries = categories.singleWhere((c) => c.name == 'Groceries');
        final housing = categories.singleWhere((c) => c.name == 'Housing');
        final archived = await Category.db.updateRow(
          session,
          groceries.copyWith(isArchived: true),
        );
        await Category.db.deleteRow(session, housing);

        final result = await endpoint.ensureInitialized(user);

        expect(result.toJson(), editedSettings.toJson());
        expect(
          (await Account.db.findById(session, account.id!))?.toJson(),
          editedAccount.toJson(),
        );
        expect(
          (await Category.db.findById(session, archived.id!))?.toJson(),
          archived.toJson(),
        );
        expect(
          await Category.db.findFirstRow(
            session,
            where: (t) => t.authUserId.equals(owner) & t.name.equals('Housing'),
          ),
          isNull,
        );
        await expectRecordCounts(
          owner,
          settings: 1,
          accounts: 1,
          categories: 13,
        );
      });

      test(
        'isolates settings and financial records by authenticated user',
        () async {
          final otherOwner = await createUser();
          final first = await endpoint.ensureInitialized(signedInAs(owner));
          await expectRecordCounts(
            otherOwner,
            settings: 0,
            accounts: 0,
            categories: 0,
          );

          final second = await endpoint.ensureInitialized(
            signedInAs(otherOwner),
          );

          expect(first.authUserId, owner);
          expect(second.authUserId, otherOwner);
          expect(second.id, isNot(first.id));
          await expectRecordCounts(
            owner,
            settings: 1,
            accounts: 1,
            categories: 14,
          );
          await expectRecordCounts(
            otherOwner,
            settings: 1,
            accounts: 1,
            categories: 14,
          );
        },
      );

      test('concurrent requests create one set of defaults', () async {
        final user = signedInAs(owner);
        final settings = await Future.wait([
          for (var i = 0; i < 8; i++) endpoint.ensureInitialized(user),
        ]);

        expect(
          settings.map((row) => row.toJson()),
          everyElement(settings.first.toJson()),
        );
        await expectRecordCounts(
          owner,
          settings: 1,
          accounts: 1,
          categories: 14,
        );
      });

      test('rolls back all writes when category creation fails', () async {
        final user = signedInAs(owner);
        // This constraint only exists in the ephemeral test database. It fails
        // category insertion after the service inserts settings and Cash.
        await session.db.unsafeSimpleExecute('''
          ALTER TABLE categories ADD CONSTRAINT reject_salary_for_test
          CHECK (name <> 'Salary') NOT VALID
        ''');
        try {
          await expectLater(
            endpoint.ensureInitialized(user),
            throwsA(
              isA<DatabaseQueryException>().having(
                (error) => error.constraintName,
                'constraint name',
                'reject_salary_for_test',
              ),
            ),
          );
          await expectRecordCounts(
            owner,
            settings: 0,
            accounts: 0,
            categories: 0,
          );
        } finally {
          await session.db.unsafeSimpleExecute(
            'ALTER TABLE categories DROP CONSTRAINT reject_salary_for_test',
          );
        }

        await endpoint.ensureInitialized(user);
        await expectRecordCounts(
          owner,
          settings: 1,
          accounts: 1,
          categories: 14,
        );
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
