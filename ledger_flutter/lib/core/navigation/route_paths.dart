abstract final class RoutePaths {
  static const bootstrap = '/';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const dashboard = '/dashboard';
  static const transactions = '/transactions';
  static const addTransaction = '/transactions/new';
  static const editTransaction = '/transactions/:id/edit';
  static const accounts = '/accounts';
  static const addAccount = '/accounts/new';
  static const editAccount = '/accounts/:id/edit';
  static const categories = '/categories';
  static const addCategory = '/categories/new';
  static const editCategory = '/categories/:id/edit';
  static const budgets = '/budgets';
  static const addBudget = '/budgets/new';
  static const editBudget = '/budgets/:id/edit';
  static const analytics = '/analytics';
  static const forecast = 'forecast'; // Relative to the Analytics branch.
  static const settings = '/settings';
}
