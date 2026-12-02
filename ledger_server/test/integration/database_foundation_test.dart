import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Ledger database foundation', (sessionBuilder, _) {
    late Session session;
    late UuidValue authUserId;
    final date = DateTime.utc(2026, 11, 29);

    setUp(() async {
      session = sessionBuilder.build();
      addTearDown(session.close);
      final user = await AuthUser.db.insertRow(
        session,
        AuthUser(scopeNames: {}),
      );
      authUserId = user.id!;
    });

    test('persists a transfer and settings defaults', () async {
      final source = await Account.db.insertRow(
        session,
        Account(
          authUserId: authUserId,
          name: 'Cash',
          type: AccountType.cash,
          initialBalance: -12550,
          icon: 'cash',
          color: '#487089',
          createdAt: date,
          updatedAt: date,
        ),
      );
      final destination = await Account.db.insertRow(
        session,
        Account(
          authUserId: authUserId,
          name: 'Savings',
          type: AccountType.savings,
          icon: 'savings',
          color: '#487089',
          createdAt: date,
          updatedAt: date,
        ),
      );
      final transfer = await LedgerTransaction.db.insertRow(
        session,
        LedgerTransaction(
          authUserId: authUserId,
          accountId: source.id!,
          destinationAccountId: destination.id,
          type: TransactionType.transfer,
          amount: 12550,
          date: date,
          createdAt: date,
          updatedAt: date,
        ),
      );
      final settings = await UserSettings.db.insertRow(
        session,
        UserSettings(authUserId: authUserId, updatedAt: date),
      );

      expect(source.initialBalance, -12550);
      expect(destination.initialBalance, 0);
      expect(destination.isArchived, isFalse);
      expect(transfer.destinationAccountId, destination.id);
      expect(transfer.categoryId, isNull);
      expect(transfer.description, isNull);
      expect(transfer.type, TransactionType.transfer);
      expect(transfer.amount, 12550);
      expect(transfer.date.isUtc, isTrue);
      expect(transfer.date, date);
      expect(settings.currency, 'UAH');
      expect(settings.locale, 'en');
      expect(settings.theme, AppThemeMode.system);
      expect(settings.dateFormat, DateFormatType.dayMonthYear);
      expect(settings.budgetAlertsEnabled, isTrue);
      expect(settings.monthlyReportsEnabled, isFalse);

      await expectLater(
        Account.db.deleteRow(session, destination),
        throwsA(isA<DatabaseForeignKeyViolationException>()),
      );
    });

    test('rejects a second budget for the same category and month', () async {
      final category = await Category.db.insertRow(
        session,
        Category(
          authUserId: authUserId,
          name: 'Groceries',
          type: CategoryType.expense,
          icon: 'cart',
          color: '#487089',
          createdAt: date,
          updatedAt: date,
        ),
      );
      final budget = Budget(
        authUserId: authUserId,
        categoryId: category.id!,
        amount: 12550,
        month: date.month,
        year: date.year,
        createdAt: date,
        updatedAt: date,
      );
      await Budget.db.insertRow(session, budget);

      await expectLater(
        Budget.db.insertRow(session, budget.copyWith(amount: 15000)..id = null),
        throwsA(
          isA<DatabaseUniqueViolationException>().having(
            (error) => error.constraintName,
            'constraint',
            'budgets_user_category_year_month_uidx',
          ),
        ),
      );
    });

    test('rejects a second settings row for the same owner', () async {
      final settings = UserSettings(authUserId: authUserId, updatedAt: date);
      await UserSettings.db.insertRow(session, settings);

      await expectLater(
        UserSettings.db.insertRow(session, settings.copyWith()..id = null),
        throwsA(
          isA<DatabaseUniqueViolationException>().having(
            (error) => error.constraintName,
            'constraint',
            'user_settings_user_uidx',
          ),
        ),
      );
    });
  });
}
