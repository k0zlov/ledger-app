import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/transactions/domain/get_transaction_references_use_case.dart';
import 'package:ledger/features/transactions/domain/transaction_use_cases.dart';
import 'package:ledger/features/transactions/view/transaction_form_state.dart';
import 'package:ledger_client/ledger_client.dart';

final class TransactionFormCubit extends Cubit<TransactionFormState> {
  TransactionFormCubit({
    required this._getTransaction,
    required this._getReferences,
    required this._create,
    required this._update,
    required this._delete,
    required this._onMutation,
    Stream<UuidValue>? referenceInvalidations,
    DateTime Function()? now,
  }) : super(
         TransactionFormState(
           date: LedgerCalendar.utcDay((now ?? DateTime.now)().toLocal()),
         ),
       ) {
    _referenceSubscription = referenceInvalidations?.listen((_) {
      _referencesDirty = true;
      unawaited(refreshReferences());
    });
  }

  final GetTransactionUseCase _getTransaction;
  final GetTransactionReferencesUseCase _getReferences;
  final CreateTransactionUseCase _create;
  final UpdateTransactionUseCase _update;
  final DeleteTransactionUseCase _delete;
  final void Function() _onMutation;
  StreamSubscription<UuidValue>? _referenceSubscription;
  bool _referencesDirty = false;
  bool _refreshingReferences = false;
  int? _id;
  bool _initialized = false;
  bool _loading = false;

  Future<void> initialize({int? id}) async {
    if (_initialized || isClosed) return;
    _initialized = true;
    _id = id;
    await retry();
  }

  Future<void> retry() async {
    if (isClosed || _loading || state.submitting || state.references != null) {
      return;
    }
    _loading = true;
    emit(state.copyWith(loading: true));
    final refsFuture = _getReferences(false);
    final id = _id;
    final details = id == null ? null : await _getTransaction(id);
    final refs = await refsFuture;
    _loading = false;
    if (isClosed) return;
    final failure =
        details?.getLeft().toNullable() ?? refs.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(loading: false, failure: failure));
      return;
    }
    final original = details?.getRight().toNullable();
    final transaction = original?.transaction;
    emit(
      TransactionFormState(
        date: transaction?.date ?? state.date,
        type: transaction?.type ?? state.type,
        accountId: transaction?.accountId,
        destinationAccountId: transaction?.destinationAccountId,
        categoryId: transaction?.categoryId,
        amount: transaction?.amount,
        description: transaction?.description ?? '',
        original: original,
        references: refs.getRight().toNullable(),
        loading: false,
      ),
    );
    if (_referencesDirty) await refreshReferences();
  }

  Future<void> refreshReferences() async {
    if (isClosed || _refreshingReferences || state.references == null) return;
    _referencesDirty = false;
    _refreshingReferences = true;
    final result = await _getReferences(false);
    _refreshingReferences = false;
    if (isClosed) return;
    emit(
      state.copyWith(
        references: result.getRight().toNullable(),
        referenceFailure: result.getLeft().toNullable(),
        failure: state.failure,
        errors: state.errors,
      ),
    );
    if (_referencesDirty) await refreshReferences();
  }

  @override
  Future<void> close() async {
    final cancellation = _referenceSubscription?.cancel();
    await super.close();
    await cancellation;
  }

  bool get _editable =>
      !isClosed &&
      !state.loading &&
      !state.submitting &&
      state.references != null;

  void setType(TransactionType type) {
    if (!_editable || type == state.type) return;
    emit(
      state.copyWith(type: type, categoryId: null, destinationAccountId: null),
    );
  }

  void setAmount(int? amount) {
    if (_editable) emit(state.copyWith(amount: amount));
  }

  void setAccount(int id) {
    if (_editable) emit(state.copyWith(accountId: id));
  }

  void setDestination(int id) {
    if (_editable) emit(state.copyWith(destinationAccountId: id));
  }

  void setCategory(int id) {
    if (_editable) emit(state.copyWith(categoryId: id));
  }

  void setDate(DateTime date) {
    if (_editable) emit(state.copyWith(date: LedgerCalendar.utcDay(date)));
  }

  void setDescription(String description) {
    if (_editable) emit(state.copyWith(description: description));
  }

  Future<bool> save() async {
    if (!_editable) return false;
    final draft = state;
    final errors = _validate(draft);
    if (errors.isNotEmpty) {
      emit(draft.copyWith(errors: Map.unmodifiable(errors)));
      return false;
    }

    emit(draft.copyWith(submitting: true));
    final transfer = draft.type == TransactionType.transfer;
    final text = draft.description.trim();
    final description = text.isEmpty ? null : text;
    final date = LedgerCalendar.utcDay(draft.date);
    final id = _id;
    final result = id == null
        ? await _create(
            CreateTransactionRequest(
              type: draft.type,
              accountId: draft.accountId!,
              destinationAccountId: transfer
                  ? draft.destinationAccountId
                  : null,
              categoryId: transfer ? null : draft.categoryId,
              amount: draft.amount!,
              description: description,
              date: date,
            ),
          )
        : await _update((
            id: id,
            request: UpdateTransactionRequest(
              type: draft.type,
              accountId: draft.accountId!,
              destinationAccountId: transfer
                  ? draft.destinationAccountId
                  : null,
              categoryId: transfer ? null : draft.categoryId,
              amount: draft.amount!,
              description: description,
              date: date,
            ),
          ));
    if (isClosed) return false;
    return result.match(_failed, (_) => _succeeded());
  }

  Future<bool> delete() async {
    final id = _id;
    if (!_editable || id == null) return false;
    emit(state.copyWith(submitting: true));
    final result = await _delete(id);
    if (isClosed) return false;
    return result.match(_failed, (_) => _succeeded());
  }

  bool _succeeded() {
    _onMutation();
    emit(state.copyWith(submitting: false));
    return true;
  }

  bool _failed(Failure failure) {
    final field = failure.field;
    const formFields = {
      'amount',
      'accountId',
      'destinationAccountId',
      'categoryId',
      'date',
      'description',
    };
    emit(
      state.copyWith(
        submitting: false,
        failure: formFields.contains(field) ? null : failure,
        errors: field != null && formFields.contains(field)
            ? Map.unmodifiable({field: failure.message})
            : const {},
      ),
    );
    return false;
  }

  Map<String, String> _validate(TransactionFormState draft) {
    final refs = draft.references!;
    final source = draft.accountId;
    final original = draft.original;
    final destination = draft.destinationAccountId;
    final amount = draft.amount;
    final category = draft.categoryId;
    final type = draft.type;
    final transfer = type == TransactionType.transfer;
    final categoryType = type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;
    final oldCategory = original?.category;
    bool activeAccount(int? id) =>
        refs.accounts.any((account) => account.id == id && !account.isArchived);
    final validCategory =
        refs.categories.any(
          (value) =>
              value.id == category &&
              !value.isArchived &&
              value.type == categoryType,
        ) ||
        (oldCategory != null &&
            oldCategory.id == category &&
            oldCategory.type == categoryType);
    final description = draft.description.trim();

    return {
      if (amount == null || amount <= 0)
        'amount': 'Enter an amount greater than zero.',
      if (source == null ||
          (!activeAccount(source) && source != original?.account.id))
        'accountId': 'Please select an account.',
      if (transfer) ...{
        if (destination == null ||
            (!activeAccount(destination) &&
                destination != original?.destinationAccount?.id))
          'destinationAccountId': 'Please select a destination account.'
        else if (source == destination)
          'destinationAccountId': 'Choose a different destination account.',
      } else if (!validCategory)
        'categoryId': 'Please select a category.',
      if (draft.date.year < 1 || draft.date.year > 9999)
        'date': 'Enter a valid calendar date.',
      if (description.runes.length > 500 ||
          description.contains(String.fromCharCode(0)))
        'description': 'Enter at most 500 characters without null characters.',
    };
  }
}
