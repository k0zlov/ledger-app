import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/ui_kit/management/record_form_state.dart';
import 'package:ledger/features/categories/domain/category_use_cases.dart';
import 'package:ledger_client/ledger_client.dart';

typedef CategoryDraft = ({
  String name,
  CategoryType type,
  String icon,
  String color,
});

final class CategoryFormCubit extends Cubit<RecordFormState<Category>> {
  CategoryFormCubit({
    required this._get,
    required this._create,
    required this._update,
    required this._onMutation,
    this.id,
  }) : super(RecordFormState(loading: id != null));

  final GetCategoryUseCase _get;
  final CreateCategoryUseCase _create;
  final UpdateCategoryUseCase _update;
  final void Function() _onMutation;
  final int? id;
  bool _started = false;

  Future<void> initialize() async {
    if (_started || isClosed) return;
    _started = true;
    await _load();
  }

  Future<void> retry() async {
    if (isClosed || state.busy) return;
    await _load();
  }

  Future<void> _load() async {
    final target = id;
    if (target == null) return;
    emit(const RecordFormState(loading: true));
    final result = await _get(target);
    if (isClosed) return;
    emit(
      result.match(
        (failure) => RecordFormState(loadFailure: failure),
        (record) => record.isArchived
            ? const RecordFormState(
                loadFailure: ConflictFailure(
                  'Restore this category before editing it.',
                  reason: 'category.archived',
                ),
              )
            : RecordFormState(record: record),
      ),
    );
  }

  Future<bool> save(CategoryDraft draft) async {
    if (isClosed || state.busy || state.loadFailure != null) return false;
    final category = state.record;
    final name = draft.name.trim();
    final color = draft.color.toUpperCase();
    final errors = recordDisplayErrors(
      name: name,
      icon: draft.icon,
      color: color,
    );
    if (errors.isNotEmpty) {
      emit(RecordFormState(record: category, errors: Map.unmodifiable(errors)));
      return false;
    }
    if (category != null &&
        name == category.name &&
        draft.icon == category.icon &&
        color == category.color.toUpperCase()) {
      return true;
    }

    emit(RecordFormState(record: category, submitting: true));
    final result = category == null
        ? await _create(
            CreateCategoryRequest(
              name: name,
              type: draft.type,
              icon: draft.icon,
              color: color,
            ),
          )
        : await _update((
            id: id!,
            request: UpdateCategoryRequest(
              name: name == category.name ? null : name,
              icon: draft.icon == category.icon ? null : draft.icon,
              color: color == category.color.toUpperCase() ? null : color,
            ),
          ));
    if (isClosed) return false;
    return result.match(
      (failure) {
        emit(RecordFormState.rejected(category, failure));
        return false;
      },
      (_) {
        _onMutation();
        emit(RecordFormState(record: category));
        return true;
      },
    );
  }
}
