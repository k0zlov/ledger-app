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
import '../categories/category_error_reason.dart' as _i9v78y00;

abstract class CategoryException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  CategoryException._({
    required this.reason,
    required this.message,
    this.field,
  });

  factory CategoryException({
    required _i9v78y00.CategoryErrorReason reason,
    required String message,
    String? field,
  }) = _CategoryExceptionImpl;

  factory CategoryException.fromJson(Map<String, dynamic> jsonSerialization) {
    return CategoryException(
      reason: _i9v78y00.CategoryErrorReason.fromJson(
        (jsonSerialization['reason'] as String),
      ),
      message: jsonSerialization['message'] as String,
      field: jsonSerialization['field'] as String?,
    );
  }

  _i9v78y00.CategoryErrorReason reason;

  String message;

  String? field;

  /// Returns a shallow copy of this [CategoryException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CategoryException copyWith({
    _i9v78y00.CategoryErrorReason? reason,
    String? message,
    String? field,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CategoryException',
      'reason': reason.toJson(),
      'message': message,
      if (field != null) 'field': field,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CategoryException',
      'reason': reason.toJson(),
      'message': message,
      if (field != null) 'field': field,
    };
  }

  @override
  String toString() {
    return 'CategoryException(reason: $reason, message: $message, field: $field)';
  }
}

class _Undefined {}

class _CategoryExceptionImpl extends CategoryException {
  _CategoryExceptionImpl({
    required _i9v78y00.CategoryErrorReason reason,
    required String message,
    String? field,
  }) : super._(
         reason: reason,
         message: message,
         field: field,
       );

  /// Returns a shallow copy of this [CategoryException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CategoryException copyWith({
    _i9v78y00.CategoryErrorReason? reason,
    String? message,
    Object? field = _Undefined,
  }) {
    return CategoryException(
      reason: reason ?? this.reason,
      message: message ?? this.message,
      field: field is String? ? field : this.field,
    );
  }
}
