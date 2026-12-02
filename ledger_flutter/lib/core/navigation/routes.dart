import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger/core/navigation/route_paths.dart';
import 'package:ledger/core/navigation/screen_factory.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';

part 'routes.g.dart';

@TypedGoRoute<BootstrapRoute>(path: RoutePaths.bootstrap)
class BootstrapRoute extends GoRouteData with $BootstrapRoute {
  const BootstrapRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderBootstrapScreen();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(key: state.pageKey, child: build(context, state));
}

@TypedGoRoute<SignInRoute>(path: RoutePaths.signIn)
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderSignInScreen(context);
}

@TypedGoRoute<SignUpRoute>(path: RoutePaths.signUp)
class SignUpRoute extends GoRouteData with $SignUpRoute {
  const SignUpRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderRegistrationScreen(context);
}

@TypedGoRoute<ForgotPasswordRoute>(path: RoutePaths.forgotPassword)
class ForgotPasswordRoute extends GoRouteData with $ForgotPasswordRoute {
  const ForgotPasswordRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderRecoveryScreen(context);
}

@TypedShellRoute<LedgerChromeRoute>(
  routes: [
    TypedStatefulShellRoute<ApplicationShellRoute>(
      branches: [
        TypedStatefulShellBranch<DashboardBranch>(
          routes: [TypedGoRoute<DashboardRoute>(path: RoutePaths.dashboard)],
        ),
        TypedStatefulShellBranch<TransactionsBranch>(
          routes: [
            TypedGoRoute<TransactionsRoute>(path: RoutePaths.transactions),
          ],
        ),
        TypedStatefulShellBranch<AnalyticsBranch>(
          routes: [
            TypedGoRoute<AnalyticsRoute>(
              path: RoutePaths.analytics,
              routes: [TypedGoRoute<ForecastRoute>(path: RoutePaths.forecast)],
            ),
          ],
        ),
        TypedStatefulShellBranch<BudgetsBranch>(
          routes: [TypedGoRoute<BudgetsRoute>(path: RoutePaths.budgets)],
        ),
        TypedStatefulShellBranch<AccountsBranch>(
          routes: [TypedGoRoute<AccountsRoute>(path: RoutePaths.accounts)],
        ),
      ],
    ),
    TypedGoRoute<SettingsRoute>(path: RoutePaths.settings),
  ],
)
class LedgerChromeRoute extends ShellRouteData {
  const LedgerChromeRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      ScreenFactory.renderApplicationShell(context, state.uri, navigator);
}

class ApplicationShellRoute extends StatefulShellRouteData {
  const ApplicationShellRoute();

  static Widget $navigatorContainerBuilder(
    BuildContext context,
    StatefulNavigationShell navigationShell,
    List<Widget> children,
  ) => ScreenFactory.renderBranchContainer(navigationShell, children);

  @override
  Page<void> pageBuilder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => _BranchPage(
    key: state.pageKey,
    child: ScreenFactory.renderPrimaryBranches(context, navigationShell),
  );
}

class DashboardBranch extends StatefulShellBranchData {
  const DashboardBranch();
}

class TransactionsBranch extends StatefulShellBranchData {
  const TransactionsBranch();
}

class AnalyticsBranch extends StatefulShellBranchData {
  const AnalyticsBranch();

  static const index = 2;
}

class BudgetsBranch extends StatefulShellBranchData {
  const BudgetsBranch();
}

class AccountsBranch extends StatefulShellBranchData {
  const AccountsBranch();
}

class DashboardRoute extends _BranchRoute with $DashboardRoute {
  const DashboardRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderDashboardScreen(context);
}

class TransactionsRoute extends _BranchRoute with $TransactionsRoute {
  const TransactionsRoute({
    this.year,
    this.month,
    this.accountId,
    this.categoryId,
    this.handoff,
  });

  final int? year;
  final int? month;
  final int? accountId;
  final int? categoryId;
  final int? handoff;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderTransactionsScreen(
        context,
        year: year,
        month: month,
        accountId: accountId,
        categoryId: categoryId,
        handoff: handoff,
      );
}

@TypedGoRoute<AddTransactionRoute>(path: RoutePaths.addTransaction)
class AddTransactionRoute extends _LedgerFormRoute with $AddTransactionRoute {
  const AddTransactionRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderTransactionForm(context);
}

@TypedGoRoute<EditTransactionRoute>(path: RoutePaths.editTransaction)
class EditTransactionRoute extends _LedgerFormRoute with $EditTransactionRoute {
  const EditTransactionRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderTransactionForm(context, id: id);
}

abstract class _LedgerFormRoute extends GoRouteData {
  const _LedgerFormRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      CustomTransitionPage(
        key: state.pageKey,
        opaque: false,
        barrierColor: context.ledgerTheme.colors.scrim,
        barrierLabel: context.l10n.form,
        transitionDuration: ledgerAnimationDuration(context),
        child: build(context, state),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}

@TypedGoRoute<AddAccountRoute>(path: RoutePaths.addAccount)
class AddAccountRoute extends _LedgerFormRoute with $AddAccountRoute {
  const AddAccountRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderAccountForm(context);
}

@TypedGoRoute<EditAccountRoute>(path: RoutePaths.editAccount)
class EditAccountRoute extends _LedgerFormRoute with $EditAccountRoute {
  const EditAccountRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderAccountForm(context, id: id);
}

@TypedGoRoute<CategoriesRoute>(path: RoutePaths.categories)
class CategoriesRoute extends GoRouteData with $CategoriesRoute {
  const CategoriesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderCategoriesScreen(context);
}

@TypedGoRoute<AddCategoryRoute>(path: RoutePaths.addCategory)
class AddCategoryRoute extends _LedgerFormRoute with $AddCategoryRoute {
  const AddCategoryRoute({this.type = CategoryType.expense});

  final CategoryType type;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderCategoryForm(context, initialType: type);
}

@TypedGoRoute<EditCategoryRoute>(path: RoutePaths.editCategory)
class EditCategoryRoute extends _LedgerFormRoute with $EditCategoryRoute {
  const EditCategoryRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderCategoryForm(context, id: id);
}

class AnalyticsRoute extends _BranchRoute with $AnalyticsRoute {
  const AnalyticsRoute({this.forecast = false});

  final bool forecast;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderAnalyticsScreen(context, forecast: forecast);
}

class ForecastRoute extends GoRouteData with $ForecastRoute {
  const ForecastRoute();

  @override
  String redirect(BuildContext context, GoRouterState state) =>
      const AnalyticsRoute(forecast: true).location;
}

class BudgetsRoute extends _BranchRoute with $BudgetsRoute {
  const BudgetsRoute({this.year, this.month, this.handoff});

  final int? year;
  final int? month;
  final int? handoff;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderBudgetsScreen(
        context,
        year: year,
        month: month,
        handoff: handoff,
      );
}

@TypedGoRoute<AddBudgetRoute>(path: RoutePaths.addBudget)
class AddBudgetRoute extends _LedgerFormRoute with $AddBudgetRoute {
  const AddBudgetRoute({this.year, this.month});

  final int? year;
  final int? month;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderBudgetForm(context, year: year, month: month);
}

@TypedGoRoute<EditBudgetRoute>(path: RoutePaths.editBudget)
class EditBudgetRoute extends _LedgerFormRoute with $EditBudgetRoute {
  const EditBudgetRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderBudgetForm(context, id: id);
}

class AccountsRoute extends _BranchRoute with $AccountsRoute {
  const AccountsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderAccountsScreen(context);
}

class SettingsRoute extends _BranchRoute with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ScreenFactory.renderSettingsScreen(context);
}

abstract class _BranchRoute extends GoRouteData {
  const _BranchRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      _BranchPage(
        key: state.pageKey,
        name: state.name ?? state.path,
        restorationId: state.pageKey.value,
        child: build(context, state),
      );
}

class _BranchPage extends Page<void> {
  const _BranchPage({
    required this.child,
    super.key,
    super.name,
    super.restorationId,
  });

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _BranchPageRoute(this);
}

class _BranchPageRoute extends PageRoute<void> {
  _BranchPageRoute(_BranchPage page)
    : super(
        settings: page,
        // A tab press at the edge of a branch can reach the shell navigation.
        traversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
      );

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  // The shell owns the primary push. Settings opens and closes on its own
  // route without painting over that push or animating a second page surface.
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => (settings as _BranchPage).child;
}
