import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/features/transactions/data/transaction_provider.dart';
import 'package:ledger/features/transactions/data/transaction_repository_impl.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger/features/transactions/view/transaction_form_screen.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'transactions_fixture.dart';

void main() {
  setUpAll(initializeDateFormatting);
  setUpAll(() {
    final date = DateTime.utc(2026, 12);
    registerFallbackValue((
      includeArchived: false,
      type: null as CategoryType?,
    ));
    registerFallbackValue(
      CreateTransactionRequest(
        type: TransactionType.expense,
        accountId: 1,
        amount: 1,
        date: date,
      ),
    );
    registerFallbackValue((
      id: 1,
      request: UpdateTransactionRequest(
        type: TransactionType.expense,
        accountId: 1,
        amount: 1,
        date: date,
      ),
    ));
  });

  test(
    'repository and use cases preserve typed RPC errors and successful deletion',
    () async {
      final client = MockLedgerClient();
      final endpoint = MockTransactionEndpoint();
      when(() => client.transaction).thenReturn(endpoint);
      when(
        () => endpoint.get(1),
      ).thenAnswer((_) async => transactionRows.first);
      when(() => endpoint.delete(1)).thenAnswer((_) async {});
      when(() => endpoint.delete(2)).thenThrow(
        TransactionException(
          message: 'Restore the account first.',
          reason: TransactionErrorReason.archivedReference,
          field: 'accountId',
        ),
      );
      final repo = TransactionRepositoryImpl(TransactionProvider(client));
      expect(
        (await GetTransactionUseCase(repo)(1)).getRight().toNullable(),
        transactionRows.first,
      );
      expect(
        (await DeleteTransactionUseCase(repo)(1)).getRight().toNullable(),
        unit,
      );
      final failure = (await DeleteTransactionUseCase(repo)(
        2,
      )).getLeft().toNullable();
      expect(
        (failure?.reason, failure?.field, failure?.message),
        (
          'transaction.archivedReference',
          'accountId',
          'Restore the account first.',
        ),
      );
    },
  );

  test(
    'validates locally and creates all three types with exact amounts',
    () async {
      final repo = MockTransactionRepository();
      final submitted = <CreateTransactionRequest>[];
      when(() => repo.create(any())).thenAnswer((call) async {
        submitted.add(
          call.positionalArguments.single as CreateTransactionRequest,
        );
        return right(transactionRows.first);
      });
      var invalidations = 0;
      final cubit = transactionForm(repo, onMutation: () => invalidations++);
      addTearDown(cubit.close);
      await cubit.initialize();
      expect(cubit.state.date, DateTime.utc(2026, 12, 4));
      expect(await cubit.save(), isFalse);
      expect(
        cubit.state.errors.keys,
        containsAll(['amount', 'accountId', 'categoryId']),
      );
      expect(submitted, isEmpty);
      cubit
        ..setAmount(LedgerMoney.tryParse('123.09'))
        ..setAccount(1)
        ..setCategory(1)
        ..setDescription('  market  ');
      expect(await cubit.save(), isTrue);
      cubit
        ..setType(TransactionType.income)
        ..setCategory(2);
      expect(await cubit.save(), isTrue);
      cubit
        ..setType(TransactionType.transfer)
        ..setDestination(1);
      expect(await cubit.save(), isFalse);
      cubit.setDestination(2);
      expect(await cubit.save(), isTrue);
      expect(
        submitted.map(
          (r) => (
            r.type,
            r.amount,
            r.categoryId,
            r.destinationAccountId,
            r.description,
          ),
        ),
        [
          (TransactionType.expense, 12309, 1, null, 'market'),
          (TransactionType.income, 12309, 2, null, 'market'),
          (TransactionType.transfer, 12309, null, 2, 'market'),
        ],
      );
      expect(invalidations, 3);
    },
  );

  test(
    'retains historical archived references and clears obsolete edit fields',
    () async {
      final repo = MockTransactionRepository();
      final original = transactionRows.first;
      final archived = original.copyWith(
        category: original.category!.copyWith(isArchived: true),
      );
      when(() => repo.get(1)).thenAnswer((_) async => right(archived));
      final updates = <UpdateTransactionRequest>[];
      when(() => repo.update(any())).thenAnswer((call) async {
        final input =
            call.positionalArguments.single
                as ({int id, UpdateTransactionRequest request});
        expect(input.id, 1);
        updates.add(input.request);
        return right(archived);
      });
      final cubit = transactionForm(repo);
      addTearDown(cubit.close);
      await cubit.initialize(id: 1);
      expect(cubit.state.original!.category!.isArchived, isTrue);
      expect(await cubit.save(), isTrue);
      cubit
        ..setType(TransactionType.transfer)
        ..setDestination(2)
        ..setDescription(' ');
      expect(await cubit.save(), isTrue);
      cubit
        ..setType(TransactionType.income)
        ..setCategory(2);
      expect(await cubit.save(), isTrue);
      expect(
        updates.map(
          (r) => (r.categoryId, r.destinationAccountId, r.description),
        ),
        [
          (1, null, 'Market'),
          (null, 2, null),
          (2, null, null),
        ],
      );
    },
  );

  for (final width in [320.0, 390.0, 1100.0]) {
    testWidgets('edit form at ${width.toInt()} px confirms deletion', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 780);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repo = MockTransactionRepository();
      when(
        () => repo.get(1),
      ).thenAnswer((_) async => right(transactionRows.first));
      when(() => repo.delete(1)).thenAnswer((_) async => right(unit));
      var closed = 0;
      var mutations = 0;
      final cubit = transactionForm(repo, onMutation: () => mutations++);
      addTearDown(cubit.close);
      await cubit.initialize(id: 1);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider.value(
            value: cubit,
            child: TransactionFormScreen(
              editing: true,
              settings: transactionSettings,
              onClose: () => closed++,
              onAccounts: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), width >= 840 ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Delete Transaction'));
      await tester.tap(find.text('Delete Transaction'));
      await tester.pumpAndSettle();
      expect(find.text('Delete transaction?'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      verifyNever(() => repo.delete(1));
      await tester.tap(find.text('Delete Transaction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      verify(() => repo.delete(1)).called(1);
      expect((mutations, closed), (1, 1));
      expect(tester.takeException(), isNull);
    });
  }
}
