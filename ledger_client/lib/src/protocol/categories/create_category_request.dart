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
import '../categories/category_type.dart' as _ifqjr5zq;

abstract class CreateCategoryRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreateCategoryRequest._({
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  factory CreateCategoryRequest({
    required String name,
    required _ifqjr5zq.CategoryType type,
    required String icon,
    required String color,
  }) = _CreateCategoryRequestImpl;

  factory CreateCategoryRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CreateCategoryRequest(
      name: jsonSerialization['name'] as String,
      type: _ifqjr5zq.CategoryType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      icon: jsonSerialization['icon'] as String,
      color: jsonSerialization['color'] as String,
    );
  }

  String name;

  _ifqjr5zq.CategoryType type;

  String icon;

  String color;

  /// Returns a shallow copy of this [CreateCategoryRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreateCategoryRequest copyWith({
    String? name,
    _ifqjr5zq.CategoryType? type,
    String? icon,
    String? color,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreateCategoryRequest',
      'name': name,
      'type': type.toJson(),
      'icon': icon,
      'color': color,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreateCategoryRequest',
      'name': name,
      'type': type.toJson(),
      'icon': icon,
      'color': color,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CreateCategoryRequestImpl extends CreateCategoryRequest {
  _CreateCategoryRequestImpl({
    required String name,
    required _ifqjr5zq.CategoryType type,
    required String icon,
    required String color,
  }) : super._(
         name: name,
         type: type,
         icon: icon,
         color: color,
       );

  /// Returns a shallow copy of this [CreateCategoryRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreateCategoryRequest copyWith({
    String? name,
    _ifqjr5zq.CategoryType? type,
    String? icon,
    String? color,
  }) {
    return CreateCategoryRequest(
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }
}
