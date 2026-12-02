import 'package:flutter/widgets.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/generated/app_localizations.dart';
import 'package:ledger/generated/app_localizations_en.dart';

extension LedgerLocalizations on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEn();

  String failureMessage(Failure failure) => switch (failure.reason) {
    'settings.invalidInput' =>
      failure.field == 'currency'
          ? l10n.chooseASupportedCurrencyCode
          : l10n.chooseASupportedLanguage,
    'auth.invalidCredentials' => l10n.theEmailOrPasswordIsIncorrect,
    'auth.sessionExpired' => l10n.yourSessionHasExpiredSignInAgain,
    'auth.unauthorized' => l10n.signInAgainToContinue,
    'auth.invalidCode' => l10n.thisVerificationCodeIsInvalid,
    'auth.codeExpired' => l10n.thisVerificationCodeHasExpired,
    'auth.tooManyAttempts' => l10n.tooManyAttemptsTryAgainLater,
    'auth.policyViolation' =>
      l10n.checkTheAuthenticationRequirementsAndTryAgain,
    'auth.invalidName' => l10n.enterANameOf1To100Characters,
    'auth.unavailable' => l10n.authenticationIsUnavailableTryAgain,
    'auth.blocked' => l10n.thisAccountIsBlocked,
    'auth.alreadySignedIn' => l10n.signOutBeforeSigningInAgain,
    'auth.forbidden' => l10n.youDoNotHaveAccessToThisAction,
    'account.notFound' => l10n.accountNotFound,
    'reporting.accountNotFound' => l10n.accountNotFound,
    'category.notFound' => l10n.categoryNotFound,
    'budget.notFound' => l10n.budgetNotFound,
    'transaction.notFound' => l10n.transactionNotFound,
    'account.nonZeroBalance' => l10n.onlyAccountsWithAZeroBalanceCanBeArchived,
    'account.archived' => l10n.restoreTheAccountBeforeEditingIt,
    'category.archived' => l10n.restoreTheCategoryBeforeEditingIt,
    'category.duplicateName' =>
      l10n.anActiveCategoryOfThisTypeAlreadyUsesThatName,
    'transaction.categoryMismatch' =>
      l10n.useACategoryThatMatchesTheTransactionType,
    'transaction.archivedReference' =>
      l10n.restoreTheArchivedRecordBeforeMakingThisChange,
    'transaction.invalidReference' => l10n.chooseAnActiveAccountOrCategory,
    'budget.duplicateBudget' =>
      l10n.aBudgetAlreadyExistsForThisCategoryAndMonth,
    'budget.archivedCategory' =>
      l10n.restoreTheCategoryBeforeCreatingABudgetForIt,
    'budget.invalidCategory' => l10n.selectAnOwnedExpenseCategory,
    _ => switch (failure) {
      NetworkFailure() => l10n.networkUnavailable,
      ValidationFailure() => validationMessage(failure.message)!,
      NotFoundFailure() => l10n.theRequestedResourceCouldNotBeFound,
      AuthenticationFailure() => l10n.signInAgainToContinue,
      ConflictFailure() => l10n.thisChangeConflictsWithAnExistingRecord,
      _ => l10n.requestFailed,
    },
  };

  String? optionalFailureMessage(Failure? failure) =>
      failure == null ? null : failureMessage(failure);

  String? validationMessage(String? value) => switch (value) {
    null => null,
    'Enter your password.' => l10n.enterYourPassword,
    'Enter a name of 1 to 100 characters.' => l10n.enterANameOf1To100Characters,
    'Enter a valid email address.' => l10n.enterAValidEmailAddress,
    'Use at least 8 characters.' => l10n.useAtLeast8Characters,
    'Remove spaces at the beginning and end.' =>
      l10n.removeSpacesAtTheBeginningAndEnd,
    'Passwords do not match.' => l10n.passwordsDoNotMatch,
    'Enter the verification code.' => l10n.enterTheVerificationCode,
    'Enter an opening balance with at most two decimal places.' =>
      l10n.invalidOpeningBalance,
    'Enter an amount greater than zero with at most two decimal places.' =>
      l10n.invalidBudgetAmount,
    'Select an expense category.' => l10n.selectExpenseCategoryError,
    'Enter an amount greater than zero.' => l10n.enterAnAmountGreaterThanZero,
    'Please select an account.' => l10n.pleaseSelectAnAccount,
    'Please select a destination account.' =>
      l10n.pleaseSelectADestinationAccount,
    'Choose a different destination account.' =>
      l10n.chooseADifferentDestinationAccount,
    'Please select a category.' => l10n.pleaseSelectACategory,
    'Enter a valid calendar date.' => l10n.enterAValidCalendarDate,
    'Enter at most 500 characters without null characters.' =>
      l10n.invalidTransactionDescription,
    'Enter a non-empty name of at most 100 characters.' =>
      l10n.invalidRecordName,
    'Select a valid icon.' => l10n.selectAValidIcon,
    'Select a valid color.' => l10n.selectAValidColor,
    'The email or password is incorrect.' => l10n.theEmailOrPasswordIsIncorrect,
    'This verification code has expired.' =>
      l10n.thisVerificationCodeHasExpired,
    'This verification code is invalid.' => l10n.thisVerificationCodeIsInvalid,
    'Restore the account before editing it.' =>
      l10n.restoreTheAccountBeforeEditingIt,
    'Restore the category before editing it.' =>
      l10n.restoreTheCategoryBeforeEditingIt,
    'Restore the category before creating a budget for it.' =>
      l10n.restoreTheCategoryBeforeCreatingABudgetForIt,
    'Select an owned expense category.' => l10n.selectAnOwnedExpenseCategory,
    'Use a category that matches the transaction type.' =>
      l10n.useACategoryThatMatchesTheTransactionType,
    'A transfer requires a distinct destination account.' =>
      l10n.aTransferRequiresADistinctDestinationAccount,
    'Transfers cannot have a category.' => l10n.transfersCannotHaveACategory,
    'The calculated amount is outside the supported integer range.' =>
      l10n.theCalculatedAmountIsOutsideTheSupportedIntegerRange,
    'An active category of this type already uses that name.' =>
      l10n.anActiveCategoryOfThisTypeAlreadyUsesThatName,
    'A budget already exists for this category and month.' =>
      l10n.aBudgetAlreadyExistsForThisCategoryAndMonth,
    _ => l10n.checkTheDetailsAndTryAgain,
  };
}
