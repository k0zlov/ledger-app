import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/features/budgets/domain/budget_use_cases.dart';
import 'package:ledger/features/budgets/view/budget_form_state.dart';
import 'package:ledger/features/categories/domain/get_categories_use_case.dart';
import 'package:ledger_client/ledger_client.dart';

final class BudgetFormCubit extends Cubit<BudgetFormState> {
  BudgetFormCubit({
    required this._get,
    required this._getOverview,
    required this._getCategories,
    required this._create,
    required this._update,
    required this._delete,
    required this._onMutation,
    required MonthPeriod period,
    this.id,
    Stream<UuidValue>? referenceInvalidations,
  }) : super(BudgetFormState(period: period.copyWith())) {
    if (id == null) {
      _subscription = referenceInvalidations?.listen((_) {
        _referencesDirty = true;
        _refreshReferences();
      });
    }
  }

  final GetBudgetUseCase _get;
  final GetBudgetOverviewUseCase _getOverview;
  final GetCategoriesUseCase _getCategories;
  final CreateBudgetUseCase _create;
  final UpdateBudgetUseCase _update;
  final DeleteBudgetUseCase _delete;
  final void Function() _onMutation;
  final int? id;
  StreamSubscription<UuidValue>? _subscription;
  bool _initialized = false;
  bool _referencesDirty = false;
  int _request = 0;

  Future<void> initialize() async {
    if (_initialized || isClosed) return;
    _initialized = true;
    await _load(state.period);
  }

  Future<void> retry() async {
    if (isClosed || state.loading || state.submitting) return;
    await _load(state.period);
  }

  Future<void> selectPeriod(MonthPeriod period) async {
    if (isClosed ||
        id != null ||
        state.submitting ||
        LedgerCalendar.sameMonth(period, state.period)) {
      return;
    }
    await _load(period.copyWith());
  }

  void selectCategory(int id) {
    if (isClosed ||
        !state.canEdit ||
        this.id != null ||
        !state.categories.any((category) => category.id == id)) {
      return;
    }
    emit(state.editingState(categoryId: id));
  }

  void _refreshReferences() {
    if (_initialized &&
        _referencesDirty &&
        !isClosed &&
        !state.loading &&
        !state.submitting) {
      unawaited(_load(state.period));
    }
  }

  Future<void> _load(MonthPeriod period) async {
    _referencesDirty = false;
    final request = ++_request;
    final selection = state.categoryId;
    emit(BudgetFormState(period: period, categoryId: selection));
    final target = id;

    if (target != null) {
      final result = await _get(target);
      if (isClosed || request != _request) return;
      emit(
        result.match(
          (failure) => BudgetFormState(
            period: period,
            loading: false,
            loadFailure: failure,
          ),
          (summary) => BudgetFormState(
            period: MonthPeriod(
              year: summary.budget.year,
              month: summary.budget.month,
            ),
            original: summary,
            categoryId: summary.budget.categoryId,
            loading: false,
          ),
        ),
      );
      return;
    }

    final (overview, categories) = await (
      _getOverview(period),
      _getCategories((includeArchived: false, type: CategoryType.expense)),
    ).wait;
    if (isClosed || request != _request) return;
    final failure =
        overview.getLeft().toNullable() ?? categories.getLeft().toNullable();
    if (failure != null) {
      emit(
        BudgetFormState(
          period: period,
          categoryId: selection,
          loading: false,
          loadFailure: failure,
        ),
      );
    } else {
      final configured = overview
          .getRight()
          .toNullable()!
          .budgets
          .map((entry) => entry.budget.categoryId)
          .toSet();
      final eligible = categories
          .getRight()
          .toNullable()!
          .where(
            (category) =>
                category.id != null &&
                !category.isArchived &&
                category.type == CategoryType.expense &&
                !configured.contains(category.id),
          )
          .toList(growable: false);
      emit(
        BudgetFormState(
          period: period,
          categories: List.unmodifiable(eligible),
          categoryId: eligible.any((item) => item.id == selection)
              ? selection
              : null,
          loading: false,
        ),
      );
    }
    _refreshReferences();
  }

  Future<bool> save(int? amount) async {
    if (isClosed || !state.canEdit) return false;
    final target = id;
    final category = state.categoryId;
    final invalidAmount = amount == null || amount <= 0;
    if (invalidAmount || category == null) {
      emit(
        state.editingState(
          amountError: invalidAmount
              ? 'Enter an amount greater than zero with at most two decimal places.'
              : null,
          categoryError: category == null
              ? 'Select an expense category.'
              : null,
        ),
      );
      return false;
    }

    final period = state.period;
    emit(state.editingState(submitting: true));
    final result = target == null
        ? await _create(
            CreateBudgetRequest(
              categoryId: category,
              amount: amount,
              month: period.month,
              year: period.year,
            ),
          )
        : await _update((
            id: target,
            request: UpdateBudgetRequest(amount: amount),
          ));
    return _finish(result);
  }

  Future<bool> delete() async {
    final target = id;
    if (isClosed ||
        !state.canEdit ||
        target == null ||
        state.original == null) {
      return false;
    }
    emit(state.editingState(submitting: true));
    return _finish(await _delete(target));
  }

  bool _finish<T>(Either<Failure, T> result) {
    if (isClosed) return false;
    return result.match(
      (failure) {
        final amountField = failure.field == 'amount';
        final categoryField = id == null && failure.field == 'categoryId';
        emit(
          state.editingState(
            failure: amountField || categoryField ? null : failure,
            amountError: amountField ? failure.message : null,
            categoryError: categoryField ? failure.message : null,
          ),
        );
        _refreshReferences();
        return false;
      },
      (_) {
        _onMutation();
        emit(state.editingState());
        return true;
      },
    );
  }

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    await super.close();
    await cancellation;
  }
}
