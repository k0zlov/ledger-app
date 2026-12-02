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
import '../budgets/category_breakdown.dart' as _izeb7fre;
import '../budgets/month_period.dart' as _iirqchlt;

abstract class AnalyticsSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AnalyticsSummary._({
    required this.period,
    required this.financialSummary,
    required this.cashFlowHistory,
    required this.categoryBreakdown,
  });

  factory AnalyticsSummary({
    required _iirqchlt.MonthPeriod period,
    required _i0fnowe7.FinancialSummary financialSummary,
    required List<_imzery5y.MonthlyCashFlow> cashFlowHistory,
    required List<_izeb7fre.CategoryBreakdown> categoryBreakdown,
  }) = _AnalyticsSummaryImpl;

  factory AnalyticsSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return AnalyticsSummary(
      period: _in6igp5l.Protocol().deserialize<_iirqchlt.MonthPeriod>(
        jsonSerialization['period'],
      ),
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
    );
  }

  _iirqchlt.MonthPeriod period;

  _i0fnowe7.FinancialSummary financialSummary;

  List<_imzery5y.MonthlyCashFlow> cashFlowHistory;

  List<_izeb7fre.CategoryBreakdown> categoryBreakdown;

  /// Returns a shallow copy of this [AnalyticsSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AnalyticsSummary copyWith({
    _iirqchlt.MonthPeriod? period,
    _i0fnowe7.FinancialSummary? financialSummary,
    List<_imzery5y.MonthlyCashFlow>? cashFlowHistory,
    List<_izeb7fre.CategoryBreakdown>? categoryBreakdown,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AnalyticsSummary',
      'period': period.toJson(),
      'financialSummary': financialSummary.toJson(),
      'cashFlowHistory': cashFlowHistory.toJson(valueToJson: (v) => v.toJson()),
      'categoryBreakdown': categoryBreakdown.toJson(
        valueToJson: (v) => v.toJson(),
      ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AnalyticsSummary',
      'period': period.toJsonForProtocol(),
      'financialSummary': financialSummary.toJsonForProtocol(),
      'cashFlowHistory': cashFlowHistory.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'categoryBreakdown': categoryBreakdown.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AnalyticsSummaryImpl extends AnalyticsSummary {
  _AnalyticsSummaryImpl({
    required _iirqchlt.MonthPeriod period,
    required _i0fnowe7.FinancialSummary financialSummary,
    required List<_imzery5y.MonthlyCashFlow> cashFlowHistory,
    required List<_izeb7fre.CategoryBreakdown> categoryBreakdown,
  }) : super._(
         period: period,
         financialSummary: financialSummary,
         cashFlowHistory: cashFlowHistory,
         categoryBreakdown: categoryBreakdown,
       );

  /// Returns a shallow copy of this [AnalyticsSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AnalyticsSummary copyWith({
    _iirqchlt.MonthPeriod? period,
    _i0fnowe7.FinancialSummary? financialSummary,
    List<_imzery5y.MonthlyCashFlow>? cashFlowHistory,
    List<_izeb7fre.CategoryBreakdown>? categoryBreakdown,
  }) {
    return AnalyticsSummary(
      period: period ?? this.period.copyWith(),
      financialSummary: financialSummary ?? this.financialSummary.copyWith(),
      cashFlowHistory:
          cashFlowHistory ??
          this.cashFlowHistory.map((e0) => e0.copyWith()).toList(),
      categoryBreakdown:
          categoryBreakdown ??
          this.categoryBreakdown.map((e0) => e0.copyWith()).toList(),
    );
  }
}
