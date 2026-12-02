import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger/application.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/infrastructure/local_preferences.dart';
import 'package:ledger/core/navigation/animated_branch_container.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/financial_branch_activity.dart';
import 'package:ledger/core/navigation/navigation_service.dart';
import 'package:ledger/core/navigation/routes.dart';
import 'package:ledger/core/navigation/section_page.dart';
import 'package:ledger/di_container.dart';
import 'package:ledger/features/accounts/view/account_form_cubit.dart';
import 'package:ledger/features/accounts/view/account_form_screen.dart';
import 'package:ledger/features/accounts/view/accounts_cubit.dart';
import 'package:ledger/features/accounts/view/accounts_screen.dart';
import 'package:ledger/features/analytics/view/analytics_cubit.dart';
import 'package:ledger/features/analytics/view/analytics_screen.dart';
import 'package:ledger/features/analytics/view/analytics_state.dart';
import 'package:ledger/features/auth/view/auth_cubit.dart';
import 'package:ledger/features/auth/view/auth_form_cubits.dart';
import 'package:ledger/features/auth/view/auth_screens.dart';
import 'package:ledger/features/auth/view/auth_state.dart';
import 'package:ledger/features/budgets/view/budget_form_cubit.dart';
import 'package:ledger/features/budgets/view/budget_form_screen.dart';
import 'package:ledger/features/budgets/view/budgets_cubit.dart';
import 'package:ledger/features/budgets/view/budgets_screen.dart';
import 'package:ledger/features/categories/view/categories_cubit.dart';
import 'package:ledger/features/categories/view/categories_screen.dart';
import 'package:ledger/features/categories/view/category_form_cubit.dart';
import 'package:ledger/features/categories/view/category_form_screen.dart';
import 'package:ledger/features/dashboard/view/dashboard_cubit.dart';
import 'package:ledger/features/dashboard/view/dashboard_screen.dart';
import 'package:ledger/features/settings/view/settings_screen.dart';
import 'package:ledger/features/transactions/view/transaction_form_cubit.dart';
import 'package:ledger/features/transactions/view/transaction_form_screen.dart';
import 'package:ledger/features/transactions/view/transactions_cubit.dart';
import 'package:ledger/features/transactions/view/transactions_screen.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

abstract final class ScreenFactory {
  static Widget renderApplication() {
    final auth = getIt<AuthCubit>();
    final router = getIt<GoRouter>();
    final guestTheme = getIt<LocalPreferences>().themeMode;
    unawaited(auth.initialize());
    // The container owns the app-wide instance. Screen providers own their
    // individual form Cubits and dispose them when the route is removed.
    return BlocProvider.value(
      value: auth,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final preference = state is AuthReady
              ? state.user.settings.theme
              : guestTheme;
          final themeMode = switch (preference) {
            AppThemeMode.system => ThemeMode.system,
            AppThemeMode.light => ThemeMode.light,
            AppThemeMode.dark => ThemeMode.dark,
          };
          return Application(
            router: router,
            themeMode: themeMode,
            locale: state is AuthReady
                ? Locale(state.user.settings.locale)
                : null,
          );
        },
      ),
    );
  }

  static Widget renderBootstrapScreen() => const AuthBootstrapScreen();

  static Widget renderSignInScreen(BuildContext context) => BlocProvider(
    create: (_) => getIt<SignInCubit>(),
    child: SignInScreen(
      onSignUp: () => const SignUpRoute().go(context),
      onForgotPassword: () => const ForgotPasswordRoute().go(context),
    ),
  );

  static Widget renderRegistrationScreen(BuildContext context) => BlocProvider(
    create: (_) => getIt<RegistrationCubit>(),
    child: RegistrationScreen(onSignIn: () => const SignInRoute().go(context)),
  );

  static Widget renderRecoveryScreen(BuildContext context) => BlocProvider(
    create: (_) => getIt<RecoveryCubit>(),
    child: RecoveryScreen(onSignIn: () => const SignInRoute().go(context)),
  );

  static Widget renderBranchContainer(
    StatefulNavigationShell shell,
    List<Widget> branches,
  ) => Builder(
    builder: (context) {
      final settings = _settings(context);
      return AnimatedBranchContainer(
        index: shell.currentIndex,
        branches: [
          for (final (index, branch) in branches.indexed)
            // Keep the reporting Cubit scoped to the Analytics branch.
            if (index == AnalyticsBranch.index && settings != null)
              BlocProvider<AnalyticsCubit>(
                key: ValueKey(settings.authUserId),
                create: (_) =>
                    getIt<AnalyticsCubit>(param1: settings.authUserId),
                child: branch,
              )
            else
              branch,
        ],
      );
    },
  );

  static Widget renderPrimaryBranches(
    BuildContext context,
    StatefulNavigationShell navigationShell,
  ) => KeyedSubtree(
    key: LedgerShellLayout.primaryBranchesKeyOf(context),
    child: navigationShell,
  );

  static Widget renderApplicationShell(
    BuildContext context,
    Uri uri,
    Widget navigator,
  ) {
    final state = context.select<AuthCubit?, AuthState?>((auth) => auth?.state);
    if (state != null && state is! AuthReady) return const SizedBox.shrink();
    final user = state is AuthReady ? state.user.profile : null;
    final name = user?.fullName?.trim();
    final email = user?.email;
    return LedgerApplicationShell(
      uri: uri,
      navigator: navigator,
      onSettings: () => _openSettings(context),
      profileName: name == null || name.isEmpty ? email : name,
      profileEmail: email,
      profileInitials: _initials(name, email),
      onSignOut: user == null ? null : () => _signOut(context),
    );
  }

  static Widget renderDashboardScreen(BuildContext context) {
    final settings = _settings(context);
    // Also gates the branch while a session transition is being routed.
    if (settings == null) {
      return LedgerSectionPage(title: context.l10n.dashboard);
    }

    return BlocProvider<DashboardCubit>(
      key: ValueKey(settings.authUserId),
      lazy: false,
      create: (_) {
        final cubit = getIt<DashboardCubit>(param1: settings.authUserId);
        unawaited(cubit.initialize());
        return cubit;
      },
      child: Builder(
        builder: (context) => FinancialBranchActivity(
          onChanged: context.read<DashboardCubit>().setActive,
          child: DashboardScreen(
            settings: settings,
            onViewTransactions: (period) =>
                getIt<NavigationService>().goToTransactions(period: period),
            onAddTransaction: () => _addTransaction(context),
            onEditTransaction: (id) => _editTransaction(context, id),
            onViewBudgets: getIt<NavigationService>().goToBudgets,
            onEditBudget: (id) => _editBudget(context, id),
          ),
        ),
      ),
    );
  }

  static Widget renderTransactionsScreen(
    BuildContext context, {
    int? year,
    int? month,
    int? accountId,
    int? categoryId,
    int? handoff,
  }) {
    final settings = _settings(context);
    if (settings == null) {
      return LedgerSectionPage(title: context.l10n.transactions);
    }
    final period = _monthPeriod(year, month);
    return BlocProvider<TransactionsCubit>(
      key: ValueKey(settings.authUserId),
      lazy: false,
      create: (_) {
        final cubit = getIt<TransactionsCubit>(param1: settings.authUserId);
        unawaited(
          cubit.initialize(
            period: period,
            accountId: accountId,
            categoryId: categoryId,
          ),
        );
        return cubit;
      },
      child: Builder(
        builder: (context) => FinancialBranchActivity(
          onChanged: context.read<TransactionsCubit>().setActive,
          child: TransactionsScreen(
            settings: settings,
            period: period,
            accountId: accountId,
            categoryId: categoryId,
            handoff: handoff,
            onAdd: () => _addTransaction(context),
            onEdit: (id) => _editTransaction(context, id),
          ),
        ),
      ),
    );
  }

  static Widget renderTransactionForm(BuildContext context, {int? id}) {
    final settings = _settings(context);
    if (settings == null) return const SizedBox.shrink();
    return BlocProvider<TransactionFormCubit>(
      key: ValueKey((settings.authUserId, id)),
      lazy: false,
      create: (_) {
        final cubit = getIt<TransactionFormCubit>(param1: settings.authUserId);
        unawaited(cubit.initialize(id: id));
        return cubit;
      },
      child: TransactionFormScreen(
        settings: settings,
        editing: id != null,
        onClose: () =>
            _back(context, () => const TransactionsRoute().go(context)),
        onAccounts: () =>
            unawaited(const AddAccountRoute().push<void>(context)),
        onCategories: (type) =>
            unawaited(AddCategoryRoute(type: type).push<void>(context)),
      ),
    );
  }

  static UserSettings? _settings(BuildContext context) =>
      context.select<AuthCubit?, UserSettings?>((auth) {
        final state = auth?.state;
        return state is AuthReady ? state.user.settings : null;
      });

  static void _addTransaction(BuildContext context) =>
      unawaited(const AddTransactionRoute().push<void>(context));

  static void _editTransaction(BuildContext context, int id) =>
      unawaited(EditTransactionRoute(id: id).push<void>(context));

  static Widget renderAnalyticsScreen(
    BuildContext context, {
    required bool forecast,
  }) {
    final settings = _settings(context);
    final cubit = context.read<AnalyticsCubit?>();
    if (settings == null || cubit == null) {
      return LedgerSectionPage(
        title: context.l10n.analytics,
        body: forecast ? Text(context.l10n.forecastingIsUnavailable) : null,
      );
    }

    return FinancialBranchActivity(
      onChanged: (active) {
        if (active && forecast) cubit.selectTab(AnalyticsTab.forecast);
        cubit.setActive(active);
      },
      child: AnalyticsScreen(
        settings: settings,
        forecastLink: forecast,
        onLeaveForecastLink: forecast
            ? () => const AnalyticsRoute().go(context)
            : null,
        onCategory: getIt<NavigationService>().goToCategoryTransactions,
      ),
    );
  }

  static Widget renderBudgetsScreen(
    BuildContext context, {
    int? year,
    int? month,
    int? handoff,
  }) {
    final settings = _settings(context);
    if (settings == null) return LedgerSectionPage(title: context.l10n.budgets);
    final period = _monthPeriod(year, month);
    return BlocProvider<BudgetsCubit>(
      key: ValueKey(settings.authUserId),
      lazy: false,
      create: (_) {
        final cubit = getIt<BudgetsCubit>(
          param1: settings.authUserId,
          param2: period,
        );
        unawaited(cubit.initialize());
        return cubit;
      },
      child: Builder(
        builder: (context) => FinancialBranchActivity(
          onChanged: context.read<BudgetsCubit>().setActive,
          child: BudgetsScreen(
            settings: settings,
            period: period,
            handoff: handoff,
            onCreate: (period) => unawaited(
              AddBudgetRoute(
                year: period.year,
                month: period.month,
              ).push<void>(context),
            ),
            onEdit: (id) => _editBudget(context, id),
          ),
        ),
      ),
    );
  }

  static Widget renderBudgetForm(
    BuildContext context, {
    int? id,
    int? year,
    int? month,
  }) {
    final settings = _settings(context);
    if (settings == null) return const SizedBox.shrink();
    final period =
        _monthPeriod(year, month) ?? LedgerCalendar.monthOf(DateTime.now());
    return BlocProvider<BudgetFormCubit>(
      key: ValueKey((settings.authUserId, id, period.year, period.month)),
      lazy: false,
      create: (_) {
        final cubit = getIt<BudgetFormCubit>(
          param1: settings.authUserId,
          param2: (id: id, period: period),
        );
        unawaited(cubit.initialize());
        return cubit;
      },
      child: BudgetFormScreen(
        settings: settings,
        onClose: () => _back(
          context,
          () => BudgetsRoute(year: year, month: month).go(context),
        ),
        onCategories: () =>
            unawaited(const CategoriesRoute().push<void>(context)),
      ),
    );
  }

  static MonthPeriod? _monthPeriod(int? year, int? month) =>
      year != null &&
          year >= 1 &&
          year <= 9999 &&
          month != null &&
          month >= 1 &&
          month <= 12
      ? MonthPeriod(year: year, month: month)
      : null;

  static void _editBudget(BuildContext context, int id) =>
      unawaited(EditBudgetRoute(id: id).push<void>(context));

  static Widget renderAccountsScreen(BuildContext context) {
    final settings = _settings(context);
    if (settings == null) {
      return LedgerSectionPage(title: context.l10n.accounts);
    }
    return BlocProvider<AccountsCubit>(
      key: ValueKey(settings.authUserId),
      lazy: false,
      create: (_) {
        final cubit = getIt<AccountsCubit>(param1: settings.authUserId);
        unawaited(cubit.initialize());
        return cubit;
      },
      child: Builder(
        builder: (context) => FinancialBranchActivity(
          onChanged: context.read<AccountsCubit>().setActive,
          child: AccountsScreen(
            settings: settings,
            onCategories: () =>
                unawaited(const CategoriesRoute().push<void>(context)),
            onAdd: () => unawaited(const AddAccountRoute().push<void>(context)),
            onEdit: (id) =>
                unawaited(EditAccountRoute(id: id).push<void>(context)),
            onEditTransaction: (id) => _editTransaction(context, id),
            onViewTransactions:
                getIt<NavigationService>().goToAccountTransactions,
          ),
        ),
      ),
    );
  }

  static Widget renderAccountForm(BuildContext context, {int? id}) {
    final settings = _settings(context);
    if (settings == null) return const SizedBox.shrink();
    return BlocProvider<AccountFormCubit>(
      key: ValueKey((settings.authUserId, id)),
      lazy: false,
      create: (_) {
        final cubit = getIt<AccountFormCubit>(
          param1: settings.authUserId,
          param2: id,
        );
        unawaited(cubit.initialize());
        return cubit;
      },
      child: AccountFormScreen(
        settings: settings,
        onClose: () => _back(context, () => const AccountsRoute().go(context)),
      ),
    );
  }

  static Widget renderCategoriesScreen(BuildContext context) {
    final settings = _settings(context);
    if (settings == null) return const SizedBox.shrink();
    return BlocProvider<CategoriesCubit>(
      key: ValueKey(settings.authUserId),
      lazy: false,
      create: (_) {
        final cubit = getIt<CategoriesCubit>(param1: settings.authUserId);
        unawaited(cubit.initialize());
        return cubit;
      },
      child: CategoriesScreen(
        onBack: () => _back(context, () => const AccountsRoute().go(context)),
        onAdd: (type) =>
            unawaited(AddCategoryRoute(type: type).push<void>(context)),
        onEdit: (id) =>
            unawaited(EditCategoryRoute(id: id).push<void>(context)),
      ),
    );
  }

  static Widget renderCategoryForm(
    BuildContext context, {
    int? id,
    CategoryType initialType = CategoryType.expense,
  }) {
    final settings = _settings(context);
    if (settings == null) return const SizedBox.shrink();
    return BlocProvider<CategoryFormCubit>(
      key: ValueKey((settings.authUserId, id)),
      lazy: false,
      create: (_) {
        final cubit = getIt<CategoryFormCubit>(
          param1: settings.authUserId,
          param2: id,
        );
        unawaited(cubit.initialize());
        return cubit;
      },
      child: CategoryFormScreen(
        initialType: initialType,
        onClose: () =>
            _back(context, () => const CategoriesRoute().go(context)),
      ),
    );
  }

  static Widget renderSettingsScreen(BuildContext context) {
    final auth = context.watch<AuthCubit?>();
    void back() => _back(context, () => const AccountsRoute().go(context));
    final state = auth?.state;
    if (auth == null || state is! AuthReady) {
      return LedgerSectionPage(title: context.l10n.settings, onBack: back);
    }
    return SettingsScreen(
      settings: state.user.settings,
      saving: state.savingSettings,
      failure: state.settingsFailure,
      onUpdate: (request) => unawaited(auth.updateSettings(request)),
      onReload: () => unawaited(auth.refreshSettings()),
      onBack: back,
      onCategories: () =>
          unawaited(const CategoriesRoute().push<void>(context)),
      onSignOut: () => _signOut(context),
    );
  }

  static String? _initials(String? name, String? email) {
    final words = name?.split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    if (words != null && words.isNotEmpty) {
      final first = words.first.characters.first;
      final last = words.length == 1 ? '' : words.last.characters.first;
      return '$first$last'.toUpperCase();
    }
    return email?.characters.firstOrNull?.toUpperCase();
  }

  static void _signOut(BuildContext context) {
    unawaited(context.read<AuthCubit>().signOut());
  }

  static void _openSettings(BuildContext context) {
    const settings = SettingsRoute();
    if (GoRouter.of(context).state.uri.path != settings.location) {
      unawaited(settings.push<void>(context));
    }
  }

  static void _back(BuildContext context, VoidCallback fallback) {
    if (context.canPop()) {
      context.pop();
    } else {
      fallback();
    }
  }
}
