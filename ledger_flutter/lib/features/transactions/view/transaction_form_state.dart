import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/transactions/domain/get_transaction_references_use_case.dart';
import 'package:ledger_client/ledger_client.dart';

@immutable
final class TransactionFormState extends Equatable {
  const TransactionFormState({
    required this.date,
    this.type = TransactionType.expense,
    this.accountId,
    this.destinationAccountId,
    this.categoryId,
    this.amount,
    this.description = '',
    this.original,
    this.references,
    this.loading = true,
    this.submitting = false,
    this.errors = const {},
    this.failure,
    this.referenceFailure,
  });

  final DateTime date;
  final TransactionType type;
  final int? accountId;
  final int? destinationAccountId;
  final int? categoryId;
  final int? amount;
  final String description;
  final TransactionDetails? original;
  final TransactionReferences? references;
  final bool loading;
  final bool submitting;
  final Map<String, String> errors;
  final Failure? failure;
  final Failure? referenceFailure;

  static const _unchanged = Object();

  TransactionFormState copyWith({
    DateTime? date,
    TransactionType? type,
    Object? accountId = _unchanged,
    Object? destinationAccountId = _unchanged,
    Object? categoryId = _unchanged,
    Object? amount = _unchanged,
    String? description,
    TransactionReferences? references,
    Object? referenceFailure = _unchanged,
    bool? loading,
    bool? submitting,
    Map<String, String> errors = const {},
    Failure? failure,
  }) => TransactionFormState(
    date: date ?? this.date,
    type: type ?? this.type,
    accountId: identical(accountId, _unchanged)
        ? this.accountId
        : accountId as int?,
    destinationAccountId: identical(destinationAccountId, _unchanged)
        ? this.destinationAccountId
        : destinationAccountId as int?,
    categoryId: identical(categoryId, _unchanged)
        ? this.categoryId
        : categoryId as int?,
    amount: identical(amount, _unchanged) ? this.amount : amount as int?,
    description: description ?? this.description,
    original: original,
    references: references ?? this.references,
    referenceFailure: identical(referenceFailure, _unchanged)
        ? this.referenceFailure
        : referenceFailure as Failure?,
    loading: loading ?? this.loading,
    submitting: submitting ?? this.submitting,
    errors: errors,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    date,
    type,
    accountId,
    destinationAccountId,
    categoryId,
    amount,
    description,
    original,
    references,
    loading,
    submitting,
    errors,
    failure,
    referenceFailure,
  ];
}
