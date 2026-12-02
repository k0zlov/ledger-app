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
import 'package:ledger_client/src/protocol/protocol.dart' as _in6igp5l;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../accounts/account.dart' as _ijs1hrmc;
import '../categories/category.dart' as _igagfyw0;
import '../transactions/ledger_transaction.dart' as _indf1vtv;

abstract class TransactionDetails
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TransactionDetails._({
    required this.transaction,
    required this.account,
    this.destinationAccount,
    this.category,
  });

  factory TransactionDetails({
    required _indf1vtv.LedgerTransaction transaction,
    required _ijs1hrmc.Account account,
    _ijs1hrmc.Account? destinationAccount,
    _igagfyw0.Category? category,
  }) = _TransactionDetailsImpl;

  factory TransactionDetails.fromJson(Map<String, dynamic> jsonSerialization) {
    return TransactionDetails(
      transaction: _in6igp5l.Protocol()
          .deserialize<_indf1vtv.LedgerTransaction>(
            jsonSerialization['transaction'],
          ),
      account: _in6igp5l.Protocol().deserialize<_ijs1hrmc.Account>(
        jsonSerialization['account'],
      ),
      destinationAccount: jsonSerialization['destinationAccount'] == null
          ? null
          : _in6igp5l.Protocol().deserialize<_ijs1hrmc.Account>(
              jsonSerialization['destinationAccount'],
            ),
      category: jsonSerialization['category'] == null
          ? null
          : _in6igp5l.Protocol().deserialize<_igagfyw0.Category>(
              jsonSerialization['category'],
            ),
    );
  }

  _indf1vtv.LedgerTransaction transaction;

  _ijs1hrmc.Account account;

  _ijs1hrmc.Account? destinationAccount;

  _igagfyw0.Category? category;

  /// Returns a shallow copy of this [TransactionDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TransactionDetails copyWith({
    _indf1vtv.LedgerTransaction? transaction,
    _ijs1hrmc.Account? account,
    _ijs1hrmc.Account? destinationAccount =
        const _UndefinedTransactionDetails$destinationAccount(),
    _igagfyw0.Category? category =
        const _UndefinedTransactionDetails$category(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TransactionDetails',
      'transaction': transaction.toJson(),
      'account': account.toJson(),
      if (destinationAccount != null)
        'destinationAccount': destinationAccount?.toJson(),
      if (category != null) 'category': category?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TransactionDetails',
      'transaction': transaction.toJsonForProtocol(),
      'account': account.toJsonForProtocol(),
      if (destinationAccount != null)
        'destinationAccount': destinationAccount?.toJsonForProtocol(),
      if (category != null) 'category': category?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedTransactionDetails$destinationAccount
    extends _isc.UndefinedSentinel
    implements _ijs1hrmc.Account {
  const _UndefinedTransactionDetails$destinationAccount();
}

class _UndefinedTransactionDetails$category extends _isc.UndefinedSentinel
    implements _igagfyw0.Category {
  const _UndefinedTransactionDetails$category();
}

class _TransactionDetailsImpl extends TransactionDetails {
  _TransactionDetailsImpl({
    required _indf1vtv.LedgerTransaction transaction,
    required _ijs1hrmc.Account account,
    _ijs1hrmc.Account? destinationAccount,
    _igagfyw0.Category? category,
  }) : super._(
         transaction: transaction,
         account: account,
         destinationAccount: destinationAccount,
         category: category,
       );

  /// Returns a shallow copy of this [TransactionDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TransactionDetails copyWith({
    _indf1vtv.LedgerTransaction? transaction,
    _ijs1hrmc.Account? account,
    _ijs1hrmc.Account? destinationAccount =
        const _UndefinedTransactionDetails$destinationAccount(),
    _igagfyw0.Category? category =
        const _UndefinedTransactionDetails$category(),
  }) {
    return TransactionDetails(
      transaction: transaction ?? this.transaction.copyWith(),
      account: account ?? this.account.copyWith(),
      destinationAccount: destinationAccount is _isc.UndefinedSentinel
          ? this.destinationAccount?.copyWith()
          : destinationAccount,
      category: category is _isc.UndefinedSentinel
          ? this.category?.copyWith()
          : category,
    );
  }
}
