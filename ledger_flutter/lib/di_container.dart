import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ledger/core/infrastructure/local_preferences.dart';
import 'package:ledger/core/infrastructure/serverpod_client.dart';
import 'package:ledger/core/navigation/navigation_service.dart';
import 'package:ledger/core/navigation/router.dart';
import 'package:ledger/core/services/financial_data_invalidation_service.dart';
import 'package:ledger/features/accounts/data/account_provider.dart';
import 'package:ledger/features/accounts/data/account_repository_impl.dart';
import 'package:ledger/features/accounts/domain/account_repository.dart';
import 'package:ledger/features/accounts/domain/account_use_cases.dart';
import 'package:ledger/features/accounts/domain/get_accounts_use_case.dart';
import 'package:ledger/features/accounts/view/account_form_cubit.dart';
import 'package:ledger/features/accounts/view/accounts_cubit.dart';
import 'package:ledger/features/analytics/data/analytics_provider.dart';
import 'package:ledger/features/analytics/data/analytics_repository_impl.dart';
import 'package:ledger/features/analytics/domain/analytics_repository.dart';
import 'package:ledger/features/analytics/domain/get_analytics_overview_use_case.dart';
import 'package:ledger/features/analytics/view/analytics_cubit.dart';
import 'package:ledger/features/auth/data/auth_provider.dart';
import 'package:ledger/features/auth/data/auth_repository_impl.dart';
import 'package:ledger/features/auth/data/ledger_session_storage.dart';
import 'package:ledger/features/auth/domain/auth_repository.dart';
import 'package:ledger/features/auth/domain/auth_use_cases.dart';
import 'package:ledger/features/auth/view/auth_cubit.dart';
import 'package:ledger/features/auth/view/auth_form_cubits.dart';
import 'package:ledger/features/budgets/data/budget_provider.dart';
import 'package:ledger/features/budgets/data/budget_repository_impl.dart';
import 'package:ledger/features/budgets/domain/budget_repository.dart';
import 'package:ledger/features/budgets/domain/budget_use_cases.dart';
import 'package:ledger/features/budgets/view/budget_form_cubit.dart';
import 'package:ledger/features/budgets/view/budgets_cubit.dart';
import 'package:ledger/features/categories/data/category_provider.dart';
import 'package:ledger/features/categories/data/category_repository_impl.dart';
import 'package:ledger/features/categories/domain/category_repository.dart';
import 'package:ledger/features/categories/domain/category_use_cases.dart';
import 'package:ledger/features/categories/domain/get_categories_use_case.dart';
import 'package:ledger/features/categories/view/categories_cubit.dart';
import 'package:ledger/features/categories/view/category_form_cubit.dart';
import 'package:ledger/features/dashboard/data/dashboard_provider.dart';
import 'package:ledger/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:ledger/features/dashboard/domain/dashboard_repository.dart';
import 'package:ledger/features/dashboard/domain/get_dashboard_overview_use_case.dart';
import 'package:ledger/features/dashboard/view/dashboard_cubit.dart';
import 'package:ledger/features/settings/data/settings_provider.dart';
import 'package:ledger/features/settings/data/settings_repository_impl.dart';
import 'package:ledger/features/settings/domain/settings_repository.dart';
import 'package:ledger/features/settings/domain/settings_use_cases.dart';
import 'package:ledger/features/transactions/data/transaction_provider.dart';
import 'package:ledger/features/transactions/data/transaction_repository_impl.dart';
import 'package:ledger/features/transactions/domain/get_transaction_references_use_case.dart';
import 'package:ledger/features/transactions/domain/transaction_repository.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger/features/transactions/view/transaction_form_cubit.dart';
import 'package:ledger/features/transactions/view/transactions_cubit.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

Future<void> registerDependencies({
  Future<Client> Function()? clientFactory,
  LedgerSessionStorage? sessionStorage,
}) async {
  _infrastructure(clientFactory, sessionStorage ?? LedgerSessionStorage());
  _settings();
  _authentication();
  _dashboard();
  _accountManagement();
  _transactions();
  _budgets();
  _analytics();
  _navigation();
  await Future.wait([getIt.allReady(), initializeDateFormatting()]);
}

void _infrastructure(
  Future<Client> Function()? clientFactory,
  LedgerSessionStorage sessionStorage,
) {
  getIt
    ..registerSingleton(sessionStorage)
    ..registerLazySingleton(
      FinancialDataInvalidationService.new,
      dispose: (service) => service.dispose(),
    )
    ..registerSingleton<StreamController<UuidValue>>(
      StreamController.broadcast(),
      dispose: (controller) => controller.close(),
    )
    ..registerSingletonAsync<Client>(() async {
      if (clientFactory != null) {
        final client = await clientFactory();
        if (client.authKeyProvider == null) {
          client.authSessionManager = FlutterAuthSessionManager(
            storage: sessionStorage,
          );
        }
        return client;
      }
      return createLedgerClient(
        storage: sessionStorage,
        onSessionRejected: getIt<StreamController<UuidValue>>().add,
      );
    }, dispose: closeLedgerClient)
    ..registerSingletonAsync<SharedPreferences>(SharedPreferences.getInstance)
    ..registerLazySingleton<LocalPreferences>(
      () => LocalPreferences(preferences: getIt<SharedPreferences>()),
    );
}

void _settings() {
  getIt
    ..registerLazySingleton(() => SettingsProvider(getIt<Client>()))
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(getIt<SettingsProvider>()),
    )
    ..registerLazySingleton(
      () => GetUserSettingsUseCase(getIt<SettingsRepository>()),
    )
    ..registerLazySingleton(
      () => UpdateUserSettingsUseCase(getIt<SettingsRepository>()),
    );
}

void _authentication() {
  getIt
    ..registerLazySingleton(
      () => AuthProvider(
        client: getIt<Client>(),
        storage: getIt<LedgerSessionStorage>(),
        rejectedSessions: getIt<StreamController<UuidValue>>().stream,
      ),
      dispose: (provider) => provider.dispose(),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(getIt<AuthProvider>()),
    )
    ..registerLazySingleton(() => RestoreSession(getIt<AuthRepository>()))
    ..registerLazySingleton(() => InitializeUser(getIt<AuthRepository>()))
    ..registerLazySingleton(() => SignOut(getIt<AuthRepository>()))
    ..registerLazySingleton(() => SignIn(getIt<AuthRepository>()))
    ..registerLazySingleton(() => StartRegistration(getIt<AuthRepository>()))
    ..registerLazySingleton(() => VerifyRegistration(getIt<AuthRepository>()))
    ..registerLazySingleton(() => FinishRegistration(getIt<AuthRepository>()))
    ..registerLazySingleton(() => StartRecovery(getIt<AuthRepository>()))
    ..registerLazySingleton(() => VerifyRecovery(getIt<AuthRepository>()))
    ..registerLazySingleton(() => ResetPassword(getIt<AuthRepository>()))
    ..registerLazySingleton(
      () => AuthCubit(
        repository: getIt<AuthRepository>(),
        restoreSession: getIt<RestoreSession>(),
        initializeUser: getIt<InitializeUser>(),
        signOut: getIt<SignOut>(),
        getSettings: getIt<GetUserSettingsUseCase>(),
        updateSettings: getIt<UpdateUserSettingsUseCase>(),
      ),
      dispose: (cubit) => cubit.close(),
    )
    ..registerFactory(() => SignInCubit(getIt<SignIn>()))
    ..registerFactory(
      () => RegistrationCubit(
        getIt<StartRegistration>(),
        getIt<VerifyRegistration>(),
        getIt<FinishRegistration>(),
      ),
    )
    ..registerFactory(
      () => RecoveryCubit(
        getIt<StartRecovery>(),
        getIt<VerifyRecovery>(),
        getIt<ResetPassword>(),
      ),
    );
}

void _dashboard() {
  getIt
    ..registerLazySingleton(() => DashboardProvider(getIt<Client>()))
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(getIt<DashboardProvider>()),
    )
    ..registerLazySingleton(
      () => GetDashboardOverviewUseCase(getIt<DashboardRepository>()),
    )
    ..registerFactoryParam<DashboardCubit, UuidValue, void>(
      (owner, _) => DashboardCubit(
        getIt<GetDashboardOverviewUseCase>(),
        invalidations: getIt<FinancialDataInvalidationService>().changesFor(
          owner,
        ),
      ),
    );
}

void _accountManagement() {
  getIt
    ..registerLazySingleton(() => AccountProvider(getIt<Client>()))
    ..registerLazySingleton<AccountRepository>(
      () => AccountRepositoryImpl(getIt<AccountProvider>()),
    )
    ..registerLazySingleton(
      () => GetAccountsUseCase(getIt<AccountRepository>()),
    )
    ..registerLazySingleton(() => CategoryProvider(getIt<Client>()))
    ..registerLazySingleton<CategoryRepository>(
      () => CategoryRepositoryImpl(getIt<CategoryProvider>()),
    )
    ..registerLazySingleton(
      () => GetCategoriesUseCase(getIt<CategoryRepository>()),
    )
    ..registerLazySingleton(() => GetAccountUseCase(getIt<AccountRepository>()))
    ..registerLazySingleton(
      () => CreateAccountUseCase(getIt<AccountRepository>()),
    )
    ..registerLazySingleton(
      () => UpdateAccountUseCase(getIt<AccountRepository>()),
    )
    ..registerLazySingleton(
      () => ArchiveAccountUseCase(getIt<AccountRepository>()),
    )
    ..registerLazySingleton(
      () => RestoreAccountUseCase(getIt<AccountRepository>()),
    )
    ..registerLazySingleton(
      () => GetCategoryUseCase(getIt<CategoryRepository>()),
    )
    ..registerLazySingleton(
      () => CreateCategoryUseCase(getIt<CategoryRepository>()),
    )
    ..registerLazySingleton(
      () => UpdateCategoryUseCase(getIt<CategoryRepository>()),
    )
    ..registerLazySingleton(
      () => ArchiveCategoryUseCase(getIt<CategoryRepository>()),
    )
    ..registerLazySingleton(
      () => RestoreCategoryUseCase(getIt<CategoryRepository>()),
    )
    ..registerFactoryParam<AccountsCubit, UuidValue, void>(
      (owner, _) => AccountsCubit(
        getAccounts: getIt<GetAccountsUseCase>(),
        getTransactions: getIt<GetTransactionsUseCase>(),
        archive: getIt<ArchiveAccountUseCase>(),
        restore: getIt<RestoreAccountUseCase>(),
        onMutation: () => _notifyReferenceChange(owner),
        invalidations: getIt<FinancialDataInvalidationService>().changesFor(
          owner,
        ),
      ),
    )
    ..registerFactoryParam<AccountFormCubit, UuidValue, int?>(
      (owner, id) => AccountFormCubit(
        id: id,
        get: getIt<GetAccountUseCase>(),
        create: getIt<CreateAccountUseCase>(),
        update: getIt<UpdateAccountUseCase>(),
        onMutation: () => _notifyReferenceChange(owner),
      ),
    )
    ..registerFactoryParam<CategoriesCubit, UuidValue, void>(
      (owner, _) => CategoriesCubit(
        getCategories: getIt<GetCategoriesUseCase>(),
        archive: getIt<ArchiveCategoryUseCase>(),
        restore: getIt<RestoreCategoryUseCase>(),
        onMutation: () => _notifyReferenceChange(owner),
        invalidations: getIt<FinancialDataInvalidationService>()
            .referenceChangesFor(owner),
      ),
    )
    ..registerFactoryParam<CategoryFormCubit, UuidValue, int?>(
      (owner, id) => CategoryFormCubit(
        id: id,
        get: getIt<GetCategoryUseCase>(),
        create: getIt<CreateCategoryUseCase>(),
        update: getIt<UpdateCategoryUseCase>(),
        onMutation: () => _notifyReferenceChange(owner),
      ),
    );
}

void _notifyReferenceChange(UuidValue owner) =>
    getIt<FinancialDataInvalidationService>().notify(owner, references: true);

void _transactions() {
  getIt
    ..registerLazySingleton(
      () => GetTransactionReferencesUseCase(
        getIt<GetAccountsUseCase>(),
        getIt<GetCategoriesUseCase>(),
      ),
    )
    ..registerLazySingleton(() => TransactionProvider(getIt<Client>()))
    ..registerLazySingleton<TransactionRepository>(
      () => TransactionRepositoryImpl(getIt<TransactionProvider>()),
    )
    ..registerLazySingleton(
      () => GetTransactionsUseCase(getIt<TransactionRepository>()),
    )
    ..registerLazySingleton(
      () => GetTransactionUseCase(getIt<TransactionRepository>()),
    )
    ..registerLazySingleton(
      () => CreateTransactionUseCase(getIt<TransactionRepository>()),
    )
    ..registerLazySingleton(
      () => UpdateTransactionUseCase(getIt<TransactionRepository>()),
    )
    ..registerLazySingleton(
      () => DeleteTransactionUseCase(getIt<TransactionRepository>()),
    )
    ..registerFactoryParam<TransactionsCubit, UuidValue, void>(
      (owner, _) => TransactionsCubit(
        getIt<GetTransactionsUseCase>(),
        getIt<GetTransactionReferencesUseCase>(),
        referenceInvalidations: getIt<FinancialDataInvalidationService>()
            .referenceChangesFor(owner),
        invalidations: getIt<FinancialDataInvalidationService>().changesFor(
          owner,
        ),
      ),
    )
    ..registerFactoryParam<TransactionFormCubit, UuidValue, void>(
      (owner, _) => TransactionFormCubit(
        getTransaction: getIt<GetTransactionUseCase>(),
        getReferences: getIt<GetTransactionReferencesUseCase>(),
        create: getIt<CreateTransactionUseCase>(),
        update: getIt<UpdateTransactionUseCase>(),
        delete: getIt<DeleteTransactionUseCase>(),
        referenceInvalidations: getIt<FinancialDataInvalidationService>()
            .referenceChangesFor(owner),
        onMutation: () =>
            getIt<FinancialDataInvalidationService>().notify(owner),
      ),
    );
}

void _budgets() {
  getIt
    ..registerLazySingleton(() => BudgetProvider(getIt<Client>()))
    ..registerLazySingleton<BudgetRepository>(
      () => BudgetRepositoryImpl(getIt<BudgetProvider>()),
    )
    ..registerLazySingleton(
      () => GetBudgetOverviewUseCase(getIt<BudgetRepository>()),
    )
    ..registerLazySingleton(
      () => GetBudgetUseCase(getIt<BudgetRepository>()),
    )
    ..registerLazySingleton(
      () => CreateBudgetUseCase(getIt<BudgetRepository>()),
    )
    ..registerLazySingleton(
      () => UpdateBudgetUseCase(getIt<BudgetRepository>()),
    )
    ..registerLazySingleton(
      () => DeleteBudgetUseCase(getIt<BudgetRepository>()),
    )
    ..registerFactoryParam<BudgetsCubit, UuidValue, MonthPeriod?>(
      (owner, period) => BudgetsCubit(
        getOverview: getIt<GetBudgetOverviewUseCase>(),
        delete: getIt<DeleteBudgetUseCase>(),
        initialPeriod: period,
        invalidations: getIt<FinancialDataInvalidationService>().changesFor(
          owner,
        ),
        onMutation: () => getIt<FinancialDataInvalidationService>().notify(
          owner,
          budgetsOnly: true,
        ),
      ),
    )
    ..registerFactoryParam<
      BudgetFormCubit,
      UuidValue,
      ({int? id, MonthPeriod period})
    >(
      (owner, args) => BudgetFormCubit(
        id: args.id,
        period: args.period,
        get: getIt<GetBudgetUseCase>(),
        getOverview: getIt<GetBudgetOverviewUseCase>(),
        getCategories: getIt<GetCategoriesUseCase>(),
        create: getIt<CreateBudgetUseCase>(),
        update: getIt<UpdateBudgetUseCase>(),
        delete: getIt<DeleteBudgetUseCase>(),
        referenceInvalidations: getIt<FinancialDataInvalidationService>()
            .referenceChangesFor(owner),
        onMutation: () => getIt<FinancialDataInvalidationService>().notify(
          owner,
          budgetsOnly: true,
        ),
      ),
    );
}

void _analytics() {
  getIt
    ..registerLazySingleton(() => AnalyticsProvider(getIt<Client>()))
    ..registerLazySingleton<AnalyticsRepository>(
      () => AnalyticsRepositoryImpl(getIt<AnalyticsProvider>()),
    )
    ..registerLazySingleton(
      () => GetAnalyticsOverviewUseCase(getIt<AnalyticsRepository>()),
    )
    ..registerFactoryParam<AnalyticsCubit, UuidValue, void>(
      (owner, _) {
        final invalidation = getIt<FinancialDataInvalidationService>();
        return AnalyticsCubit(
          getIt<GetAnalyticsOverviewUseCase>(),
          getIt<GetAccountsUseCase>(),
          invalidations: invalidation.analyticsChangesFor(owner),
          referenceInvalidations: invalidation.referenceChangesFor(owner),
        );
      },
    );
}

void _navigation() {
  getIt
    ..registerLazySingleton<GoRouter>(
      () => createRouter(auth: getIt<AuthCubit>()),
      dispose: (router) => router.dispose(),
    )
    ..registerLazySingleton<NavigationService>(
      () => NavigationService(router: getIt<GoRouter>()),
    );
}
