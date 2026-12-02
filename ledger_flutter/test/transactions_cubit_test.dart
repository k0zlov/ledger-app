import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/services/financial_data_invalidation_service.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger/features/transactions/view/transactions_cubit.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:mocktail/mocktail.dart';

import 'dashboard_fixture.dart';
import 'transactions_fixture.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(TransactionFilter());
    registerFallbackValue((
      includeArchived: false,
      type: null as CategoryType?,
    ));
  });

  testWidgets('debounces search and discards a superseded response', (
    tester,
  ) async {
    final repo = MockTransactionRepository();
    final refs = TransactionFixtureReferences();
    final first = Completer<Either<Failure, TransactionPage>>();
    final requested = <TransactionFilter>[];
    when(() => repo.getAll(any())).thenAnswer((call) async {
      final query = call.positionalArguments.single as TransactionFilter;
      requested.add(query);
      return query.search == null
          ? first.future
          : right(transactionPage([transactionRows[1]]));
    });
    final cubit = TransactionsCubit(GetTransactionsUseCase(repo), refs.useCase);
    addTearDown(cubit.close);
    final initialization = cubit.initialize();
    cubit.setSearch('m');
    await tester.pump(const Duration(milliseconds: 200));
    cubit.setSearch(' market ');
    await tester.pump(const Duration(milliseconds: 299));
    expect(requested, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(requested.last.search, 'market');
    expect(requested.last.offset, 0);
    first.complete(right(transactionPage([transactionRows.first])));
    await initialization;
    expect(cubit.state.items, [transactionRows[1]]);
    verify(() => refs.accounts.getAll(true)).called(1);
    verify(
      () => refs.categories.getAll((includeArchived: true, type: null)),
    ).called(1);
  });

  test(
    'combines filters and sorting, retries pages and deduplicates rows',
    () async {
      final repo = MockTransactionRepository();
      final requested = <TransactionFilter>[];
      final pending = Completer<Either<Failure, TransactionPage>>();
      var pageAttempts = 0;
      when(() => repo.getAll(any())).thenAnswer((call) async {
        final query = call.positionalArguments.single as TransactionFilter;
        requested.add(query);
        if (query.offset == 0) {
          return right(
            transactionPage(
              transactionRows.take(2).toList(),
              total: 4,
              more: true,
            ),
          );
        }
        if (++pageAttempts == 1) return pending.future;
        return right(transactionPage(transactionRows.sublist(1, 4), total: 4));
      });
      final cubit = TransactionsCubit(
        GetTransactionsUseCase(repo),
        TransactionFixtureReferences().useCase,
      );
      addTearDown(cubit.close);
      await cubit.initialize(period: MonthPeriod(year: 2026, month: 11));
      expect(requested.first.endDate, DateTime.utc(2026, 11, 30));
      await cubit.changeFilters(
        requested.first.copyWith(
          type: TransactionType.expense,
          accountId: 1,
          categoryId: 8,
          search: 'market',
        ),
      );
      await cubit.setSort(TransactionSort.amountAscending);
      final page = cubit.loadMore();
      await cubit.loadMore();
      expect(pageAttempts, 1);
      pending.complete(left(transactionsTestFailure));
      await page;
      expect(cubit.state.paginationFailure, isTrue);
      expect(cubit.state.items, transactionRows.take(2).toList());
      await cubit.retry();
      expect(cubit.state.items, transactionRows.take(4).toList());
      expect(cubit.state.totalCount, 4);
      expect(cubit.state.hasMore, isFalse);
      final request = requested.last;
      expect(
        (
          request.offset,
          request.type,
          request.accountId,
          request.categoryId,
          request.search,
          request.sort,
        ),
        (
          2,
          TransactionType.expense,
          1,
          8,
          'market',
          TransactionSort.amountAscending,
        ),
      );
      await cubit.refresh();
      expect(requested.last.offset, 0);
      await cubit.reset();
      expect(requested.last.type, isNull);
      expect(requested.last.startDate, isNull);
    },
  );

  test('coalesces owner-scoped changes while the branch is inactive', () async {
    final repo = MockTransactionRepository();
    when(
      () => repo.getAll(any()),
    ).thenAnswer((_) async => right(transactionPage([])));
    final changes = FinancialDataInvalidationService();
    final cubit = TransactionsCubit(
      GetTransactionsUseCase(repo),
      TransactionFixtureReferences().useCase,
      invalidations: changes.changesFor(dashboardFixtureOwner),
    );
    addTearDown(changes.dispose);
    addTearDown(cubit.close);
    await cubit.initialize();
    cubit.setActive(false);
    changes
      ..notify(dashboardFixtureOwner)
      ..notify(dashboardFixtureOwner);
    await Future<void>.delayed(Duration.zero);
    verify(() => repo.getAll(any())).called(1);
    cubit.setActive(true);
    await Future<void>.delayed(Duration.zero);
    verify(() => repo.getAll(any())).called(1);
    changes.notify(
      UuidValue.fromString('b4655e3a-15a2-4e8c-942f-d751eaeb222c'),
    );
    await Future<void>.delayed(Duration.zero);
    verifyNever(() => repo.getAll(any()));
  });
}
