// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $bootstrapRoute,
  $signInRoute,
  $signUpRoute,
  $forgotPasswordRoute,
  $ledgerChromeRoute,
  $addTransactionRoute,
  $editTransactionRoute,
  $addAccountRoute,
  $editAccountRoute,
  $categoriesRoute,
  $addCategoryRoute,
  $editCategoryRoute,
  $addBudgetRoute,
  $editBudgetRoute,
];

RouteBase get $bootstrapRoute => GoRouteData.$route(
  path: '/',
  hasOverriddenOnExit: false,
  factory: $BootstrapRoute._fromState,
);

mixin $BootstrapRoute on GoRouteData {
  static BootstrapRoute _fromState(GoRouterState state) =>
      const BootstrapRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $signInRoute => GoRouteData.$route(
  path: '/sign-in',
  hasOverriddenOnExit: false,
  factory: $SignInRoute._fromState,
);

mixin $SignInRoute on GoRouteData {
  static SignInRoute _fromState(GoRouterState state) => const SignInRoute();

  @override
  String get location => GoRouteData.$location('/sign-in');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $signUpRoute => GoRouteData.$route(
  path: '/sign-up',
  hasOverriddenOnExit: false,
  factory: $SignUpRoute._fromState,
);

mixin $SignUpRoute on GoRouteData {
  static SignUpRoute _fromState(GoRouterState state) => const SignUpRoute();

  @override
  String get location => GoRouteData.$location('/sign-up');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $forgotPasswordRoute => GoRouteData.$route(
  path: '/forgot-password',
  hasOverriddenOnExit: false,
  factory: $ForgotPasswordRoute._fromState,
);

mixin $ForgotPasswordRoute on GoRouteData {
  static ForgotPasswordRoute _fromState(GoRouterState state) =>
      const ForgotPasswordRoute();

  @override
  String get location => GoRouteData.$location('/forgot-password');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $ledgerChromeRoute => ShellRouteData.$route(
  factory: $LedgerChromeRouteExtension._fromState,
  routes: [
    StatefulShellRouteData.$route(
      navigatorContainerBuilder:
          ApplicationShellRoute.$navigatorContainerBuilder,
      factory: $ApplicationShellRouteExtension._fromState,
      branches: [
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/dashboard',
              hasOverriddenOnExit: false,
              factory: $DashboardRoute._fromState,
            ),
          ],
        ),
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/transactions',
              hasOverriddenOnExit: false,
              factory: $TransactionsRoute._fromState,
            ),
          ],
        ),
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/analytics',
              hasOverriddenOnExit: false,
              factory: $AnalyticsRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'forecast',
                  hasOverriddenOnExit: false,
                  factory: $ForecastRoute._fromState,
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/budgets',
              hasOverriddenOnExit: false,
              factory: $BudgetsRoute._fromState,
            ),
          ],
        ),
        StatefulShellBranchData.$branch(
          routes: [
            GoRouteData.$route(
              path: '/accounts',
              hasOverriddenOnExit: false,
              factory: $AccountsRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    GoRouteData.$route(
      path: '/settings',
      hasOverriddenOnExit: false,
      factory: $SettingsRoute._fromState,
    ),
  ],
);

extension $LedgerChromeRouteExtension on LedgerChromeRoute {
  static LedgerChromeRoute _fromState(GoRouterState state) =>
      const LedgerChromeRoute();
}

extension $ApplicationShellRouteExtension on ApplicationShellRoute {
  static ApplicationShellRoute _fromState(GoRouterState state) =>
      const ApplicationShellRoute();
}

mixin $DashboardRoute on GoRouteData {
  static DashboardRoute _fromState(GoRouterState state) =>
      const DashboardRoute();

  @override
  String get location => GoRouteData.$location('/dashboard');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $TransactionsRoute on GoRouteData {
  static TransactionsRoute _fromState(GoRouterState state) => TransactionsRoute(
    year: _$convertMapValue('year', state.uri.queryParameters, int.tryParse),
    month: _$convertMapValue('month', state.uri.queryParameters, int.tryParse),
    accountId: _$convertMapValue(
      'account-id',
      state.uri.queryParameters,
      int.tryParse,
    ),
    categoryId: _$convertMapValue(
      'category-id',
      state.uri.queryParameters,
      int.tryParse,
    ),
    handoff: _$convertMapValue(
      'handoff',
      state.uri.queryParameters,
      int.tryParse,
    ),
  );

  TransactionsRoute get _self => this as TransactionsRoute;

  @override
  String get location => GoRouteData.$location(
    '/transactions',
    queryParams: {
      if (_self.year != null) 'year': _self.year!.toString(),
      if (_self.month != null) 'month': _self.month!.toString(),
      if (_self.accountId != null) 'account-id': _self.accountId!.toString(),
      if (_self.categoryId != null) 'category-id': _self.categoryId!.toString(),
      if (_self.handoff != null) 'handoff': _self.handoff!.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AnalyticsRoute on GoRouteData {
  static AnalyticsRoute _fromState(GoRouterState state) => AnalyticsRoute(
    forecast:
        _$convertMapValue(
          'forecast',
          state.uri.queryParameters,
          _$boolConverter,
        ) ??
        false,
  );

  AnalyticsRoute get _self => this as AnalyticsRoute;

  @override
  String get location => GoRouteData.$location(
    '/analytics',
    queryParams: {
      if (_self.forecast != false) 'forecast': _self.forecast.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ForecastRoute on GoRouteData {
  static ForecastRoute _fromState(GoRouterState state) => const ForecastRoute();

  @override
  String get location => GoRouteData.$location('/analytics/forecast');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BudgetsRoute on GoRouteData {
  static BudgetsRoute _fromState(GoRouterState state) => BudgetsRoute(
    year: _$convertMapValue('year', state.uri.queryParameters, int.tryParse),
    month: _$convertMapValue('month', state.uri.queryParameters, int.tryParse),
    handoff: _$convertMapValue(
      'handoff',
      state.uri.queryParameters,
      int.tryParse,
    ),
  );

  BudgetsRoute get _self => this as BudgetsRoute;

  @override
  String get location => GoRouteData.$location(
    '/budgets',
    queryParams: {
      if (_self.year != null) 'year': _self.year!.toString(),
      if (_self.month != null) 'month': _self.month!.toString(),
      if (_self.handoff != null) 'handoff': _self.handoff!.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AccountsRoute on GoRouteData {
  static AccountsRoute _fromState(GoRouterState state) => const AccountsRoute();

  @override
  String get location => GoRouteData.$location('/accounts');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
}

bool _$boolConverter(String value) {
  switch (value) {
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      throw UnsupportedError('Cannot convert "$value" into a bool.');
  }
}

RouteBase get $addTransactionRoute => GoRouteData.$route(
  path: '/transactions/new',
  hasOverriddenOnExit: false,
  factory: $AddTransactionRoute._fromState,
);

mixin $AddTransactionRoute on GoRouteData {
  static AddTransactionRoute _fromState(GoRouterState state) =>
      const AddTransactionRoute();

  @override
  String get location => GoRouteData.$location('/transactions/new');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $editTransactionRoute => GoRouteData.$route(
  path: '/transactions/:id/edit',
  hasOverriddenOnExit: false,
  factory: $EditTransactionRoute._fromState,
);

mixin $EditTransactionRoute on GoRouteData {
  static EditTransactionRoute _fromState(GoRouterState state) =>
      EditTransactionRoute(id: int.parse(state.pathParameters['id']!));

  EditTransactionRoute get _self => this as EditTransactionRoute;

  @override
  String get location => GoRouteData.$location(
    '/transactions/${Uri.encodeComponent(_self.id.toString())}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $addAccountRoute => GoRouteData.$route(
  path: '/accounts/new',
  hasOverriddenOnExit: false,
  factory: $AddAccountRoute._fromState,
);

mixin $AddAccountRoute on GoRouteData {
  static AddAccountRoute _fromState(GoRouterState state) =>
      const AddAccountRoute();

  @override
  String get location => GoRouteData.$location('/accounts/new');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $editAccountRoute => GoRouteData.$route(
  path: '/accounts/:id/edit',
  hasOverriddenOnExit: false,
  factory: $EditAccountRoute._fromState,
);

mixin $EditAccountRoute on GoRouteData {
  static EditAccountRoute _fromState(GoRouterState state) =>
      EditAccountRoute(id: int.parse(state.pathParameters['id']!));

  EditAccountRoute get _self => this as EditAccountRoute;

  @override
  String get location => GoRouteData.$location(
    '/accounts/${Uri.encodeComponent(_self.id.toString())}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $categoriesRoute => GoRouteData.$route(
  path: '/categories',
  hasOverriddenOnExit: false,
  factory: $CategoriesRoute._fromState,
);

mixin $CategoriesRoute on GoRouteData {
  static CategoriesRoute _fromState(GoRouterState state) =>
      const CategoriesRoute();

  @override
  String get location => GoRouteData.$location('/categories');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $addCategoryRoute => GoRouteData.$route(
  path: '/categories/new',
  hasOverriddenOnExit: false,
  factory: $AddCategoryRoute._fromState,
);

mixin $AddCategoryRoute on GoRouteData {
  static AddCategoryRoute _fromState(GoRouterState state) => AddCategoryRoute(
    type:
        _$convertMapValue(
          'type',
          state.uri.queryParameters,
          _$CategoryTypeEnumMap._$fromName,
        ) ??
        CategoryType.expense,
  );

  AddCategoryRoute get _self => this as AddCategoryRoute;

  @override
  String get location => GoRouteData.$location(
    '/categories/new',
    queryParams: {
      if (_self.type != CategoryType.expense)
        'type': _$CategoryTypeEnumMap[_self.type],
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

const _$CategoryTypeEnumMap = {
  CategoryType.income: 'income',
  CategoryType.expense: 'expense',
};

extension<T extends Enum> on Map<T, String> {
  T? _$fromName(String? value) =>
      entries.where((element) => element.value == value).firstOrNull?.key;
}

RouteBase get $editCategoryRoute => GoRouteData.$route(
  path: '/categories/:id/edit',
  hasOverriddenOnExit: false,
  factory: $EditCategoryRoute._fromState,
);

mixin $EditCategoryRoute on GoRouteData {
  static EditCategoryRoute _fromState(GoRouterState state) =>
      EditCategoryRoute(id: int.parse(state.pathParameters['id']!));

  EditCategoryRoute get _self => this as EditCategoryRoute;

  @override
  String get location => GoRouteData.$location(
    '/categories/${Uri.encodeComponent(_self.id.toString())}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $addBudgetRoute => GoRouteData.$route(
  path: '/budgets/new',
  hasOverriddenOnExit: false,
  factory: $AddBudgetRoute._fromState,
);

mixin $AddBudgetRoute on GoRouteData {
  static AddBudgetRoute _fromState(GoRouterState state) => AddBudgetRoute(
    year: _$convertMapValue('year', state.uri.queryParameters, int.tryParse),
    month: _$convertMapValue('month', state.uri.queryParameters, int.tryParse),
  );

  AddBudgetRoute get _self => this as AddBudgetRoute;

  @override
  String get location => GoRouteData.$location(
    '/budgets/new',
    queryParams: {
      if (_self.year != null) 'year': _self.year!.toString(),
      if (_self.month != null) 'month': _self.month!.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $editBudgetRoute => GoRouteData.$route(
  path: '/budgets/:id/edit',
  hasOverriddenOnExit: false,
  factory: $EditBudgetRoute._fromState,
);

mixin $EditBudgetRoute on GoRouteData {
  static EditBudgetRoute _fromState(GoRouterState state) =>
      EditBudgetRoute(id: int.parse(state.pathParameters['id']!));

  EditBudgetRoute get _self => this as EditBudgetRoute;

  @override
  String get location => GoRouteData.$location(
    '/budgets/${Uri.encodeComponent(_self.id.toString())}/edit',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
