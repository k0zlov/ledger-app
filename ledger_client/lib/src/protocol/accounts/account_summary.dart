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

abstract class AccountSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AccountSummary._({
    required this.account,
    required this.balance,
  });

  factory AccountSummary({
    required _ijs1hrmc.Account account,
    required int balance,
  }) = _AccountSummaryImpl;

  factory AccountSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return AccountSummary(
      account: _in6igp5l.Protocol().deserialize<_ijs1hrmc.Account>(
        jsonSerialization['account'],
      ),
      balance: jsonSerialization['balance'] as int,
    );
  }

  _ijs1hrmc.Account account;

  int balance;

  /// Returns a shallow copy of this [AccountSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AccountSummary copyWith({
    _ijs1hrmc.Account? account,
    int? balance,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AccountSummary',
      'account': account.toJson(),
      'balance': balance,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AccountSummary',
      'account': account.toJsonForProtocol(),
      'balance': balance,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AccountSummaryImpl extends AccountSummary {
  _AccountSummaryImpl({
    required _ijs1hrmc.Account account,
    required int balance,
  }) : super._(
         account: account,
         balance: balance,
       );

  /// Returns a shallow copy of this [AccountSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AccountSummary copyWith({
    _ijs1hrmc.Account? account,
    int? balance,
  }) {
    return AccountSummary(
      account: account ?? this.account.copyWith(),
      balance: balance ?? this.balance,
    );
  }
}
