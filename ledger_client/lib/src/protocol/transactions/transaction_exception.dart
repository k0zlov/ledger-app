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
import '../transactions/transaction_error_reason.dart' as _ij6vyqjt;

abstract class TransactionException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  TransactionException._({
    required this.reason,
    required this.message,
    this.field,
  });

  factory TransactionException({
    required _ij6vyqjt.TransactionErrorReason reason,
    required String message,
    String? field,
  }) = _TransactionExceptionImpl;

  factory TransactionException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return TransactionException(
      reason: _ij6vyqjt.TransactionErrorReason.fromJson(
        (jsonSerialization['reason'] as String),
      ),
      message: jsonSerialization['message'] as String,
      field: jsonSerialization['field'] as String?,
    );
  }

  _ij6vyqjt.TransactionErrorReason reason;

  String message;

  String? field;

  /// Returns a shallow copy of this [TransactionException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TransactionException copyWith({
    _ij6vyqjt.TransactionErrorReason? reason,
    String? message,
    String? field,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TransactionException',
      'reason': reason.toJson(),
      'message': message,
      if (field != null) 'field': field,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TransactionException',
      'reason': reason.toJson(),
      'message': message,
      if (field != null) 'field': field,
    };
  }

  @override
  String toString() {
    return 'TransactionException(reason: $reason, message: $message, field: $field)';
  }
}

class _Undefined {}

class _TransactionExceptionImpl extends TransactionException {
  _TransactionExceptionImpl({
    required _ij6vyqjt.TransactionErrorReason reason,
    required String message,
    String? field,
  }) : super._(
         reason: reason,
         message: message,
         field: field,
       );

  /// Returns a shallow copy of this [TransactionException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TransactionException copyWith({
    _ij6vyqjt.TransactionErrorReason? reason,
    String? message,
    Object? field = _Undefined,
  }) {
    return TransactionException(
      reason: reason ?? this.reason,
      message: message ?? this.message,
      field: field is String? ? field : this.field,
    );
  }
}
