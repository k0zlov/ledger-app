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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class FinancialSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  FinancialSummary._({
    required this.income,
    required this.expenses,
    required this.netCashFlow,
    required this.savingsRate,
  });

  factory FinancialSummary({
    required int income,
    required int expenses,
    required int netCashFlow,
    required double savingsRate,
  }) = _FinancialSummaryImpl;

  factory FinancialSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return FinancialSummary(
      income: jsonSerialization['income'] as int,
      expenses: jsonSerialization['expenses'] as int,
      netCashFlow: jsonSerialization['netCashFlow'] as int,
      savingsRate: (jsonSerialization['savingsRate'] as num).toDouble(),
    );
  }

  int income;

  int expenses;

  int netCashFlow;

  double savingsRate;

  /// Returns a shallow copy of this [FinancialSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  FinancialSummary copyWith({
    int? income,
    int? expenses,
    int? netCashFlow,
    double? savingsRate,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'FinancialSummary',
      'income': income,
      'expenses': expenses,
      'netCashFlow': netCashFlow,
      'savingsRate': savingsRate,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'FinancialSummary',
      'income': income,
      'expenses': expenses,
      'netCashFlow': netCashFlow,
      'savingsRate': savingsRate,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _FinancialSummaryImpl extends FinancialSummary {
  _FinancialSummaryImpl({
    required int income,
    required int expenses,
    required int netCashFlow,
    required double savingsRate,
  }) : super._(
         income: income,
         expenses: expenses,
         netCashFlow: netCashFlow,
         savingsRate: savingsRate,
       );

  /// Returns a shallow copy of this [FinancialSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  FinancialSummary copyWith({
    int? income,
    int? expenses,
    int? netCashFlow,
    double? savingsRate,
  }) {
    return FinancialSummary(
      income: income ?? this.income,
      expenses: expenses ?? this.expenses,
      netCashFlow: netCashFlow ?? this.netCashFlow,
      savingsRate: savingsRate ?? this.savingsRate,
    );
  }
}
