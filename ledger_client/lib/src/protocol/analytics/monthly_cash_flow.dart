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
import '../budgets/month_period.dart' as _iirqchlt;

abstract class MonthlyCashFlow
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MonthlyCashFlow._({
    required this.period,
    required this.income,
    required this.expenses,
    required this.netCashFlow,
  });

  factory MonthlyCashFlow({
    required _iirqchlt.MonthPeriod period,
    required int income,
    required int expenses,
    required int netCashFlow,
  }) = _MonthlyCashFlowImpl;

  factory MonthlyCashFlow.fromJson(Map<String, dynamic> jsonSerialization) {
    return MonthlyCashFlow(
      period: _in6igp5l.Protocol().deserialize<_iirqchlt.MonthPeriod>(
        jsonSerialization['period'],
      ),
      income: jsonSerialization['income'] as int,
      expenses: jsonSerialization['expenses'] as int,
      netCashFlow: jsonSerialization['netCashFlow'] as int,
    );
  }

  _iirqchlt.MonthPeriod period;

  int income;

  int expenses;

  int netCashFlow;

  /// Returns a shallow copy of this [MonthlyCashFlow]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MonthlyCashFlow copyWith({
    _iirqchlt.MonthPeriod? period,
    int? income,
    int? expenses,
    int? netCashFlow,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MonthlyCashFlow',
      'period': period.toJson(),
      'income': income,
      'expenses': expenses,
      'netCashFlow': netCashFlow,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MonthlyCashFlow',
      'period': period.toJsonForProtocol(),
      'income': income,
      'expenses': expenses,
      'netCashFlow': netCashFlow,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MonthlyCashFlowImpl extends MonthlyCashFlow {
  _MonthlyCashFlowImpl({
    required _iirqchlt.MonthPeriod period,
    required int income,
    required int expenses,
    required int netCashFlow,
  }) : super._(
         period: period,
         income: income,
         expenses: expenses,
         netCashFlow: netCashFlow,
       );

  /// Returns a shallow copy of this [MonthlyCashFlow]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MonthlyCashFlow copyWith({
    _iirqchlt.MonthPeriod? period,
    int? income,
    int? expenses,
    int? netCashFlow,
  }) {
    return MonthlyCashFlow(
      period: period ?? this.period.copyWith(),
      income: income ?? this.income,
      expenses: expenses ?? this.expenses,
      netCashFlow: netCashFlow ?? this.netCashFlow,
    );
  }
}
