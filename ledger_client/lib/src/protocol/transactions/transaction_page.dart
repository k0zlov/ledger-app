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
import '../transactions/transaction_details.dart' as _ibdhm55m;

abstract class TransactionPage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TransactionPage._({
    required this.items,
    required this.totalCount,
    required this.hasMore,
  });

  factory TransactionPage({
    required List<_ibdhm55m.TransactionDetails> items,
    required int totalCount,
    required bool hasMore,
  }) = _TransactionPageImpl;

  factory TransactionPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return TransactionPage(
      items: _in6igp5l.Protocol()
          .deserialize<List<_ibdhm55m.TransactionDetails>>(
            jsonSerialization['items'],
          ),
      totalCount: jsonSerialization['totalCount'] as int,
      hasMore: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_ibdhm55m.TransactionDetails> items;

  int totalCount;

  bool hasMore;

  /// Returns a shallow copy of this [TransactionPage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TransactionPage copyWith({
    List<_ibdhm55m.TransactionDetails>? items,
    int? totalCount,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TransactionPage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'totalCount': totalCount,
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TransactionPage',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'totalCount': totalCount,
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _TransactionPageImpl extends TransactionPage {
  _TransactionPageImpl({
    required List<_ibdhm55m.TransactionDetails> items,
    required int totalCount,
    required bool hasMore,
  }) : super._(
         items: items,
         totalCount: totalCount,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [TransactionPage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TransactionPage copyWith({
    List<_ibdhm55m.TransactionDetails>? items,
    int? totalCount,
    bool? hasMore,
  }) {
    return TransactionPage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
