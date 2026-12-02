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

enum BudgetErrorReason implements _isc.SerializableModel {
  invalidInput,
  notFound,
  invalidCategory,
  archivedCategory,
  duplicateBudget,
  amountOutOfRange;

  static BudgetErrorReason fromJson(String name) {
    switch (name) {
      case 'invalidInput':
        return BudgetErrorReason.invalidInput;
      case 'notFound':
        return BudgetErrorReason.notFound;
      case 'invalidCategory':
        return BudgetErrorReason.invalidCategory;
      case 'archivedCategory':
        return BudgetErrorReason.archivedCategory;
      case 'duplicateBudget':
        return BudgetErrorReason.duplicateBudget;
      case 'amountOutOfRange':
        return BudgetErrorReason.amountOutOfRange;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "BudgetErrorReason"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
