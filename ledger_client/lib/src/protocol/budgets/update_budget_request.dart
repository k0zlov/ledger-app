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

abstract class UpdateBudgetRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UpdateBudgetRequest._({required this.amount});

  factory UpdateBudgetRequest({required int amount}) = _UpdateBudgetRequestImpl;

  factory UpdateBudgetRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return UpdateBudgetRequest(amount: jsonSerialization['amount'] as int);
  }

  int amount;

  /// Returns a shallow copy of this [UpdateBudgetRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UpdateBudgetRequest copyWith({int? amount});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UpdateBudgetRequest',
      'amount': amount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UpdateBudgetRequest',
      'amount': amount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UpdateBudgetRequestImpl extends UpdateBudgetRequest {
  _UpdateBudgetRequestImpl({required int amount}) : super._(amount: amount);

  /// Returns a shallow copy of this [UpdateBudgetRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UpdateBudgetRequest copyWith({int? amount}) {
    return UpdateBudgetRequest(amount: amount ?? this.amount);
  }
}
