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
import 'package:ledger_server/src/generated/protocol.dart' as _ibvhzkxk;
import 'package:serverpod/serverpod.dart' as _is;
import '../categories/category.dart' as _igagfyw0;

abstract class CategoryBreakdown
    implements _is.SerializableModel, _is.ProtocolSerialization {
  CategoryBreakdown._({
    required this.category,
    required this.amount,
    required this.percentage,
  });

  factory CategoryBreakdown({
    required _igagfyw0.Category category,
    required int amount,
    required double percentage,
  }) = _CategoryBreakdownImpl;

  factory CategoryBreakdown.fromJson(Map<String, dynamic> jsonSerialization) {
    return CategoryBreakdown(
      category: _ibvhzkxk.Protocol().deserialize<_igagfyw0.Category>(
        jsonSerialization['category'],
      ),
      amount: jsonSerialization['amount'] as int,
      percentage: (jsonSerialization['percentage'] as num).toDouble(),
    );
  }

  _igagfyw0.Category category;

  int amount;

  double percentage;

  /// Returns a shallow copy of this [CategoryBreakdown]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CategoryBreakdown copyWith({
    _igagfyw0.Category? category,
    int? amount,
    double? percentage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CategoryBreakdown',
      'category': category.toJson(),
      'amount': amount,
      'percentage': percentage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CategoryBreakdown',
      'category': category.toJsonForProtocol(),
      'amount': amount,
      'percentage': percentage,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _CategoryBreakdownImpl extends CategoryBreakdown {
  _CategoryBreakdownImpl({
    required _igagfyw0.Category category,
    required int amount,
    required double percentage,
  }) : super._(
         category: category,
         amount: amount,
         percentage: percentage,
       );

  /// Returns a shallow copy of this [CategoryBreakdown]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CategoryBreakdown copyWith({
    _igagfyw0.Category? category,
    int? amount,
    double? percentage,
  }) {
    return CategoryBreakdown(
      category: category ?? this.category.copyWith(),
      amount: amount ?? this.amount,
      percentage: percentage ?? this.percentage,
    );
  }
}
