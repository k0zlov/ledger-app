import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('uk'),
  ];

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @manageYourPreferences.
  ///
  /// In en, this message translates to:
  /// **'Manage your preferences'**
  String get manageYourPreferences;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get defaultCurrency;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get dateFormat;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @colorTheme.
  ///
  /// In en, this message translates to:
  /// **'Color theme'**
  String get colorTheme;

  /// No description provided for @chooseHowLedgerAppears.
  ///
  /// In en, this message translates to:
  /// **'Choose how Ledger appears.'**
  String get chooseHowLedgerAppears;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @budgetLimitAlerts.
  ///
  /// In en, this message translates to:
  /// **'Budget Limit Alerts'**
  String get budgetLimitAlerts;

  /// No description provided for @monthlyReports.
  ///
  /// In en, this message translates to:
  /// **'Monthly Reports'**
  String get monthlyReports;

  /// No description provided for @forecastUpdates.
  ///
  /// In en, this message translates to:
  /// **'Forecast Updates'**
  String get forecastUpdates;

  /// No description provided for @notificationDeliveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'These preferences are saved. Notification delivery is unavailable.'**
  String get notificationDeliveryUnavailable;

  /// No description provided for @budgetAlertHelp.
  ///
  /// In en, this message translates to:
  /// **'Get notified when spending nears a budget limit.'**
  String get budgetAlertHelp;

  /// No description provided for @monthlyReportHelp.
  ///
  /// In en, this message translates to:
  /// **'Receive a summary of your monthly activity.'**
  String get monthlyReportHelp;

  /// No description provided for @dataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data & Privacy'**
  String get dataPrivacy;

  /// No description provided for @exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get exportTransactions;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @privacyInformation.
  ///
  /// In en, this message translates to:
  /// **'Privacy Information'**
  String get privacyInformation;

  /// No description provided for @privacyDetails.
  ///
  /// In en, this message translates to:
  /// **'Ledger stores your financial records and preferences on the server. Access to your records requires an authenticated session. Signing out clears the active session on this device.'**
  String get privacyDetails;

  /// No description provided for @applicationInformation.
  ///
  /// In en, this message translates to:
  /// **'Application information'**
  String get applicationInformation;

  /// No description provided for @accountManagement.
  ///
  /// In en, this message translates to:
  /// **'Account Management'**
  String get accountManagement;

  /// No description provided for @manageYourLedgerAccount.
  ///
  /// In en, this message translates to:
  /// **'Manage your Ledger account.'**
  String get manageYourLedgerAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @savingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Saving preferences'**
  String get savingPreferences;

  /// No description provided for @couldNotSavePreferences.
  ///
  /// In en, this message translates to:
  /// **'Could not save preferences'**
  String get couldNotSavePreferences;

  /// No description provided for @reloadPreferences.
  ///
  /// In en, this message translates to:
  /// **'Reload Preferences'**
  String get reloadPreferences;

  /// No description provided for @chooseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Choose Currency'**
  String get chooseCurrency;

  /// No description provided for @searchCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Search currencies'**
  String get searchCurrencies;

  /// No description provided for @codeNameOrSymbol.
  ///
  /// In en, this message translates to:
  /// **'Code, name, or symbol'**
  String get codeNameOrSymbol;

  /// No description provided for @noMatchingCurrencies.
  ///
  /// In en, this message translates to:
  /// **'No matching currencies'**
  String get noMatchingCurrencies;

  /// No description provided for @currencyDisplayHelp.
  ///
  /// In en, this message translates to:
  /// **'Changes the display currency. Stored amounts stay the same.'**
  String get currencyDisplayHelp;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgets;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @primaryNavigation.
  ///
  /// In en, this message translates to:
  /// **'Primary navigation'**
  String get primaryNavigation;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @form.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get form;

  /// No description provided for @categoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get categoryBreakdown;

  /// No description provided for @noCategorySpending.
  ///
  /// In en, this message translates to:
  /// **'No category spending'**
  String get noCategorySpending;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncome;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @netCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Cash Flow'**
  String get netCashFlow;

  /// No description provided for @incomeMinusExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income minus expenses'**
  String get incomeMinusExpenses;

  /// No description provided for @savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get savingsRate;

  /// No description provided for @netCashFlowIncome.
  ///
  /// In en, this message translates to:
  /// **'Net cash flow / income'**
  String get netCashFlowIncome;

  /// No description provided for @incomeVsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income vs Expenses'**
  String get incomeVsExpenses;

  /// No description provided for @incomeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income & expenses'**
  String get incomeExpenses;

  /// No description provided for @noCashFlowHistory.
  ///
  /// In en, this message translates to:
  /// **'No cash flow history'**
  String get noCashFlowHistory;

  /// No description provided for @spendingTrend.
  ///
  /// In en, this message translates to:
  /// **'Spending Trend'**
  String get spendingTrend;

  /// No description provided for @noSpendingHistory.
  ///
  /// In en, this message translates to:
  /// **'No spending history'**
  String get noSpendingHistory;

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by Category'**
  String get spendingByCategory;

  /// No description provided for @expenseDistribution.
  ///
  /// In en, this message translates to:
  /// **'Expense Distribution'**
  String get expenseDistribution;

  /// No description provided for @noExpensesForTheseFilters.
  ///
  /// In en, this message translates to:
  /// **'No expenses for these filters'**
  String get noExpensesForTheseFilters;

  /// No description provided for @understandYourFinancialTrends.
  ///
  /// In en, this message translates to:
  /// **'Understand your financial trends'**
  String get understandYourFinancialTrends;

  /// No description provided for @analyticsAccountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The selected account is unavailable. Showing all accounts.'**
  String get analyticsAccountUnavailable;

  /// No description provided for @couldNotLoadAccountFilters.
  ///
  /// In en, this message translates to:
  /// **'Could not load account filters'**
  String get couldNotLoadAccountFilters;

  /// No description provided for @retryAccounts.
  ///
  /// In en, this message translates to:
  /// **'Retry Accounts'**
  String get retryAccounts;

  /// No description provided for @refreshingAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Refreshing analytics'**
  String get refreshingAnalytics;

  /// No description provided for @couldNotLoadAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Could not load analytics'**
  String get couldNotLoadAnalytics;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @loadingAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Loading analytics'**
  String get loadingAnalytics;

  /// No description provided for @reportingMonth.
  ///
  /// In en, this message translates to:
  /// **'Reporting month'**
  String get reportingMonth;

  /// No description provided for @reportingMonthHeading.
  ///
  /// In en, this message translates to:
  /// **'Reporting Month'**
  String get reportingMonthHeading;

  /// No description provided for @allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All Accounts'**
  String get allAccounts;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @forecast.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get forecast;

  /// No description provided for @expenseForecast.
  ///
  /// In en, this message translates to:
  /// **'Expense Forecast'**
  String get expenseForecast;

  /// No description provided for @forecastingIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Forecasting is unavailable'**
  String get forecastingIsUnavailable;

  /// No description provided for @forecastHistoricalHelp.
  ///
  /// In en, this message translates to:
  /// **'Review historical income and spending in Overview or Categories.'**
  String get forecastHistoricalHelp;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategory;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @categoryType.
  ///
  /// In en, this message translates to:
  /// **'Category type'**
  String get categoryType;

  /// No description provided for @existingTransactionsAndBudgetsWillKeepThisCategory.
  ///
  /// In en, this message translates to:
  /// **'Existing transactions and budgets will keep this category.'**
  String get existingTransactionsAndBudgetsWillKeepThisCategory;

  /// No description provided for @couldNotArchiveCategory.
  ///
  /// In en, this message translates to:
  /// **'Could not archive category'**
  String get couldNotArchiveCategory;

  /// No description provided for @couldNotRestoreCategory.
  ///
  /// In en, this message translates to:
  /// **'Could not restore category'**
  String get couldNotRestoreCategory;

  /// No description provided for @couldNotLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Could not load categories'**
  String get couldNotLoadCategories;

  /// No description provided for @loadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Loading categories'**
  String get loadingCategories;

  /// No description provided for @refreshingCategories.
  ///
  /// In en, this message translates to:
  /// **'Refreshing categories'**
  String get refreshingCategories;

  /// No description provided for @activeCategories.
  ///
  /// In en, this message translates to:
  /// **'Active Categories'**
  String get activeCategories;

  /// No description provided for @noActiveCategories.
  ///
  /// In en, this message translates to:
  /// **'No active categories'**
  String get noActiveCategories;

  /// No description provided for @archivedCategories.
  ///
  /// In en, this message translates to:
  /// **'Archived Categories'**
  String get archivedCategories;

  /// No description provided for @noArchivedCategories.
  ///
  /// In en, this message translates to:
  /// **'No archived categories'**
  String get noArchivedCategories;

  /// No description provided for @restoreCategory.
  ///
  /// In en, this message translates to:
  /// **'Restore Category'**
  String get restoreCategory;

  /// No description provided for @archiveCategory.
  ///
  /// In en, this message translates to:
  /// **'Archive Category'**
  String get archiveCategory;

  /// No description provided for @restoreThisCategoryBeforeEditingIt.
  ///
  /// In en, this message translates to:
  /// **'Restore this category before editing it.'**
  String get restoreThisCategoryBeforeEditingIt;

  /// No description provided for @couldNotDeleteBudget.
  ///
  /// In en, this message translates to:
  /// **'Could not delete budget'**
  String get couldNotDeleteBudget;

  /// No description provided for @updatingBudgets.
  ///
  /// In en, this message translates to:
  /// **'Updating budgets'**
  String get updatingBudgets;

  /// No description provided for @couldNotLoadBudgets.
  ///
  /// In en, this message translates to:
  /// **'Could not load budgets'**
  String get couldNotLoadBudgets;

  /// No description provided for @loadingBudgets.
  ///
  /// In en, this message translates to:
  /// **'Loading budgets'**
  String get loadingBudgets;

  /// No description provided for @categoryBudgets.
  ///
  /// In en, this message translates to:
  /// **'Category Budgets'**
  String get categoryBudgets;

  /// No description provided for @noBudgetsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No budgets this month'**
  String get noBudgetsThisMonth;

  /// No description provided for @unbudgetedSpendingHelp.
  ///
  /// In en, this message translates to:
  /// **'This month has expenses. Budget usage counts spending in categories with a budget.'**
  String get unbudgetedSpendingHelp;

  /// No description provided for @createBudget.
  ///
  /// In en, this message translates to:
  /// **'Create Budget'**
  String get createBudget;

  /// No description provided for @trackYourSpendingLimits.
  ///
  /// In en, this message translates to:
  /// **'Track your spending limits'**
  String get trackYourSpendingLimits;

  /// No description provided for @totalBudget.
  ///
  /// In en, this message translates to:
  /// **'Total Budget'**
  String get totalBudget;

  /// No description provided for @totalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total Spent'**
  String get totalSpent;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @budgetUsage.
  ///
  /// In en, this message translates to:
  /// **'Budget Usage'**
  String get budgetUsage;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get editBudget;

  /// No description provided for @deleteBudget.
  ///
  /// In en, this message translates to:
  /// **'Delete Budget'**
  String get deleteBudget;

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get noExpensesThisMonth;

  /// No description provided for @budgetUsed.
  ///
  /// In en, this message translates to:
  /// **'Budget used'**
  String get budgetUsed;

  /// No description provided for @deleteBudgetQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete Budget?'**
  String get deleteBudgetQuestion;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Expense category'**
  String get expenseCategory;

  /// No description provided for @noEligibleExpenseCategories.
  ///
  /// In en, this message translates to:
  /// **'No eligible expense categories'**
  String get noEligibleExpenseCategories;

  /// No description provided for @chooseAnotherMonthOrAddAnActiveExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose another month or add an active expense category.'**
  String get chooseAnotherMonthOrAddAnActiveExpenseCategory;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage Categories'**
  String get manageCategories;

  /// No description provided for @selectAnExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Select an expense category'**
  String get selectAnExpenseCategory;

  /// No description provided for @categoriesWithABudgetForThisMonthAreExcluded.
  ///
  /// In en, this message translates to:
  /// **'Categories with a budget for this month are excluded.'**
  String get categoriesWithABudgetForThisMonthAreExcluded;

  /// No description provided for @budgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Budget amount'**
  String get budgetAmount;

  /// No description provided for @invalidBudgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero with at most two decimal places.'**
  String get invalidBudgetAmount;

  /// No description provided for @selectExpenseCategoryError.
  ///
  /// In en, this message translates to:
  /// **'Select an expense category.'**
  String get selectExpenseCategoryError;

  /// No description provided for @cashWallet.
  ///
  /// In en, this message translates to:
  /// **'Cash Wallet'**
  String get cashWallet;

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'Bank Account'**
  String get bankAccount;

  /// No description provided for @savingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Savings Account'**
  String get savingsAccount;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get editAccount;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get addAccount;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance;

  /// No description provided for @historicalTransactionsWillRemainAvailable.
  ///
  /// In en, this message translates to:
  /// **'Historical transactions will remain available.'**
  String get historicalTransactionsWillRemainAvailable;

  /// No description provided for @couldNotArchiveAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not archive account'**
  String get couldNotArchiveAccount;

  /// No description provided for @couldNotRestoreAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not restore account'**
  String get couldNotRestoreAccount;

  /// No description provided for @couldNotLoadAccounts.
  ///
  /// In en, this message translates to:
  /// **'Could not load accounts'**
  String get couldNotLoadAccounts;

  /// No description provided for @loadingAccounts.
  ///
  /// In en, this message translates to:
  /// **'Loading accounts'**
  String get loadingAccounts;

  /// No description provided for @refreshingAccounts.
  ///
  /// In en, this message translates to:
  /// **'Refreshing accounts'**
  String get refreshingAccounts;

  /// No description provided for @yourAccounts.
  ///
  /// In en, this message translates to:
  /// **'Your Accounts'**
  String get yourAccounts;

  /// No description provided for @manageAccountsAndCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage accounts and categories'**
  String get manageAccountsAndCategories;

  /// No description provided for @hideArchivedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Hide Archived Accounts'**
  String get hideArchivedAccounts;

  /// No description provided for @showArchivedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Show Archived Accounts'**
  String get showArchivedAccounts;

  /// No description provided for @refreshAccounts.
  ///
  /// In en, this message translates to:
  /// **'Refresh Accounts'**
  String get refreshAccounts;

  /// No description provided for @noActiveAccounts.
  ///
  /// In en, this message translates to:
  /// **'No active accounts'**
  String get noActiveAccounts;

  /// No description provided for @archivedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Archived Accounts'**
  String get archivedAccounts;

  /// No description provided for @loadingArchivedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Loading archived accounts'**
  String get loadingArchivedAccounts;

  /// No description provided for @noArchivedAccounts.
  ///
  /// In en, this message translates to:
  /// **'No archived accounts'**
  String get noArchivedAccounts;

  /// No description provided for @archivedAccountsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Archived accounts unavailable'**
  String get archivedAccountsUnavailable;

  /// No description provided for @manageYourAccountsAndBalances.
  ///
  /// In en, this message translates to:
  /// **'Manage your accounts and balances'**
  String get manageYourAccountsAndBalances;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get totalBalance;

  /// No description provided for @activeAccounts.
  ///
  /// In en, this message translates to:
  /// **'Active Accounts'**
  String get activeAccounts;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available balance'**
  String get availableBalance;

  /// No description provided for @viewTransactions.
  ///
  /// In en, this message translates to:
  /// **'View Transactions'**
  String get viewTransactions;

  /// No description provided for @restoreAccount.
  ///
  /// In en, this message translates to:
  /// **'Restore Account'**
  String get restoreAccount;

  /// No description provided for @archiveAccount.
  ///
  /// In en, this message translates to:
  /// **'Archive Account'**
  String get archiveAccount;

  /// No description provided for @recentAccountActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Account Activity'**
  String get recentAccountActivity;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @couldNotLoadRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Could not load recent activity'**
  String get couldNotLoadRecentActivity;

  /// No description provided for @loadingRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Loading recent activity'**
  String get loadingRecentActivity;

  /// No description provided for @noRecentAccountActivity.
  ///
  /// In en, this message translates to:
  /// **'No recent account activity'**
  String get noRecentAccountActivity;

  /// No description provided for @restoreThisAccountBeforeEditingIt.
  ///
  /// In en, this message translates to:
  /// **'Restore this account before editing it.'**
  String get restoreThisAccountBeforeEditingIt;

  /// No description provided for @invalidOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Enter an opening balance with at most two decimal places.'**
  String get invalidOpeningBalance;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get enterYourPassword;

  /// No description provided for @enterANameOf1To100Characters.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of 1 to 100 characters.'**
  String get enterANameOf1To100Characters;

  /// No description provided for @enterAValidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get enterAValidEmailAddress;

  /// No description provided for @useAtLeast8Characters.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get useAtLeast8Characters;

  /// No description provided for @removeSpacesAtTheBeginningAndEnd.
  ///
  /// In en, this message translates to:
  /// **'Remove spaces at the beginning and end.'**
  String get removeSpacesAtTheBeginningAndEnd;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @enterTheVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code.'**
  String get enterTheVerificationCode;

  /// No description provided for @ledgerIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Ledger is unavailable'**
  String get ledgerIsUnavailable;

  /// No description provided for @settingUpLedger.
  ///
  /// In en, this message translates to:
  /// **'Setting Up Ledger'**
  String get settingUpLedger;

  /// No description provided for @signingOut.
  ///
  /// In en, this message translates to:
  /// **'Signing Out'**
  String get signingOut;

  /// No description provided for @openingLedger.
  ///
  /// In en, this message translates to:
  /// **'Opening Ledger'**
  String get openingLedger;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait.'**
  String get pleaseWait;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInToContinueManagingYourFinances.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue managing your finances.'**
  String get signInToContinueManagingYourFinances;

  /// No description provided for @signInToManageYourFinances.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your finances.'**
  String get signInToManageYourFinances;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get signUpPrompt;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @signInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get signInPrompt;

  /// No description provided for @enterTheVerificationCodeSentToYourEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to your email address.'**
  String get enterTheVerificationCodeSentToYourEmailAddress;

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Your Account'**
  String get createYourAccount;

  /// No description provided for @getStartedWithLedger.
  ///
  /// In en, this message translates to:
  /// **'Get started with Ledger.'**
  String get getStartedWithLedger;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToSignIn;

  /// No description provided for @resetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get resetYourPassword;

  /// No description provided for @enterYourEmailAddressToRequestAPasswordResetCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to request a password reset code.'**
  String get enterYourEmailAddressToRequestAPasswordResetCode;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get sendResetCode;

  /// No description provided for @enterTheVerificationCodeToResetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code to reset your password.'**
  String get enterTheVerificationCodeToResetYourPassword;

  /// No description provided for @recoveryEmailSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email address, password reset instructions will be sent.'**
  String get recoveryEmailSent;

  /// No description provided for @chooseANewPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a New Password'**
  String get chooseANewPassword;

  /// No description provided for @enterAndConfirmYourNewLedgerPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter and confirm your new Ledger password.'**
  String get enterAndConfirmYourNewLedgerPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @passwordReset.
  ///
  /// In en, this message translates to:
  /// **'Password Reset'**
  String get passwordReset;

  /// No description provided for @youCanNowSignInWithYourNewPassword.
  ///
  /// In en, this message translates to:
  /// **'You can now sign in with your new password.'**
  String get youCanNowSignInWithYourNewPassword;

  /// No description provided for @completeRegistration.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get completeRegistration;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check Your Email'**
  String get checkYourEmail;

  /// No description provided for @yourEmailHasBeenVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email has been verified.'**
  String get yourEmailHasBeenVerified;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @aNewCodeWasRequested.
  ///
  /// In en, this message translates to:
  /// **'A new code was requested.'**
  String get aNewCodeWasRequested;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterYourFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourFullName;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @enterYourEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get enterYourEmailAddress;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterYourPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPasswordHint;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @confirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get confirmYourPassword;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verificationCode;

  /// No description provided for @enterYourVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your verification code'**
  String get enterYourVerificationCode;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @yourSessionHasExpiredSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get yourSessionHasExpiredSignInAgain;

  /// No description provided for @enterAnAmountGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get enterAnAmountGreaterThanZero;

  /// No description provided for @pleaseSelectAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Please select an account.'**
  String get pleaseSelectAnAccount;

  /// No description provided for @pleaseSelectADestinationAccount.
  ///
  /// In en, this message translates to:
  /// **'Please select a destination account.'**
  String get pleaseSelectADestinationAccount;

  /// No description provided for @chooseADifferentDestinationAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose a different destination account.'**
  String get chooseADifferentDestinationAccount;

  /// No description provided for @pleaseSelectACategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category.'**
  String get pleaseSelectACategory;

  /// No description provided for @enterAValidCalendarDate.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid calendar date.'**
  String get enterAValidCalendarDate;

  /// No description provided for @invalidTransactionDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter at most 500 characters without null characters.'**
  String get invalidTransactionDescription;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get newestFirst;

  /// No description provided for @oldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get oldestFirst;

  /// No description provided for @highestAmount.
  ///
  /// In en, this message translates to:
  /// **'Highest Amount'**
  String get highestAmount;

  /// No description provided for @lowestAmount.
  ///
  /// In en, this message translates to:
  /// **'Lowest Amount'**
  String get lowestAmount;

  /// No description provided for @allDates.
  ///
  /// In en, this message translates to:
  /// **'All Dates'**
  String get allDates;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @reportingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Reporting Period'**
  String get reportingPeriod;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous Month'**
  String get previousMonth;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @endDateMustBeOnOrAfterTheStartDate.
  ///
  /// In en, this message translates to:
  /// **'End date must be on or after the start date.'**
  String get endDateMustBeOnOrAfterTheStartDate;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @couldNotLoadAccountAndCategoryFilters.
  ///
  /// In en, this message translates to:
  /// **'Could not load account and category filters'**
  String get couldNotLoadAccountAndCategoryFilters;

  /// No description provided for @manageAndReviewYourFinancialActivity.
  ///
  /// In en, this message translates to:
  /// **'Manage and review your financial activity'**
  String get manageAndReviewYourFinancialActivity;

  /// No description provided for @importReceipt.
  ///
  /// In en, this message translates to:
  /// **'Import Receipt'**
  String get importReceipt;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTransaction;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search transactions...'**
  String get searchTransactions;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfers;

  /// No description provided for @allTransactions.
  ///
  /// In en, this message translates to:
  /// **'All Transactions'**
  String get allTransactions;

  /// No description provided for @refreshingTransactions.
  ///
  /// In en, this message translates to:
  /// **'Refreshing transactions'**
  String get refreshingTransactions;

  /// No description provided for @couldNotLoadMoreTransactions.
  ///
  /// In en, this message translates to:
  /// **'Could not load more transactions'**
  String get couldNotLoadMoreTransactions;

  /// No description provided for @couldNotLoadTransactions.
  ///
  /// In en, this message translates to:
  /// **'Could not load transactions'**
  String get couldNotLoadTransactions;

  /// No description provided for @loadingTransactions.
  ///
  /// In en, this message translates to:
  /// **'Loading transactions'**
  String get loadingTransactions;

  /// No description provided for @noMatchingTransactions.
  ///
  /// In en, this message translates to:
  /// **'No matching transactions'**
  String get noMatchingTransactions;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// No description provided for @receiptScanningUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanning unavailable'**
  String get receiptScanningUnavailable;

  /// No description provided for @youCanEnterTheTransactionDetailsManually.
  ///
  /// In en, this message translates to:
  /// **'You can enter the transaction details manually.'**
  String get youCanEnterTheTransactionDetailsManually;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @deleteTransactionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get deleteTransactionQuestion;

  /// No description provided for @thisTransactionWillBePermanentlyRemoved.
  ///
  /// In en, this message translates to:
  /// **'This transaction will be permanently removed.'**
  String get thisTransactionWillBePermanentlyRemoved;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransaction;

  /// No description provided for @saveTransaction.
  ///
  /// In en, this message translates to:
  /// **'Save Transaction'**
  String get saveTransaction;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @loadingTransaction.
  ///
  /// In en, this message translates to:
  /// **'Loading transaction'**
  String get loadingTransaction;

  /// No description provided for @couldNotLoadTransaction.
  ///
  /// In en, this message translates to:
  /// **'Could not load transaction'**
  String get couldNotLoadTransaction;

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan Receipt'**
  String get scanReceipt;

  /// No description provided for @couldNotRefreshAccountsAndCategories.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh accounts and categories'**
  String get couldNotRefreshAccountsAndCategories;

  /// No description provided for @noActiveAccountsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No active accounts available'**
  String get noActiveAccountsAvailable;

  /// No description provided for @aTransferRequiresTwoAccounts.
  ///
  /// In en, this message translates to:
  /// **'A transfer requires two accounts'**
  String get aTransferRequiresTwoAccounts;

  /// No description provided for @noMatchingActiveCategoriesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No matching active categories available'**
  String get noMatchingActiveCategoriesAvailable;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get fromAccount;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select account'**
  String get selectAccount;

  /// No description provided for @toAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get toAccount;

  /// No description provided for @selectDestinationAccount.
  ///
  /// In en, this message translates to:
  /// **'Select destination account'**
  String get selectDestinationAccount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required field.'**
  String get requiredField;

  /// No description provided for @addADescription.
  ///
  /// In en, this message translates to:
  /// **'Add a description…'**
  String get addADescription;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @noExpenseCategoriesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No expense categories this month'**
  String get noExpenseCategoriesThisMonth;

  /// No description provided for @refreshingDashboard.
  ///
  /// In en, this message translates to:
  /// **'Refreshing Dashboard'**
  String get refreshingDashboard;

  /// No description provided for @couldNotLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load Dashboard'**
  String get couldNotLoadDashboard;

  /// No description provided for @couldNotRefreshDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh Dashboard'**
  String get couldNotRefreshDashboard;

  /// No description provided for @loadingDashboard.
  ///
  /// In en, this message translates to:
  /// **'Loading Dashboard'**
  String get loadingDashboard;

  /// No description provided for @yourFinancesAtAGlance.
  ///
  /// In en, this message translates to:
  /// **'Your finances at a glance'**
  String get yourFinancesAtAGlance;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @noTransactionsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No transactions this month'**
  String get noTransactionsThisMonth;

  /// No description provided for @budgetsForecast.
  ///
  /// In en, this message translates to:
  /// **'Budgets & Forecast'**
  String get budgetsForecast;

  /// No description provided for @viewAllBudgets.
  ///
  /// In en, this message translates to:
  /// **'View All Budgets'**
  String get viewAllBudgets;

  /// No description provided for @noBudgetsConfiguredForThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No budgets configured for this month'**
  String get noBudgetsConfiguredForThisMonth;

  /// No description provided for @nextMonthForecast.
  ///
  /// In en, this message translates to:
  /// **'Next Month Forecast'**
  String get nextMonthForecast;

  /// No description provided for @forecastUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Forecast unavailable'**
  String get forecastUnavailable;

  /// No description provided for @refreshOverview.
  ///
  /// In en, this message translates to:
  /// **'Refresh Overview'**
  String get refreshOverview;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @onTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get onTrack;

  /// No description provided for @nearLimit.
  ///
  /// In en, this message translates to:
  /// **'Near limit'**
  String get nearLimit;

  /// No description provided for @atLimit.
  ///
  /// In en, this message translates to:
  /// **'At limit'**
  String get atLimit;

  /// No description provided for @exceeded.
  ///
  /// In en, this message translates to:
  /// **'Exceeded'**
  String get exceeded;

  /// No description provided for @noChartData.
  ///
  /// In en, this message translates to:
  /// **'No chart data'**
  String get noChartData;

  /// No description provided for @invalidRecordName.
  ///
  /// In en, this message translates to:
  /// **'Enter a non-empty name of at most 100 characters.'**
  String get invalidRecordName;

  /// No description provided for @selectAValidIcon.
  ///
  /// In en, this message translates to:
  /// **'Select a valid icon.'**
  String get selectAValidIcon;

  /// No description provided for @selectAValidColor.
  ///
  /// In en, this message translates to:
  /// **'Select a valid color.'**
  String get selectAValidColor;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bank;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @groceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get groceries;

  /// No description provided for @dining.
  ///
  /// In en, this message translates to:
  /// **'Dining'**
  String get dining;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shopping;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get entertainment;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get gift;

  /// No description provided for @teal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get teal;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @violet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get violet;

  /// No description provided for @amber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get amber;

  /// No description provided for @pink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get pink;

  /// No description provided for @lime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get lime;

  /// No description provided for @orange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get orange;

  /// No description provided for @cyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get cyan;

  /// No description provided for @green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get green;

  /// No description provided for @red.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get red;

  /// No description provided for @slate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get slate;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @loadingDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading details'**
  String get loadingDetails;

  /// No description provided for @couldNotOpenThisRecord.
  ///
  /// In en, this message translates to:
  /// **'Could not open this record'**
  String get couldNotOpenThisRecord;

  /// No description provided for @ops.
  ///
  /// In en, this message translates to:
  /// **'Ops'**
  String get ops;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found.'**
  String get accountNotFound;

  /// No description provided for @categoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Category not found.'**
  String get categoryNotFound;

  /// No description provided for @budgetNotFound.
  ///
  /// In en, this message translates to:
  /// **'Budget not found.'**
  String get budgetNotFound;

  /// No description provided for @transactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found.'**
  String get transactionNotFound;

  /// No description provided for @chooseASupportedCurrencyCode.
  ///
  /// In en, this message translates to:
  /// **'Choose a supported currency code.'**
  String get chooseASupportedCurrencyCode;

  /// No description provided for @chooseASupportedLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose a supported language.'**
  String get chooseASupportedLanguage;

  /// No description provided for @invalidCredentialsCheckYourEmailAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials. Check your email and password.'**
  String get invalidCredentialsCheckYourEmailAndPassword;

  /// No description provided for @theVerificationCodeIsIncorrect.
  ///
  /// In en, this message translates to:
  /// **'The verification code is incorrect.'**
  String get theVerificationCodeIsIncorrect;

  /// No description provided for @theCodeHasExpiredRequestANewCode.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Request a new code.'**
  String get theCodeHasExpiredRequestANewCode;

  /// No description provided for @tooManyAttemptsTryAgainLater.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get tooManyAttemptsTryAgainLater;

  /// No description provided for @authenticationIsUnavailableTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Authentication is unavailable. Try again.'**
  String get authenticationIsUnavailableTryAgain;

  /// No description provided for @networkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to Ledger. Check your connection and try again.'**
  String get networkUnavailable;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'Ledger could not complete the request. Try again.'**
  String get requestFailed;

  /// No description provided for @checkTheDetailsAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again.'**
  String get checkTheDetailsAndTryAgain;

  /// No description provided for @signInAgainToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue.'**
  String get signInAgainToContinue;

  /// No description provided for @thereIsAlreadyABudgetForThisCategoryAndMonth.
  ///
  /// In en, this message translates to:
  /// **'There is already a budget for this category and month.'**
  String get thereIsAlreadyABudgetForThisCategoryAndMonth;

  /// No description provided for @anActiveCategoryWithThisNameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An active category with this name already exists.'**
  String get anActiveCategoryWithThisNameAlreadyExists;

  /// No description provided for @anAccountMustHaveAZeroBalanceToBeArchived.
  ///
  /// In en, this message translates to:
  /// **'An account must have a zero balance to be archived.'**
  String get anAccountMustHaveAZeroBalanceToBeArchived;

  /// No description provided for @restoreTheArchivedRecordBeforeMakingThisChange.
  ///
  /// In en, this message translates to:
  /// **'Restore the archived record before making this change.'**
  String get restoreTheArchivedRecordBeforeMakingThisChange;

  /// No description provided for @thisRecordIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This record is unavailable.'**
  String get thisRecordIsUnavailable;

  /// No description provided for @chooseAnActiveAccountOrCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose an active account or category.'**
  String get chooseAnActiveAccountOrCategory;

  /// No description provided for @theSelectedCategoryDoesNotMatchTheTransactionType.
  ///
  /// In en, this message translates to:
  /// **'The selected category does not match the transaction type.'**
  String get theSelectedCategoryDoesNotMatchTheTransactionType;

  /// No description provided for @thisChangeConflictsWithAnExistingRecord.
  ///
  /// In en, this message translates to:
  /// **'This change conflicts with an existing record.'**
  String get thisChangeConflictsWithAnExistingRecord;

  /// No description provided for @theEmailOrPasswordIsIncorrect.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get theEmailOrPasswordIsIncorrect;

  /// No description provided for @thisVerificationCodeHasExpired.
  ///
  /// In en, this message translates to:
  /// **'This verification code has expired.'**
  String get thisVerificationCodeHasExpired;

  /// No description provided for @thisVerificationCodeIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'This verification code is invalid.'**
  String get thisVerificationCodeIsInvalid;

  /// No description provided for @thisAccountIsBlocked.
  ///
  /// In en, this message translates to:
  /// **'This account is blocked.'**
  String get thisAccountIsBlocked;

  /// No description provided for @signOutBeforeSigningInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign out before signing in again.'**
  String get signOutBeforeSigningInAgain;

  /// No description provided for @youDoNotHaveAccessToThisAction.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this action.'**
  String get youDoNotHaveAccessToThisAction;

  /// No description provided for @theRequestedResourceCouldNotBeFound.
  ///
  /// In en, this message translates to:
  /// **'The requested resource could not be found.'**
  String get theRequestedResourceCouldNotBeFound;

  /// No description provided for @checkTheAuthenticationRequirementsAndTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Check the authentication requirements and try again.'**
  String get checkTheAuthenticationRequirementsAndTryAgain;

  /// No description provided for @aBudgetAlreadyExistsForThisCategoryAndMonth.
  ///
  /// In en, this message translates to:
  /// **'A budget already exists for this category and month.'**
  String get aBudgetAlreadyExistsForThisCategoryAndMonth;

  /// No description provided for @anActiveCategoryOfThisTypeAlreadyUsesThatName.
  ///
  /// In en, this message translates to:
  /// **'An active category of this type already uses that name.'**
  String get anActiveCategoryOfThisTypeAlreadyUsesThatName;

  /// No description provided for @onlyAccountsWithAZeroBalanceCanBeArchived.
  ///
  /// In en, this message translates to:
  /// **'Only accounts with a zero balance can be archived.'**
  String get onlyAccountsWithAZeroBalanceCanBeArchived;

  /// No description provided for @restoreTheAccountBeforeEditingIt.
  ///
  /// In en, this message translates to:
  /// **'Restore the account before editing it.'**
  String get restoreTheAccountBeforeEditingIt;

  /// No description provided for @restoreTheCategoryBeforeEditingIt.
  ///
  /// In en, this message translates to:
  /// **'Restore the category before editing it.'**
  String get restoreTheCategoryBeforeEditingIt;

  /// No description provided for @restoreTheCategoryBeforeCreatingABudgetForIt.
  ///
  /// In en, this message translates to:
  /// **'Restore the category before creating a budget for it.'**
  String get restoreTheCategoryBeforeCreatingABudgetForIt;

  /// No description provided for @selectAnOwnedExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Select an owned expense category.'**
  String get selectAnOwnedExpenseCategory;

  /// No description provided for @useACategoryThatMatchesTheTransactionType.
  ///
  /// In en, this message translates to:
  /// **'Use a category that matches the transaction type.'**
  String get useACategoryThatMatchesTheTransactionType;

  /// No description provided for @aTransferRequiresADistinctDestinationAccount.
  ///
  /// In en, this message translates to:
  /// **'A transfer requires a distinct destination account.'**
  String get aTransferRequiresADistinctDestinationAccount;

  /// No description provided for @transfersCannotHaveACategory.
  ///
  /// In en, this message translates to:
  /// **'Transfers cannot have a category.'**
  String get transfersCannotHaveACategory;

  /// No description provided for @theCalculatedAmountIsOutsideTheSupportedIntegerRange.
  ///
  /// In en, this message translates to:
  /// **'The calculated amount is outside the supported integer range.'**
  String get theCalculatedAmountIsOutsideTheSupportedIntegerRange;

  /// No description provided for @archivedName.
  ///
  /// In en, this message translates to:
  /// **'{name} (Archived)'**
  String archivedName(String name);

  /// No description provided for @recordActions.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String recordActions(String name);

  /// No description provided for @budgetActions.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name} budget'**
  String budgetActions(String name);

  /// No description provided for @viewCategoryExpenses.
  ///
  /// In en, this message translates to:
  /// **'View expense transactions for {name}'**
  String viewCategoryExpenses(String name);

  /// No description provided for @monthExpenses.
  ///
  /// In en, this message translates to:
  /// **'{month} expenses'**
  String monthExpenses(String month);

  /// No description provided for @historicalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Historical expenses · {range}'**
  String historicalExpenses(String range);

  /// No description provided for @percentUsed.
  ///
  /// In en, this message translates to:
  /// **'{value} used'**
  String percentUsed(String value);

  /// No description provided for @amountRemaining.
  ///
  /// In en, this message translates to:
  /// **'{value} remaining'**
  String amountRemaining(String value);

  /// No description provided for @expenseDistributionDetail.
  ///
  /// In en, this message translates to:
  /// **'Share of {month} expenses · {total} total'**
  String expenseDistributionDetail(String month, String total);

  /// No description provided for @confirmBudgetDelete.
  ///
  /// In en, this message translates to:
  /// **'This removes the spending limit for {name}. Its transactions and category will remain.'**
  String confirmBudgetDelete(String name);

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance: {amount}'**
  String currentBalance(String amount);

  /// No description provided for @activeAccountCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 active} one{1 active} other{{count} active}}'**
  String activeAccountCount(int count);

  /// No description provided for @dateUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String dateUntil(String date);

  /// No description provided for @dateFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String dateFrom(String date);

  /// No description provided for @transactionCount.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total, plural, one{1 transaction} other{{total} transactions}}'**
  String transactionCount(int shown, int total);

  /// No description provided for @signedCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Cash Flow  {amount}'**
  String signedCashFlow(String amount);

  /// No description provided for @monthPickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Reporting month ({month})'**
  String monthPickerLabel(String month);

  /// No description provided for @currentIcon.
  ///
  /// In en, this message translates to:
  /// **'Current icon ({name})'**
  String currentIcon(String name);

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom ({color})'**
  String customColor(String color);

  /// No description provided for @archiveAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Archive account?'**
  String get archiveAccountQuestion;

  /// No description provided for @archiveCategoryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Archive category?'**
  String get archiveCategoryQuestion;

  /// No description provided for @archiveDetails.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be hidden from new selections. {explanation}'**
  String archiveDetails(String name, String explanation);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
