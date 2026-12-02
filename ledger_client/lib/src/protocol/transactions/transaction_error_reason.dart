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

enum TransactionErrorReason implements _isc.SerializableModel {
  invalidInput,
  notFound,
  invalidReference,
  archivedReference,
  categoryMismatch,
  invalidTransfer,
  balanceOutOfRange;

  static TransactionErrorReason fromJson(String name) {
    switch (name) {
      case 'invalidInput':
        return TransactionErrorReason.invalidInput;
      case 'notFound':
        return TransactionErrorReason.notFound;
      case 'invalidReference':
        return TransactionErrorReason.invalidReference;
      case 'archivedReference':
        return TransactionErrorReason.archivedReference;
      case 'categoryMismatch':
        return TransactionErrorReason.categoryMismatch;
      case 'invalidTransfer':
        return TransactionErrorReason.invalidTransfer;
      case 'balanceOutOfRange':
        return TransactionErrorReason.balanceOutOfRange;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "TransactionErrorReason"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
