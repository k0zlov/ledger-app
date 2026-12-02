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

abstract class CreateBudgetRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreateBudgetRequest._({
    required this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
  });

  factory CreateBudgetRequest({
    required int categoryId,
    required int amount,
    required int month,
    required int year,
  }) = _CreateBudgetRequestImpl;

  factory CreateBudgetRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return CreateBudgetRequest(
      categoryId: jsonSerialization['categoryId'] as int,
      amount: jsonSerialization['amount'] as int,
      month: jsonSerialization['month'] as int,
      year: jsonSerialization['year'] as int,
    );
  }

  int categoryId;

  int amount;

  int month;

  int year;

  /// Returns a shallow copy of this [CreateBudgetRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreateBudgetRequest copyWith({
    int? categoryId,
    int? amount,
    int? month,
    int? year,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreateBudgetRequest',
      'categoryId': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreateBudgetRequest',
      'categoryId': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CreateBudgetRequestImpl extends CreateBudgetRequest {
  _CreateBudgetRequestImpl({
    required int categoryId,
    required int amount,
    required int month,
    required int year,
  }) : super._(
         categoryId: categoryId,
         amount: amount,
         month: month,
         year: year,
       );

  /// Returns a shallow copy of this [CreateBudgetRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreateBudgetRequest copyWith({
    int? categoryId,
    int? amount,
    int? month,
    int? year,
  }) {
    return CreateBudgetRequest(
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}
