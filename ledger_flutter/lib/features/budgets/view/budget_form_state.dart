import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

@immutable
final class BudgetFormState extends Equatable {
  const BudgetFormState({
    required this.period,
    this.original,
    this.categories = const [],
    this.categoryId,
    this.loading = true,
    this.submitting = false,
    this.loadFailure,
    this.failure,
    this.amountError,
    this.categoryError,
  });

  final MonthPeriod period;
  final BudgetSummary? original;
  final List<Category> categories;
  final int? categoryId;
  final bool loading;
  final bool submitting;
  final Failure? loadFailure;
  final Failure? failure;
  final String? amountError;
  final String? categoryError;

  bool get canEdit => !loading && !submitting && loadFailure == null;

  BudgetFormState editingState({
    bool submitting = false,
    int? categoryId,
    Failure? failure,
    String? amountError,
    String? categoryError,
  }) => BudgetFormState(
    period: period,
    original: original,
    categories: categories,
    categoryId: categoryId ?? this.categoryId,
    loading: false,
    submitting: submitting,
    failure: failure,
    amountError: amountError,
    categoryError: categoryError,
  );

  @override
  List<Object?> get props => [
    period.year,
    period.month,
    original,
    categories,
    categoryId,
    loading,
    submitting,
    loadFailure,
    failure,
    amountError,
    categoryError,
  ];
}
