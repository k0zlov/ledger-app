import 'package:go_router/go_router.dart';
import 'package:ledger/core/navigation/route_paths.dart';
import 'package:ledger/core/navigation/routes.dart';
import 'package:ledger/features/auth/view/auth_cubit.dart';
import 'package:ledger/features/auth/view/auth_state.dart';

GoRouter createRouter({AuthCubit? auth}) {
  // The Settings page can be pushed and also has a standalone deep link.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  String? intendedLocation;
  final protectedPaths = {
    const DashboardRoute().location,
    const TransactionsRoute().location,
    const AddTransactionRoute().location,
    const AnalyticsRoute().location,
    const ForecastRoute().location,
    const BudgetsRoute().location,
    const AddBudgetRoute().location,
    const AccountsRoute().location,
    const AddAccountRoute().location,
    const CategoriesRoute().location,
    const AddCategoryRoute().location,
    const SettingsRoute().location,
  };
  return GoRouter(
    routes: $appRoutes,
    initialLocation: const DashboardRoute().location,
    // An empty branch page cannot trap Tab before the shell receives focus.
    requestFocus: false,
    refreshListenable: auth?.routerRefresh,
    redirect: auth == null
        ? null
        : (context, state) {
            final path = state.uri.path;
            final authRoute = const {
              RoutePaths.signIn,
              RoutePaths.signUp,
              RoutePaths.forgotPassword,
            }.contains(path);
            final protected =
                protectedPaths.contains(path) ||
                const {
                  RoutePaths.editTransaction,
                  RoutePaths.editAccount,
                  RoutePaths.editCategory,
                  RoutePaths.editBudget,
                }.contains(state.fullPath);
            switch (auth.state) {
              case AuthReady():
                final destination = intendedLocation ?? RoutePaths.dashboard;
                intendedLocation = null;
                return authRoute || path == RoutePaths.bootstrap
                    ? destination
                    : null;
              case AuthSigningOut() ||
                  AuthUnavailable(retry: AuthRetry.signOut):
                intendedLocation = null;
                return path == RoutePaths.bootstrap
                    ? null
                    : RoutePaths.bootstrap;
              case AuthSignedOut():
                if (protected) intendedLocation = state.uri.toString();
                return authRoute ? null : RoutePaths.signIn;
              case AuthRestoring() || AuthPreparing() || AuthUnavailable():
                if (protected) intendedLocation = state.uri.toString();
                return path == RoutePaths.bootstrap
                    ? null
                    : RoutePaths.bootstrap;
            }
          },
  );
}
