import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

enum AnalyticsTab { overview, categories, forecast }

@immutable
final class AnalyticsState extends Equatable {
  const AnalyticsState({
    required this.filter,
    this.tab = AnalyticsTab.overview,
    this.overview,
    this.loading = true,
    this.failure,
    this.accounts = const [],
    this.loadingAccounts = false,
    this.accountsFailure,
    this.accountUnavailable = false,
  });

  final AnalyticsFilter filter;
  final AnalyticsTab tab;
  final AnalyticsSummary? overview;
  final bool loading;
  final Failure? failure;
  final List<Account> accounts;
  final bool loadingAccounts;
  final Failure? accountsFailure;
  final bool accountUnavailable;

  MonthPeriod get period => filter.period;
  int? get accountId => filter.accountId;
  bool get refreshing => loading && overview != null;

  AnalyticsState copyWith({
    AnalyticsFilter? filter,
    AnalyticsTab? tab,
    AnalyticsSummary? overview,
    bool clearOverview = false,
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    List<Account>? accounts,
    bool? loadingAccounts,
    Failure? accountsFailure,
    bool clearAccountsFailure = false,
    bool? accountUnavailable,
  }) => AnalyticsState(
    filter: filter ?? this.filter,
    tab: tab ?? this.tab,
    overview: clearOverview ? null : overview ?? this.overview,
    loading: loading ?? this.loading,
    failure: clearFailure ? null : failure ?? this.failure,
    accounts: accounts ?? this.accounts,
    loadingAccounts: loadingAccounts ?? this.loadingAccounts,
    accountsFailure: clearAccountsFailure
        ? null
        : accountsFailure ?? this.accountsFailure,
    accountUnavailable: accountUnavailable ?? this.accountUnavailable,
  );

  @override
  List<Object?> get props => [
    period.year,
    period.month,
    accountId,
    tab,
    overview,
    loading,
    failure,
    accounts,
    loadingAccounts,
    accountsFailure,
    accountUnavailable,
  ];
}
