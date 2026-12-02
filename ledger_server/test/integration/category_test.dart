import 'package:ledger_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

TypeMatcher<CategoryException> _categoryError(CategoryErrorReason reason) =>
    isA<CategoryException>().having((error) => error.reason, 'reason', reason);

CreateCategoryRequest _request({
  String name = 'Groceries',
  CategoryType type = CategoryType.expense,
  String icon = 'shopping_cart',
  String color = '#15803d',
}) => CreateCategoryRequest(name: name, type: type, icon: icon, color: color);

void main() {
  withServerpod('Ledger categories', (sessionBuilder, endpoints) {
    final categories = endpoints.category;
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

    Future<CategoryErrorReason?> reason(Future<Category> call) async {
      try {
        await call;
        return null;
      } on CategoryException catch (error) {
        return error.reason;
      }
    }

    setUp(() async {
      session = sessionBuilder.build();
      addTearDown(session.close);
      owner = await createUser();
      user = signedInAs(owner);
    });

    test('rejects unauthenticated requests to every method', () async {
      for (final call in <Future<Object?> Function()>[
        () => categories.getAll(sessionBuilder),
        () => categories.get(sessionBuilder, 1),
        () => categories.create(sessionBuilder, _request()),
        () => categories.update(sessionBuilder, 1, UpdateCategoryRequest()),
        () => categories.archive(sessionBuilder, 1),
        () => categories.restore(sessionBuilder, 1),
      ]) {
        await expectLater(
          call(),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      }
    });

    test(
      'creates and retrieves an active category with normalized fields',
      () async {
        final created = await categories.create(
          user,
          _request(name: '  Groceries  '),
        );

        expect(created.authUserId, owner);
        expect(created.name, 'Groceries');
        expect(created.type, CategoryType.expense);
        expect(created.icon, 'shopping_cart');
        expect(created.color, '#15803D');
        expect(created.isArchived, isFalse);
        expect(created.createdAt.isUtc, isTrue);
        expect(created.updatedAt, created.createdAt);
        expect(
          (await categories.get(user, created.id!)).toJson(),
          created.toJson(),
        );
      },
    );

    test(
      'filters by type with deterministic active and archived ordering',
      () async {
        final groceries = await categories.create(user, _request());
        final dining = await categories.create(user, _request(name: 'Dining'));
        final salary = await categories.create(
          user,
          _request(name: 'Salary', type: CategoryType.income),
        );
        final freelance = await categories.create(
          user,
          _request(name: 'Freelance', type: CategoryType.income),
        );
        expect((await categories.getAll(user)).map((c) => c.id), [
          dining.id,
          groceries.id,
          freelance.id,
          salary.id,
        ]);

        await categories.archive(user, groceries.id!);

        expect(
          (await categories.getAll(
            user,
            type: CategoryType.expense,
          )).map((c) => c.id),
          [dining.id],
        );
        expect(
          (await categories.getAll(
            user,
            type: CategoryType.expense,
            includeArchived: true,
          )).map((c) => c.id),
          [dining.id, groceries.id],
        );
        expect(
          (await categories.getAll(
            user,
            type: CategoryType.income,
          )).map((c) => c.id),
          [freelance.id, salary.id],
        );
      },
    );

    test(
      'partially updates a category and preserves omitted fields and type',
      () async {
        final created = await categories.create(
          user,
          _request(type: CategoryType.income),
        );
        final id = created.id!;
        final updated = await categories.update(
          user,
          id,
          UpdateCategoryRequest(name: '  Markets  '),
        );

        expect(updated.updatedAt.isUtc, isTrue);
        expect(updated.updatedAt.isAfter(created.updatedAt), isTrue);
        expect(
          updated.toJson(),
          created
              .copyWith(name: 'Markets', updatedAt: updated.updatedAt)
              .toJson(),
        );
        expect(
          (await categories.update(user, id, UpdateCategoryRequest())).toJson(),
          updated.toJson(),
        );
        expect(
          (await categories.update(
            user,
            id,
            UpdateCategoryRequest(name: ' Markets ', color: '#15803d'),
          )).toJson(),
          updated.toJson(),
        );
      },
    );

    test(
      'rejects duplicate active names on create and rename within a type',
      () async {
        await categories.create(user, _request(name: 'Café'));
        final dining = await categories.create(user, _request(name: 'Dining'));

        await expectLater(
          categories.create(user, _request(name: '  CAFÉ  ')),
          throwsA(_categoryError(CategoryErrorReason.duplicateName)),
        );
        await expectLater(
          categories.update(
            user,
            dining.id!,
            UpdateCategoryRequest(name: 'café', icon: 'restaurant'),
          ),
          throwsA(_categoryError(CategoryErrorReason.duplicateName)),
        );
        final caseChange = await categories.update(
          user,
          dining.id!,
          UpdateCategoryRequest(name: 'DINING'),
        );
        expect(caseChange.name, 'DINING');
        expect(caseChange.icon, dining.icon);

        final income = await categories.create(
          user,
          _request(name: 'CAFÉ', type: CategoryType.income),
        );
        expect(income.type, CategoryType.income);
      },
    );

    test(
      'archives and restores idempotently and requires restore before editing',
      () async {
        final created = await categories.create(user, _request());
        final id = created.id!;

        final archived = await categories.archive(user, id);
        expect(archived.isArchived, isTrue);
        expect(
          (await categories.archive(user, id)).toJson(),
          archived.toJson(),
        );
        expect((await categories.get(user, id)).toJson(), archived.toJson());
        expect(await categories.getAll(user), isEmpty);
        expect(
          (await categories.getAll(
            user,
            includeArchived: true,
          )).single.toJson(),
          archived.toJson(),
        );
        await expectLater(
          categories.update(user, id, UpdateCategoryRequest(name: 'Food')),
          throwsA(_categoryError(CategoryErrorReason.archived)),
        );

        final restored = await categories.restore(user, id);
        expect(restored.isArchived, isFalse);
        expect(
          (await categories.restore(user, id)).toJson(),
          restored.toJson(),
        );
        expect(
          (await categories.update(
            user,
            id,
            UpdateCategoryRequest(name: 'Food'),
          )).name,
          'Food',
        );
      },
    );

    test(
      'keeps historical transaction and budget references when archived',
      () async {
        final category = await categories.create(user, _request());
        final account = await endpoints.account.create(
          user,
          CreateAccountRequest(
            name: 'Cash',
            type: AccountType.cash,
            icon: 'wallet',
            color: '#0F766E',
          ),
        );
        final date = DateTime.utc(2026, 11, 29);
        final expense = await LedgerTransaction.db.insertRow(
          session,
          LedgerTransaction(
            authUserId: owner,
            accountId: account.account.id!,
            categoryId: category.id,
            type: TransactionType.expense,
            amount: 950,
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
            amount: 8000,
            month: date.month,
            year: date.year,
            createdAt: date,
            updatedAt: date,
          ),
        );

        await categories.archive(user, category.id!);

        expect(
          (await LedgerTransaction.db.findById(session, expense.id!))?.toJson(),
          expense.toJson(),
        );
        expect(
          (await Budget.db.findById(session, budget.id!))?.toJson(),
          budget.toJson(),
        );
        expect((await categories.get(user, category.id!)).isArchived, isTrue);
      },
    );

    test('validates names, icons, and colors before writing', () async {
      for (final (request, field) in [
        (_request(name: '   '), 'name'),
        (_request(name: 'x' * 101), 'name'),
        (_request(icon: 'Shopping Cart'), 'icon'),
        (_request(color: '#ZZZZZZ'), 'color'),
      ]) {
        await expectLater(
          categories.create(user, request),
          throwsA(
            _categoryError(
              CategoryErrorReason.invalidInput,
            ).having((e) => e.field, 'field', field),
          ),
        );
      }
      expect(await categories.getAll(user), isEmpty);

      final created = await categories.create(user, _request());
      await expectLater(
        categories.update(
          user,
          created.id!,
          UpdateCategoryRequest(name: 'Food', icon: 'bad/icon'),
        ),
        throwsA(_categoryError(CategoryErrorReason.invalidInput)),
      );
      expect(
        (await categories.get(user, created.id!)).toJson(),
        created.toJson(),
      );
    });

    test(
      'scopes category queries, name checks, and mutations to the session owner',
      () async {
        final other = signedInAs(await createUser());
        final own = await categories.create(user, _request());
        final foreign = await categories.create(other, _request());
        final foreignId = foreign.id!;
        expect(
          (await categories.getAll(user, includeArchived: true)).single.id,
          own.id,
        );

        for (final call in <Future<Object?> Function()>[
          () => categories.get(user, foreignId),
          () => categories.get(user, -1),
          () => categories.update(
            user,
            foreignId,
            UpdateCategoryRequest(name: 'Changed'),
          ),
          () => categories.archive(user, foreignId),
          () => categories.restore(user, foreignId),
        ]) {
          await expectLater(
            call(),
            throwsA(_categoryError(CategoryErrorReason.notFound)),
          );
        }
        expect(
          (await categories.get(other, foreignId)).toJson(),
          foreign.toJson(),
        );
      },
    );

    test('serializes simultaneous creates with the same active name', () async {
      final outcomes = await Future.wait([
        reason(categories.create(user, _request())),
        reason(categories.create(user, _request(name: 'GROCERIES'))),
      ]);

      expect(
        outcomes,
        unorderedEquals([null, CategoryErrorReason.duplicateName]),
      );
      expect(
        (await categories.getAll(user)).single.name.toLowerCase(),
        'groceries',
      );
    });

    test(
      'serializes create against restore for the same active name',
      () async {
        final archived = await categories.create(user, _request());
        await categories.archive(user, archived.id!);

        final outcomes = await Future.wait([
          reason(categories.create(user, _request(name: 'groceries'))),
          reason(categories.restore(user, archived.id!)),
        ]);

        expect(
          outcomes,
          unorderedEquals([null, CategoryErrorReason.duplicateName]),
        );
        expect(
          (await categories.getAll(user)).single.name.toLowerCase(),
          'groceries',
        );
      },
    );

    test(
      'preserves the archived record when an active replacement blocks restore',
      () async {
        final original = await categories.create(user, _request());
        final archived = await categories.archive(user, original.id!);
        final replacement = await categories.create(
          user,
          _request(name: 'GROCERIES'),
        );

        await expectLater(
          categories.restore(user, archived.id!),
          throwsA(_categoryError(CategoryErrorReason.duplicateName)),
        );

        expect(
          (await categories.get(user, archived.id!)).toJson(),
          archived.toJson(),
        );
        expect((await categories.getAll(user)).single.id, replacement.id);
      },
    );

    test('retains both concurrent partial updates', () async {
      final id = (await categories.create(user, _request())).id!;
      await Future.wait([
        categories.update(user, id, UpdateCategoryRequest(name: 'Food')),
        categories.update(user, id, UpdateCategoryRequest(color: '#440066')),
      ]);

      final updated = await categories.get(user, id);
      expect(updated.name, 'Food');
      expect(updated.color, '#440066');
    });

    test(
      'default seeding preserves existing names and archived categories',
      () async {
        final housing = await categories.create(
          user,
          _request(name: 'HOUSING'),
        );
        final dining = await categories.create(user, _request(name: 'Dining'));
        final archived = await categories.archive(user, dining.id!);

        await endpoints.userInitialization.ensureInitialized(user);

        final all = await categories.getAll(user, includeArchived: true);
        expect(all, hasLength(14));
        expect(
          all.singleWhere((c) => c.name.toLowerCase() == 'housing').toJson(),
          housing.toJson(),
        );
        expect(
          all.singleWhere((c) => c.name.toLowerCase() == 'dining').toJson(),
          archived.toJson(),
        );
        expect(await categories.getAll(user), hasLength(13));
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
