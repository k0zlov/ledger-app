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

abstract class UpdateCategoryRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UpdateCategoryRequest._({
    this.name,
    this.icon,
    this.color,
  });

  factory UpdateCategoryRequest({
    String? name,
    String? icon,
    String? color,
  }) = _UpdateCategoryRequestImpl;

  factory UpdateCategoryRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return UpdateCategoryRequest(
      name: jsonSerialization['name'] as String?,
      icon: jsonSerialization['icon'] as String?,
      color: jsonSerialization['color'] as String?,
    );
  }

  String? name;

  String? icon;

  String? color;

  /// Returns a shallow copy of this [UpdateCategoryRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UpdateCategoryRequest copyWith({
    String? name,
    String? icon,
    String? color,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UpdateCategoryRequest',
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UpdateCategoryRequest',
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UpdateCategoryRequestImpl extends UpdateCategoryRequest {
  _UpdateCategoryRequestImpl({
    String? name,
    String? icon,
    String? color,
  }) : super._(
         name: name,
         icon: icon,
         color: color,
       );

  /// Returns a shallow copy of this [UpdateCategoryRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UpdateCategoryRequest copyWith({
    Object? name = _Undefined,
    Object? icon = _Undefined,
    Object? color = _Undefined,
  }) {
    return UpdateCategoryRequest(
      name: name is String? ? name : this.name,
      icon: icon is String? ? icon : this.icon,
      color: color is String? ? color : this.color,
    );
  }
}
