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
import '../accounts/account_type.dart' as _i7haxbcj;

abstract class UpdateAccountRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UpdateAccountRequest._({
    this.name,
    this.type,
    this.initialBalance,
    this.icon,
    this.color,
  });

  factory UpdateAccountRequest({
    String? name,
    _i7haxbcj.AccountType? type,
    int? initialBalance,
    String? icon,
    String? color,
  }) = _UpdateAccountRequestImpl;

  factory UpdateAccountRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return UpdateAccountRequest(
      name: jsonSerialization['name'] as String?,
      type: jsonSerialization['type'] == null
          ? null
          : _i7haxbcj.AccountType.fromJson(
              (jsonSerialization['type'] as String),
            ),
      initialBalance: jsonSerialization['initialBalance'] as int?,
      icon: jsonSerialization['icon'] as String?,
      color: jsonSerialization['color'] as String?,
    );
  }

  String? name;

  _i7haxbcj.AccountType? type;

  int? initialBalance;

  String? icon;

  String? color;

  /// Returns a shallow copy of this [UpdateAccountRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UpdateAccountRequest copyWith({
    String? name,
    _i7haxbcj.AccountType? type,
    int? initialBalance,
    String? icon,
    String? color,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UpdateAccountRequest',
      if (name != null) 'name': name,
      if (type != null) 'type': type?.toJson(),
      if (initialBalance != null) 'initialBalance': initialBalance,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UpdateAccountRequest',
      if (name != null) 'name': name,
      if (type != null) 'type': type?.toJson(),
      if (initialBalance != null) 'initialBalance': initialBalance,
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

class _UpdateAccountRequestImpl extends UpdateAccountRequest {
  _UpdateAccountRequestImpl({
    String? name,
    _i7haxbcj.AccountType? type,
    int? initialBalance,
    String? icon,
    String? color,
  }) : super._(
         name: name,
         type: type,
         initialBalance: initialBalance,
         icon: icon,
         color: color,
       );

  /// Returns a shallow copy of this [UpdateAccountRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UpdateAccountRequest copyWith({
    Object? name = _Undefined,
    Object? type = _Undefined,
    Object? initialBalance = _Undefined,
    Object? icon = _Undefined,
    Object? color = _Undefined,
  }) {
    return UpdateAccountRequest(
      name: name is String? ? name : this.name,
      type: type is _i7haxbcj.AccountType? ? type : this.type,
      initialBalance: initialBalance is int?
          ? initialBalance
          : this.initialBalance,
      icon: icon is String? ? icon : this.icon,
      color: color is String? ? color : this.color,
    );
  }
}
