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
import 'package:ledger_server/src/generated/protocol.dart' as _ibvhzkxk;
import 'package:serverpod/serverpod.dart' as _is;
import '../budgets/budget_summary.dart' as _ijgvpdw3;
import '../budgets/category_breakdown.dart' as _izeb7fre;
import '../budgets/month_period.dart' as _iirqchlt;

abstract class BudgetOverview
    implements _is.SerializableModel, _is.ProtocolSerialization {
  BudgetOverview._({
    required this.period,
    required this.budgets,
    required this.totalBudget,
    required this.totalSpent,
    required this.remaining,
    required this.usagePercentage,
    required this.totalExpenses,
    required this.categoryBreakdown,
  });

  factory BudgetOverview({
    required _iirqchlt.MonthPeriod period,
    required List<_ijgvpdw3.BudgetSummary> budgets,
    required int totalBudget,
    required int totalSpent,
    required int remaining,
    required double usagePercentage,
    required int totalExpenses,
    required List<_izeb7fre.CategoryBreakdown> categoryBreakdown,
  }) = _BudgetOverviewImpl;

  factory BudgetOverview.fromJson(Map<String, dynamic> jsonSerialization) {
    return BudgetOverview(
      period: _ibvhzkxk.Protocol().deserialize<_iirqchlt.MonthPeriod>(
        jsonSerialization['period'],
      ),
      budgets: _ibvhzkxk.Protocol().deserialize<List<_ijgvpdw3.BudgetSummary>>(
        jsonSerialization['budgets'],
      ),
      totalBudget: jsonSerialization['totalBudget'] as int,
      totalSpent: jsonSerialization['totalSpent'] as int,
      remaining: jsonSerialization['remaining'] as int,
      usagePercentage: (jsonSerialization['usagePercentage'] as num).toDouble(),
      totalExpenses: jsonSerialization['totalExpenses'] as int,
      categoryBreakdown: _ibvhzkxk.Protocol()
          .deserialize<List<_izeb7fre.CategoryBreakdown>>(
            jsonSerialization['categoryBreakdown'],
          ),
    );
  }

  _iirqchlt.MonthPeriod period;

  List<_ijgvpdw3.BudgetSummary> budgets;

  int totalBudget;

  int totalSpent;

  int remaining;

  double usagePercentage;

  int totalExpenses;

  List<_izeb7fre.CategoryBreakdown> categoryBreakdown;

  /// Returns a shallow copy of this [BudgetOverview]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  BudgetOverview copyWith({
    _iirqchlt.MonthPeriod? period,
    List<_ijgvpdw3.BudgetSummary>? budgets,
    int? totalBudget,
    int? totalSpent,
    int? remaining,
    double? usagePercentage,
    int? totalExpenses,
    List<_izeb7fre.CategoryBreakdown>? categoryBreakdown,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BudgetOverview',
      'period': period.toJson(),
      'budgets': budgets.toJson(valueToJson: (v) => v.toJson()),
      'totalBudget': totalBudget,
      'totalSpent': totalSpent,
      'remaining': remaining,
      'usagePercentage': usagePercentage,
      'totalExpenses': totalExpenses,
      'categoryBreakdown': categoryBreakdown.toJson(
        valueToJson: (v) => v.toJson(),
      ),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BudgetOverview',
      'period': period.toJsonForProtocol(),
      'budgets': budgets.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'totalBudget': totalBudget,
      'totalSpent': totalSpent,
      'remaining': remaining,
      'usagePercentage': usagePercentage,
      'totalExpenses': totalExpenses,
      'categoryBreakdown': categoryBreakdown.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _BudgetOverviewImpl extends BudgetOverview {
  _BudgetOverviewImpl({
    required _iirqchlt.MonthPeriod period,
    required List<_ijgvpdw3.BudgetSummary> budgets,
    required int totalBudget,
    required int totalSpent,
    required int remaining,
    required double usagePercentage,
    required int totalExpenses,
    required List<_izeb7fre.CategoryBreakdown> categoryBreakdown,
  }) : super._(
         period: period,
         budgets: budgets,
         totalBudget: totalBudget,
         totalSpent: totalSpent,
         remaining: remaining,
         usagePercentage: usagePercentage,
         totalExpenses: totalExpenses,
         categoryBreakdown: categoryBreakdown,
       );

  /// Returns a shallow copy of this [BudgetOverview]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  BudgetOverview copyWith({
    _iirqchlt.MonthPeriod? period,
    List<_ijgvpdw3.BudgetSummary>? budgets,
    int? totalBudget,
    int? totalSpent,
    int? remaining,
    double? usagePercentage,
    int? totalExpenses,
    List<_izeb7fre.CategoryBreakdown>? categoryBreakdown,
  }) {
    return BudgetOverview(
      period: period ?? this.period.copyWith(),
      budgets: budgets ?? this.budgets.map((e0) => e0.copyWith()).toList(),
      totalBudget: totalBudget ?? this.totalBudget,
      totalSpent: totalSpent ?? this.totalSpent,
      remaining: remaining ?? this.remaining,
      usagePercentage: usagePercentage ?? this.usagePercentage,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      categoryBreakdown:
          categoryBreakdown ??
          this.categoryBreakdown.map((e0) => e0.copyWith()).toList(),
    );
  }
}
