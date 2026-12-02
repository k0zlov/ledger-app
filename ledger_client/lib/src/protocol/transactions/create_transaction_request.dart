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

abstract class CreateTransactionRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CreateTransactionRequest._({
    required this.type,
    required this.accountId,
    this.destinationAccountId,
    this.categoryId,
    required this.amount,
    this.description,
    required this.date,
  });

  factory CreateTransactionRequest({
    required _igem0ql0.TransactionType type,
    required int accountId,
    int? destinationAccountId,
    int? categoryId,
    required int amount,
    String? description,
    required DateTime date,
  }) = _CreateTransactionRequestImpl;

  factory CreateTransactionRequest.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CreateTransactionRequest(
      type: _igem0ql0.TransactionType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      accountId: jsonSerialization['accountId'] as int,
      destinationAccountId: jsonSerialization['destinationAccountId'] as int?,
      categoryId: jsonSerialization['categoryId'] as int?,
      amount: jsonSerialization['amount'] as int,
      description: jsonSerialization['description'] as String?,
      date: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['date']),
    );
  }

  _igem0ql0.TransactionType type;

  int accountId;

  int? destinationAccountId;

  int? categoryId;

  int amount;

  String? description;

  DateTime date;

  /// Returns a shallow copy of this [CreateTransactionRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CreateTransactionRequest copyWith({
    _igem0ql0.TransactionType? type,
    int? accountId,
    int? destinationAccountId,
    int? categoryId,
    int? amount,
    String? description,
    DateTime? date,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CreateTransactionRequest',
      'type': type.toJson(),
      'accountId': accountId,
      if (destinationAccountId != null)
        'destinationAccountId': destinationAccountId,
      if (categoryId != null) 'categoryId': categoryId,
      'amount': amount,
      if (description != null) 'description': description,
      'date': date.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CreateTransactionRequest',
      'type': type.toJson(),
      'accountId': accountId,
      if (destinationAccountId != null)
        'destinationAccountId': destinationAccountId,
      if (categoryId != null) 'categoryId': categoryId,
      'amount': amount,
      if (description != null) 'description': description,
      'date': date.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CreateTransactionRequestImpl extends CreateTransactionRequest {
  _CreateTransactionRequestImpl({
    required _igem0ql0.TransactionType type,
    required int accountId,
    int? destinationAccountId,
    int? categoryId,
    required int amount,
    String? description,
    required DateTime date,
  }) : super._(
         type: type,
         accountId: accountId,
         destinationAccountId: destinationAccountId,
         categoryId: categoryId,
         amount: amount,
         description: description,
         date: date,
       );

  /// Returns a shallow copy of this [CreateTransactionRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CreateTransactionRequest copyWith({
    _igem0ql0.TransactionType? type,
    int? accountId,
    Object? destinationAccountId = _Undefined,
    Object? categoryId = _Undefined,
    int? amount,
    Object? description = _Undefined,
    DateTime? date,
  }) {
    return CreateTransactionRequest(
      type: type ?? this.type,
      accountId: accountId ?? this.accountId,
      destinationAccountId: destinationAccountId is int?
          ? destinationAccountId
          : this.destinationAccountId,
      categoryId: categoryId is int? ? categoryId : this.categoryId,
      amount: amount ?? this.amount,
      description: description is String? ? description : this.description,
      date: date ?? this.date,
    );
  }
}
