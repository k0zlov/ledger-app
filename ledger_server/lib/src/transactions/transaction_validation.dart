import 'package:ledger_server/src/generated/protocol.dart';

Never invalidTransactionInput(String field, String message) =>
    throw TransactionException(
      reason: TransactionErrorReason.invalidInput,
      message: message,
      field: field,
    );

DateTime normalizeTransactionDay(DateTime value, String field) {
  if (value.year < 1 || value.year > 9999) {
    invalidTransactionInput(
      field,
      'Enter a calendar date between years 1 and 9999.',
    );
  }
  return DateTime.utc(value.year, value.month, value.day);
}
