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
import '../transactions/transaction_sort.dart' as _iu854hkx;
import '../transactions/transaction_type.dart' as _igem0ql0;

abstract class TransactionFilter
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TransactionFilter._({
    this.search,
    this.type,
    this.accountId,
    this.categoryId,
    this.startDate,
    this.endDate,
    _iu854hkx.TransactionSort? sort,
    int? offset,
    int? limit,
  }) : sort = sort ?? _iu854hkx.TransactionSort.dateDescending,
       offset = offset ?? 0,
       limit = limit ?? 20;

  factory TransactionFilter({
    String? search,
    _igem0ql0.TransactionType? type,
    int? accountId,
    int? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    _iu854hkx.TransactionSort? sort,
    int? offset,
    int? limit,
  }) = _TransactionFilterImpl;

  factory TransactionFilter.fromJson(Map<String, dynamic> jsonSerialization) {
    return TransactionFilter(
      search: jsonSerialization['search'] as String?,
      type: jsonSerialization['type'] == null
          ? null
          : _igem0ql0.TransactionType.fromJson(
              (jsonSerialization['type'] as String),
            ),
      accountId: jsonSerialization['accountId'] as int?,
      categoryId: jsonSerialization['categoryId'] as int?,
      startDate: jsonSerialization['startDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startDate']),
      endDate: jsonSerialization['endDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endDate']),
      sort: jsonSerialization['sort'] == null
          ? null
          : _iu854hkx.TransactionSort.fromJson(
              (jsonSerialization['sort'] as String),
            ),
      offset: jsonSerialization['offset'] as int?,
      limit: jsonSerialization['limit'] as int?,
    );
  }

  String? search;

  _igem0ql0.TransactionType? type;

  int? accountId;

  int? categoryId;

  DateTime? startDate;

  DateTime? endDate;

  _iu854hkx.TransactionSort sort;

  int offset;

  int limit;

  /// Returns a shallow copy of this [TransactionFilter]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TransactionFilter copyWith({
    String? search,
    _igem0ql0.TransactionType? type,
    int? accountId,
    int? categoryId,
    DateTime? startDate = const _isc.$UndefinedDateTime(),
    DateTime? endDate = const _isc.$UndefinedDateTime(),
    _iu854hkx.TransactionSort? sort,
    int? offset,
    int? limit,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TransactionFilter',
      if (search != null) 'search': search,
      if (type != null) 'type': type?.toJson(),
      if (accountId != null) 'accountId': accountId,
      if (categoryId != null) 'categoryId': categoryId,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      'sort': sort.toJson(),
      'offset': offset,
      'limit': limit,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TransactionFilter',
      if (search != null) 'search': search,
      if (type != null) 'type': type?.toJson(),
      if (accountId != null) 'accountId': accountId,
      if (categoryId != null) 'categoryId': categoryId,
      if (startDate != null) 'startDate': startDate?.toJson(),
      if (endDate != null) 'endDate': endDate?.toJson(),
      'sort': sort.toJson(),
      'offset': offset,
      'limit': limit,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TransactionFilterImpl extends TransactionFilter {
  _TransactionFilterImpl({
    String? search,
    _igem0ql0.TransactionType? type,
    int? accountId,
    int? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    _iu854hkx.TransactionSort? sort,
    int? offset,
    int? limit,
  }) : super._(
         search: search,
         type: type,
         accountId: accountId,
         categoryId: categoryId,
         startDate: startDate,
         endDate: endDate,
         sort: sort,
         offset: offset,
         limit: limit,
       );

  /// Returns a shallow copy of this [TransactionFilter]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TransactionFilter copyWith({
    Object? search = _Undefined,
    Object? type = _Undefined,
    Object? accountId = _Undefined,
    Object? categoryId = _Undefined,
    DateTime? startDate = const _isc.$UndefinedDateTime(),
    DateTime? endDate = const _isc.$UndefinedDateTime(),
    _iu854hkx.TransactionSort? sort,
    int? offset,
    int? limit,
  }) {
    return TransactionFilter(
      search: search is String? ? search : this.search,
      type: type is _igem0ql0.TransactionType? ? type : this.type,
      accountId: accountId is int? ? accountId : this.accountId,
      categoryId: categoryId is int? ? categoryId : this.categoryId,
      startDate: startDate is _isc.UndefinedSentinel
          ? this.startDate
          : startDate,
      endDate: endDate is _isc.UndefinedSentinel ? this.endDate : endDate,
      sort: sort ?? this.sort,
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }
}
