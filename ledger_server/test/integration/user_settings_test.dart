import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Ledger user settings', (sessionBuilder, endpoints) {
    late Session session;
    late UuidValue owner;
    late TestSessionBuilder user;
    final settings = endpoints.userSettings;

    Future<UuidValue> createUser() async {
      final user = await AuthUser.db.insertRow(
        session,
        AuthUser(scopeNames: {}),
      );
      return user.id!;
    }

    TestSessionBuilder signedInAs(UuidValue userId) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        userId.toString(),
        {},
      ),
    );

    Future<UserSettings> initializeUser() =>
        endpoints.userInitialization.ensureInitialized(user);

    setUp(() async {
      session = sessionBuilder.build();
      addTearDown(session.close);
      owner = await createUser();
      user = signedInAs(owner);
    });

    test('rejects unauthenticated get and update requests', () async {
      await expectLater(
        settings.get(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        settings.update(
          sessionBuilder,
          UpdateUserSettingsRequest(currency: 'USD'),
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('retrieves settings for the signed-in user', () async {
      final initialized = await initializeUser();

      final retrieved = await settings.get(user);

      expect(retrieved.authUserId, owner);
      expect(retrieved.toJson(), initialized.toJson());
    });

    test('initializes a new user on the first get', () async {
      final retrieved = await settings.get(user);

      expect(retrieved.authUserId, owner);
      expect(retrieved.currency, 'UAH');
      expect(retrieved.locale, 'en');
      expect(
        (await endpoints.userInitialization.ensureInitialized(user)).id,
        retrieved.id,
      );
      expect(
        await Account.db.count(
          session,
          where: (t) => t.authUserId.equals(owner),
        ),
        1,
      );
      expect(
        await Category.db.count(
          session,
          where: (t) => t.authUserId.equals(owner),
        ),
        14,
      );
    });

    test('initializes a new user before applying a valid update', () async {
      final updated = await settings.update(
        user,
        UpdateUserSettingsRequest(currency: 'CAD'),
      );

      expect(updated.authUserId, owner);
      expect(updated.currency, 'CAD');
      expect(updated.locale, 'en');
      expect((await settings.get(user)).toJson(), updated.toJson());
    });

    test(
      'normalizes and updates currency while preserving omitted fields',
      () async {
        final before = await initializeUser();

        final updated = await settings.update(
          user,
          UpdateUserSettingsRequest(currency: ' gbp '),
        );

        expect(updated.updatedAt.isUtc, isTrue);
        expect(updated.updatedAt.isAfter(before.updatedAt), isTrue);
        expect(
          updated.toJson(),
          before
              .copyWith(currency: 'GBP', updatedAt: updated.updatedAt)
              .toJson(),
        );
      },
    );

    test('updates locale, theme, and date format', () async {
      await initializeUser();

      final updated = await settings.update(
        user,
        UpdateUserSettingsRequest(
          locale: ' UK ',
          theme: AppThemeMode.dark,
          dateFormat: DateFormatType.yearMonthDay,
        ),
      );

      expect(updated.locale, 'uk');
      expect(updated.theme, AppThemeMode.dark);
      expect(updated.dateFormat, DateFormatType.yearMonthDay);
      expect((await settings.get(user)).toJson(), updated.toJson());
    });

    test(
      'persists notification preferences including explicit false values',
      () async {
        await initializeUser();
        final enabled = await settings.update(
          user,
          UpdateUserSettingsRequest(monthlyReportsEnabled: true),
        );
        expect(enabled.monthlyReportsEnabled, isTrue);

        final disabled = await settings.update(
          user,
          UpdateUserSettingsRequest(
            budgetAlertsEnabled: false,
            monthlyReportsEnabled: false,
          ),
        );

        expect(disabled.budgetAlertsEnabled, isFalse);
        expect(disabled.monthlyReportsEnabled, isFalse);
        expect((await settings.get(user)).toJson(), disabled.toJson());
      },
    );

    test(
      'leaves the record and timestamp intact for empty and unchanged requests',
      () async {
        final before = await initializeUser();

        final empty = await settings.update(user, UpdateUserSettingsRequest());
        final unchanged = await settings.update(
          user,
          UpdateUserSettingsRequest(
            currency: 'uah',
            locale: 'en',
            budgetAlertsEnabled: true,
          ),
        );

        expect(empty.toJson(), before.toJson());
        expect(unchanged.toJson(), before.toJson());
        expect((await settings.get(user)).toJson(), before.toJson());
      },
    );

    test(
      'rejects unsupported currencies and locales without applying other fields',
      () async {
        final before = await initializeUser();

        await expectLater(
          settings.update(
            user,
            UpdateUserSettingsRequest(currency: 'ZZZ', locale: 'uk'),
          ),
          throwsA(
            isA<UserSettingsValidationException>().having(
              (error) => error.field,
              'field',
              'currency',
            ),
          ),
        );
        await expectLater(
          settings.update(
            user,
            UpdateUserSettingsRequest(currency: 'USD', locale: 'en-US'),
          ),
          throwsA(
            isA<UserSettingsValidationException>().having(
              (error) => error.field,
              'field',
              'locale',
            ),
          ),
        );

        expect((await settings.get(user)).toJson(), before.toJson());
      },
    );

    test('rejects invalid updates before initializing a new user', () async {
      await expectLater(
        settings.update(user, UpdateUserSettingsRequest(locale: '')),
        throwsA(isA<UserSettingsValidationException>()),
      );

      expect(
        await UserSettings.db.count(
          session,
          where: (t) => t.authUserId.equals(owner),
        ),
        0,
      );
    });

    test('concurrent updates to different fields both persist', () async {
      final before = await initializeUser();

      await Future.wait([
        settings.update(user, UpdateUserSettingsRequest(currency: 'EUR')),
        settings.update(
          user,
          UpdateUserSettingsRequest(budgetAlertsEnabled: false),
        ),
      ]);

      final after = await settings.get(user);
      expect(after.id, before.id);
      expect(after.currency, 'EUR');
      expect(after.budgetAlertsEnabled, isFalse);
    });

    test('keeps settings isolated between users', () async {
      final before = await initializeUser();
      final otherOwner = await createUser();
      final other = signedInAs(otherOwner);

      final updated = await settings.update(
        other,
        UpdateUserSettingsRequest(locale: 'uk'),
      );

      expect(updated.authUserId, otherOwner);
      expect(updated.id, isNot(before.id));
      expect((await settings.get(other)).locale, 'uk');
      expect((await settings.get(user)).toJson(), before.toJson());
    });

    test(
      'changing display currency preserves financial records and amounts',
      () async {
        await initializeUser();
        final date = DateTime.utc(2026, 11, 29);
        final cash = (await Account.db.find(
          session,
          where: (t) => t.authUserId.equals(owner),
        )).single;
        final account = await Account.db.updateRow(
          session,
          cash.copyWith(initialBalance: 15050),
        );
        final category = (await Category.db.findFirstRow(
          session,
          where: (t) => t.authUserId.equals(owner) & t.name.equals('Groceries'),
        ))!;
        final transaction = await LedgerTransaction.db.insertRow(
          session,
          LedgerTransaction(
            authUserId: owner,
            accountId: account.id!,
            categoryId: category.id,
            type: TransactionType.expense,
            amount: 1025,
            date: date,
            createdAt: date,
            updatedAt: date,
          ),
        );
        final budget = await Budget.db.insertRow(
          session,
          Budget(
            authUserId: owner,
            categoryId: category.id!,
            amount: 5075,
            month: date.month,
            year: date.year,
            createdAt: date,
            updatedAt: date,
          ),
        );

        final updated = await settings.update(
          user,
          UpdateUserSettingsRequest(currency: 'JPY'),
        );

        expect(updated.currency, 'JPY');
        expect(
          (await Account.db.findById(session, account.id!))?.toJson(),
          account.toJson(),
        );
        expect(
          (await Category.db.findById(session, category.id!))?.toJson(),
          category.toJson(),
        );
        expect(
          (await LedgerTransaction.db.findById(
            session,
            transaction.id!,
          ))?.toJson(),
          transaction.toJson(),
        );
        expect(
          (await Budget.db.findById(session, budget.id!))?.toJson(),
          budget.toJson(),
        );
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
