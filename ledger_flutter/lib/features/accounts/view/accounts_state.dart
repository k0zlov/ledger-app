import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

final class AccountsState extends Equatable {
  const AccountsState({
    this.accounts = const [],
    this.recent = const [],
    this.loadingAccounts = true,
    this.loadingActivity = true,
    this.accountsFailure,
    this.activityFailure,
    this.mutatingId,
    this.hasLoadedAccounts = false,
    this.hasLoadedActivity = false,
  });

  final List<AccountSummary> accounts;
  final List<TransactionDetails> recent;
  final bool loadingAccounts;
  final bool loadingActivity;
  final Failure? accountsFailure;
  final Failure? activityFailure;
  final int? mutatingId;

  List<AccountSummary> get active =>
      accounts.where((summary) => !summary.account.isArchived).toList();
  List<AccountSummary> get archived =>
      accounts.where((summary) => summary.account.isArchived).toList();

  BigInt get totalBalance => accounts.fold(
    BigInt.zero,
    (sum, summary) => sum + BigInt.from(summary.balance),
  );

  final bool hasLoadedAccounts;

  final bool hasLoadedActivity;

  @override
  List<Object?> get props => [
    hasLoadedActivity,
    hasLoadedAccounts,
    accounts,
    recent,
    loadingAccounts,
    loadingActivity,
    accountsFailure,
    activityFailure,
    mutatingId,
  ];
}
