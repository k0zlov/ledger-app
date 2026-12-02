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

abstract class MonthPeriod
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MonthPeriod._({
    required this.month,
    required this.year,
  });

  factory MonthPeriod({
    required int month,
    required int year,
  }) = _MonthPeriodImpl;

  factory MonthPeriod.fromJson(Map<String, dynamic> jsonSerialization) {
    return MonthPeriod(
      month: jsonSerialization['month'] as int,
      year: jsonSerialization['year'] as int,
    );
  }

  int month;

  int year;

  /// Returns a shallow copy of this [MonthPeriod]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MonthPeriod copyWith({
    int? month,
    int? year,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MonthPeriod',
      'month': month,
      'year': year,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MonthPeriod',
      'month': month,
      'year': year,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _MonthPeriodImpl extends MonthPeriod {
  _MonthPeriodImpl({
    required int month,
    required int year,
  }) : super._(
         month: month,
         year: year,
       );

  /// Returns a shallow copy of this [MonthPeriod]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MonthPeriod copyWith({
    int? month,
    int? year,
  }) {
    return MonthPeriod(
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}
