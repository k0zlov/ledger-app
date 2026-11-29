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

abstract class Budget
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Budget._({
    this.id,
    required this.authUserId,
    required this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Budget({
    int? id,
    required _isc.UuidValue authUserId,
    required int categoryId,
    required int amount,
    required int month,
    required int year,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _BudgetImpl;

  factory Budget.fromJson(Map<String, dynamic> jsonSerialization) {
    return Budget(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      categoryId: jsonSerialization['categoryId'] as int,
      amount: jsonSerialization['amount'] as int,
      month: jsonSerialization['month'] as int,
      year: jsonSerialization['year'] as int,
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

  int categoryId;

  int amount;

  int month;

  int year;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Budget]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Budget copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    int? categoryId,
    int? amount,
    int? month,
    int? year,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Budget',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'categoryId': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Budget',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'categoryId': categoryId,
      'amount': amount,
      'month': month,
      'year': year,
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

class _BudgetImpl extends Budget {
  _BudgetImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required int categoryId,
    required int amount,
    required int month,
    required int year,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         categoryId: categoryId,
         amount: amount,
         month: month,
         year: year,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Budget]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Budget copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    int? categoryId,
    int? amount,
    int? month,
    int? year,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Budget(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      month: month ?? this.month,
      year: year ?? this.year,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
