import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/accounts/domain/account_repository.dart';
import 'package:ledger/features/accounts/domain/get_accounts_use_case.dart';
import 'package:ledger/features/categories/domain/category_repository.dart';
import 'package:ledger/features/categories/domain/get_categories_use_case.dart';
import 'package:ledger/features/transactions/domain/get_transaction_references_use_case.dart';
import 'package:ledger/features/transactions/domain/transaction_repository.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger/features/transactions/view/transaction_form_cubit.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:mocktail/mocktail.dart';

import 'dashboard_fixture.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

class MockAccountRepository extends Mock implements AccountRepository {}

class MockCategoryRepository extends Mock implements CategoryRepository {}

class MockTransactionEndpoint extends Mock implements EndpointTransaction {}

class MockLedgerClient extends Mock implements Client {}

final List<TransactionDetails> transactionRows = dashboardFixture(
  MonthPeriod(year: 2026, month: 12),
  populated: true,
).recentTransactions;

final transactionSettings = UserSettings(
  authUserId: dashboardFixtureOwner,
  currency: 'USD',
  locale: 'en',
  dateFormat: DateFormatType.yearMonthDay,
  updatedAt: DateTime.utc(2026),
);

TransactionPage transactionPage(
  List<TransactionDetails> items, {
  int? total,
  bool more = false,
}) => TransactionPage(
  items: items,
  totalCount: total ?? items.length,
  hasMore: more,
);

class TransactionFixtureReferences {
  TransactionFixtureReferences() {
    final wallet = transactionRows.first.account;
    final food = transactionRows.first.category!;
    when(() => accounts.getAll(any())).thenAnswer(
      (_) async => right([
        AccountSummary(account: wallet, balance: 100),
        AccountSummary(
          account: wallet.copyWith(id: 2, name: 'Savings'),
          balance: 100,
        ),
      ]),
    );
    when(() => categories.getAll(any())).thenAnswer(
      (_) async => right([
        food,
        food.copyWith(id: 2, name: 'Salary', type: CategoryType.income),
      ]),
    );
  }

  final accounts = MockAccountRepository();
  final categories = MockCategoryRepository();

  GetTransactionReferencesUseCase get useCase =>
      GetTransactionReferencesUseCase(
        GetAccountsUseCase(accounts),
        GetCategoriesUseCase(categories),
      );
}

TransactionFormCubit transactionForm(
  TransactionRepository repository, {
  TransactionFixtureReferences? references,
  void Function()? onMutation,
  Stream<UuidValue>? referenceInvalidations,
}) => TransactionFormCubit(
  getTransaction: GetTransactionUseCase(repository),
  getReferences: (references ?? TransactionFixtureReferences()).useCase,
  create: CreateTransactionUseCase(repository),
  update: UpdateTransactionUseCase(repository),
  delete: DeleteTransactionUseCase(repository),
  onMutation: onMutation ?? () {},
  referenceInvalidations: referenceInvalidations,
  now: () => DateTime(2026, 12, 4, 23),
);

const transactionsTestFailure = NetworkFailure(
  'Could not connect.',
  reason: 'network.unavailable',
);
