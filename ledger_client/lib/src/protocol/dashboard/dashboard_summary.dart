/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:ledger_client/src/protocol/protocol.dart' as _in6igp5l;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../analytics/financial_summary.dart' as _i0fnowe7;
import '../analytics/monthly_cash_flow.dart' as _imzery5y;
import '../budgets/budget_summary.dart' as _ijgvpdw3;
import '../budgets/category_breakdown.dart' as _izeb7fre;
import '../budgets/month_period.dart' as _iirqchlt;
import '../transactions/transaction_details.dart' as _ibdhm55m;

abstract class DashboardSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DashboardSummary._({
    required this.period,
    required this.totalBalance,
    required this.financialSummary,
    required this.cashFlowHistory,
    required this.categoryBreakdown,
    required this.recentTransactions,
    required this.budgetPreviews,
  });

  factory DashboardSummary({
    required _iirqchlt.MonthPeriod period,
    required int totalBalance,
    required _i0fnowe7.FinancialSummary financialSummary,
    required List<_imzery5y.MonthlyCashFlow> cashFlowHistory,
    required List<_izeb7fre.CategoryBreakdown> categoryBreakdown,
    required List<_ibdhm55m.TransactionDetails> recentTransactions,
    required List<_ijgvpdw3.BudgetSummary> budgetPreviews,
  }) = _DashboardSummaryImpl;

  factory DashboardSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return DashboardSummary(
      period: _in6igp5l.Protocol().deserialize<_iirqchlt.MonthPeriod>(
        jsonSerialization['period'],
      ),
      totalBalance: jsonSerialization['totalBalance'] as int,
      financialSummary: _in6igp5l.Protocol()
          .deserialize<_i0fnowe7.FinancialSummary>(
            jsonSerialization['financialSummary'],
          ),
      cashFlowHistory: _in6igp5l.Protocol()
          .deserialize<List<_imzery5y.MonthlyCashFlow>>(
            jsonSerialization['cashFlowHistory'],
          ),
      categoryBreakdown: _in6igp5l.Protocol()
          .deserialize<List<_izeb7fre.CategoryBreakdown>>(
            jsonSerialization['categoryBreakdown'],
          ),
      recentTransactions: _in6igp5l.Protocol()
          .deserialize<List<_ibdhm55m.TransactionDetails>>(
            jsonSerialization['recentTransactions'],
          ),
      budgetPreviews: _in6igp5l.Protocol()
          .deserialize<List<_ijgvpdw3.BudgetSummary>>(
            jsonSerialization['budgetPreviews'],
          ),
    );
  }

  _iirqchlt.MonthPeriod period;

  int totalBalance;

  _i0fnowe7.FinancialSummary financialSummary;

  List<_imzery5y.MonthlyCashFlow> cashFlowHistory;

  List<_izeb7fre.CategoryBreakdown> categoryBreakdown;

  List<_ibdhm55m.TransactionDetails> recentTransactions;

  List<_ijgvpdw3.BudgetSummary> budgetPreviews;

  /// Returns a shallow copy of this [DashboardSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DashboardSummary copyWith({
    _iirqchlt.MonthPeriod? period,
    int? totalBalance,
    _i0fnowe7.FinancialSummary? financialSummary,
    List<_imzery5y.MonthlyCashFlow>? cashFlowHistory,
    List<_izeb7fre.CategoryBreakdown>? categoryBreakdown,
    List<_ibdhm55m.TransactionDetails>? recentTransactions,
    List<_ijgvpdw3.BudgetSummary>? budgetPreviews,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DashboardSummary',
      'period': period.toJson(),
      'totalBalance': totalBalance,
      'financialSummary': financialSummary.toJson(),
      'cashFlowHistory': cashFlowHistory.toJson(valueToJson: (v) => v.toJson()),
      'categoryBreakdown': categoryBreakdown.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'recentTransactions': recentTransactions.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'budgetPreviews': budgetPreviews.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DashboardSummary',
      'period': period.toJsonForProtocol(),
      'totalBalance': totalBalance,
      'financialSummary': financialSummary.toJsonForProtocol(),
      'cashFlowHistory': cashFlowHistory.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'categoryBreakdown': categoryBreakdown.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'recentTransactions': recentTransactions.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'budgetPreviews': budgetPreviews.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DashboardSummaryImpl extends DashboardSummary {
  _DashboardSummaryImpl({
    required _iirqchlt.MonthPeriod period,
    required int totalBalance,
    required _i0fnowe7.FinancialSummary financialSummary,
    required List<_imzery5y.MonthlyCashFlow> cashFlowHistory,
    required List<_izeb7fre.CategoryBreakdown> categoryBreakdown,
    required List<_ibdhm55m.TransactionDetails> recentTransactions,
    required List<_ijgvpdw3.BudgetSummary> budgetPreviews,
  }) : super._(
         period: period,
         totalBalance: totalBalance,
         financialSummary: financialSummary,
         cashFlowHistory: cashFlowHistory,
         categoryBreakdown: categoryBreakdown,
         recentTransactions: recentTransactions,
         budgetPreviews: budgetPreviews,
       );

  /// Returns a shallow copy of this [DashboardSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DashboardSummary copyWith({
    _iirqchlt.MonthPeriod? period,
    int? totalBalance,
    _i0fnowe7.FinancialSummary? financialSummary,
    List<_imzery5y.MonthlyCashFlow>? cashFlowHistory,
    List<_izeb7fre.CategoryBreakdown>? categoryBreakdown,
    List<_ibdhm55m.TransactionDetails>? recentTransactions,
    List<_ijgvpdw3.BudgetSummary>? budgetPreviews,
  }) {
    return DashboardSummary(
      period: period ?? this.period.copyWith(),
      totalBalance: totalBalance ?? this.totalBalance,
      financialSummary: financialSummary ?? this.financialSummary.copyWith(),
      cashFlowHistory:
          cashFlowHistory ??
          this.cashFlowHistory.map((e0) => e0.copyWith()).toList(),
      categoryBreakdown:
          categoryBreakdown ??
          this.categoryBreakdown.map((e0) => e0.copyWith()).toList(),
      recentTransactions:
          recentTransactions ??
          this.recentTransactions.map((e0) => e0.copyWith()).toList(),
      budgetPreviews:
          budgetPreviews ??
          this.budgetPreviews.map((e0) => e0.copyWith()).toList(),
    );
  }
}
