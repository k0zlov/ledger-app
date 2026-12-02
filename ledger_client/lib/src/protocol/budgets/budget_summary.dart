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
import '../budgets/budget.dart' as _i8w11u5v;
import '../categories/category.dart' as _igagfyw0;

abstract class BudgetSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  BudgetSummary._({
    required this.budget,
    required this.category,
    required this.spent,
    required this.remaining,
    required this.usagePercentage,
  });

  factory BudgetSummary({
    required _i8w11u5v.Budget budget,
    required _igagfyw0.Category category,
    required int spent,
    required int remaining,
    required double usagePercentage,
  }) = _BudgetSummaryImpl;

  factory BudgetSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return BudgetSummary(
      budget: _in6igp5l.Protocol().deserialize<_i8w11u5v.Budget>(
        jsonSerialization['budget'],
      ),
      category: _in6igp5l.Protocol().deserialize<_igagfyw0.Category>(
        jsonSerialization['category'],
      ),
      spent: jsonSerialization['spent'] as int,
      remaining: jsonSerialization['remaining'] as int,
      usagePercentage: (jsonSerialization['usagePercentage'] as num).toDouble(),
    );
  }

  _i8w11u5v.Budget budget;

  _igagfyw0.Category category;

  int spent;

  int remaining;

  double usagePercentage;

  /// Returns a shallow copy of this [BudgetSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BudgetSummary copyWith({
    _i8w11u5v.Budget? budget,
    _igagfyw0.Category? category,
    int? spent,
    int? remaining,
    double? usagePercentage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BudgetSummary',
      'budget': budget.toJson(),
      'category': category.toJson(),
      'spent': spent,
      'remaining': remaining,
      'usagePercentage': usagePercentage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BudgetSummary',
      'budget': budget.toJsonForProtocol(),
      'category': category.toJsonForProtocol(),
      'spent': spent,
      'remaining': remaining,
      'usagePercentage': usagePercentage,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _BudgetSummaryImpl extends BudgetSummary {
  _BudgetSummaryImpl({
    required _i8w11u5v.Budget budget,
    required _igagfyw0.Category category,
    required int spent,
    required int remaining,
    required double usagePercentage,
  }) : super._(
         budget: budget,
         category: category,
         spent: spent,
         remaining: remaining,
         usagePercentage: usagePercentage,
       );

  /// Returns a shallow copy of this [BudgetSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  BudgetSummary copyWith({
    _i8w11u5v.Budget? budget,
    _igagfyw0.Category? category,
    int? spent,
    int? remaining,
    double? usagePercentage,
  }) {
    return BudgetSummary(
      budget: budget ?? this.budget.copyWith(),
      category: category ?? this.category.copyWith(),
      spent: spent ?? this.spent,
      remaining: remaining ?? this.remaining,
      usagePercentage: usagePercentage ?? this.usagePercentage,
    );
  }
}
