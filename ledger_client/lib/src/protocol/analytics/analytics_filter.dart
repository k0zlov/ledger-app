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

abstract class AnalyticsFilter
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AnalyticsFilter._({
    required this.period,
    this.accountId,
  });

  factory AnalyticsFilter({
    required _iirqchlt.MonthPeriod period,
    int? accountId,
  }) = _AnalyticsFilterImpl;

  factory AnalyticsFilter.fromJson(Map<String, dynamic> jsonSerialization) {
    return AnalyticsFilter(
      period: _in6igp5l.Protocol().deserialize<_iirqchlt.MonthPeriod>(
        jsonSerialization['period'],
      ),
      accountId: jsonSerialization['accountId'] as int?,
    );
  }

  _iirqchlt.MonthPeriod period;

  int? accountId;

  /// Returns a shallow copy of this [AnalyticsFilter]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AnalyticsFilter copyWith({
    _iirqchlt.MonthPeriod? period,
    int? accountId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AnalyticsFilter',
      'period': period.toJson(),
      if (accountId != null) 'accountId': accountId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AnalyticsFilter',
      'period': period.toJsonForProtocol(),
      if (accountId != null) 'accountId': accountId,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AnalyticsFilterImpl extends AnalyticsFilter {
  _AnalyticsFilterImpl({
    required _iirqchlt.MonthPeriod period,
    int? accountId,
  }) : super._(
         period: period,
         accountId: accountId,
       );

  /// Returns a shallow copy of this [AnalyticsFilter]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AnalyticsFilter copyWith({
    _iirqchlt.MonthPeriod? period,
    Object? accountId = _Undefined,
  }) {
    return AnalyticsFilter(
      period: period ?? this.period.copyWith(),
      accountId: accountId is int? ? accountId : this.accountId,
    );
  }
}
