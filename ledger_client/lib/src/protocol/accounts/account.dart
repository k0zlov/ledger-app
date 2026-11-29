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

abstract class Account
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Account._({
    this.id,
    required this.authUserId,
    required this.name,
    required this.type,
    int? initialBalance,
    required this.icon,
    required this.color,
    bool? isArchived,
    required this.createdAt,
    required this.updatedAt,
  }) : initialBalance = initialBalance ?? 0,
       isArchived = isArchived ?? false;

  factory Account({
    int? id,
    required _isc.UuidValue authUserId,
    required String name,
    required _i7haxbcj.AccountType type,
    int? initialBalance,
    required String icon,
    required String color,
    bool? isArchived,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _AccountImpl;

  factory Account.fromJson(Map<String, dynamic> jsonSerialization) {
    return Account(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      name: jsonSerialization['name'] as String,
      type: _i7haxbcj.AccountType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      initialBalance: jsonSerialization['initialBalance'] as int?,
      icon: jsonSerialization['icon'] as String,
      color: jsonSerialization['color'] as String,
      isArchived: jsonSerialization['isArchived'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isArchived']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  String name;

  _i7haxbcj.AccountType type;

  int initialBalance;

  String icon;

  String color;

  bool isArchived;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Account]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Account copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    String? name,
    _i7haxbcj.AccountType? type,
    int? initialBalance,
    String? icon,
    String? color,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Account',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'name': name,
      'type': type.toJson(),
      'initialBalance': initialBalance,
      'icon': icon,
      'color': color,
      'isArchived': isArchived,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Account',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'name': name,
      'type': type.toJson(),
      'initialBalance': initialBalance,
      'icon': icon,
      'color': color,
      'isArchived': isArchived,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AccountImpl extends Account {
  _AccountImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required String name,
    required _i7haxbcj.AccountType type,
    int? initialBalance,
    required String icon,
    required String color,
    bool? isArchived,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         name: name,
         type: type,
         initialBalance: initialBalance,
         icon: icon,
         color: color,
         isArchived: isArchived,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Account]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Account copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    String? name,
    _i7haxbcj.AccountType? type,
    int? initialBalance,
    String? icon,
    String? color,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
