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
import '../transactions/transaction_type.dart' as _igem0ql0;

abstract class LedgerTransaction
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerTransaction._({
    this.id,
    required this.authUserId,
    required this.accountId,
    this.destinationAccountId,
    this.categoryId,
    required this.type,
    required this.amount,
    this.description,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LedgerTransaction({
    int? id,
    required _isc.UuidValue authUserId,
    required int accountId,
    int? destinationAccountId,
    int? categoryId,
    required _igem0ql0.TransactionType type,
    required int amount,
    String? description,
    required DateTime date,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _LedgerTransactionImpl;

  factory LedgerTransaction.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerTransaction(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      accountId: jsonSerialization['accountId'] as int,
      destinationAccountId: jsonSerialization['destinationAccountId'] as int?,
      categoryId: jsonSerialization['categoryId'] as int?,
      type: _igem0ql0.TransactionType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      amount: jsonSerialization['amount'] as int,
      description: jsonSerialization['description'] as String?,
      date: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['date']),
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

  int accountId;

  int? destinationAccountId;

  int? categoryId;

  _igem0ql0.TransactionType type;

  int amount;

  String? description;

  DateTime date;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [LedgerTransaction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerTransaction copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    int? accountId,
    int? destinationAccountId,
    int? categoryId,
    _igem0ql0.TransactionType? type,
    int? amount,
    String? description,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerTransaction',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'accountId': accountId,
      if (destinationAccountId != null)
        'destinationAccountId': destinationAccountId,
      if (categoryId != null) 'categoryId': categoryId,
      'type': type.toJson(),
      'amount': amount,
      if (description != null) 'description': description,
      'date': date.toJson(),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerTransaction',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'accountId': accountId,
      if (destinationAccountId != null)
        'destinationAccountId': destinationAccountId,
      if (categoryId != null) 'categoryId': categoryId,
      'type': type.toJson(),
      'amount': amount,
      if (description != null) 'description': description,
      'date': date.toJson(),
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

class _LedgerTransactionImpl extends LedgerTransaction {
  _LedgerTransactionImpl({
    int? id,
    required _isc.UuidValue authUserId,
    required int accountId,
    int? destinationAccountId,
    int? categoryId,
    required _igem0ql0.TransactionType type,
    required int amount,
    String? description,
    required DateTime date,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         accountId: accountId,
         destinationAccountId: destinationAccountId,
         categoryId: categoryId,
         type: type,
         amount: amount,
         description: description,
         date: date,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [LedgerTransaction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerTransaction copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    int? accountId,
    Object? destinationAccountId = _Undefined,
    Object? categoryId = _Undefined,
    _igem0ql0.TransactionType? type,
    int? amount,
    Object? description = _Undefined,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LedgerTransaction(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      accountId: accountId ?? this.accountId,
      destinationAccountId: destinationAccountId is int?
          ? destinationAccountId
          : this.destinationAccountId,
      categoryId: categoryId is int? ? categoryId : this.categoryId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description is String? ? description : this.description,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
