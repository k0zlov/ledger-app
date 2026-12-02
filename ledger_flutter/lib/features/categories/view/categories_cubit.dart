import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/features/categories/domain/category_use_cases.dart';
import 'package:ledger/features/categories/domain/get_categories_use_case.dart';
import 'package:ledger/features/categories/view/categories_state.dart';
import 'package:ledger_client/ledger_client.dart';

final class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit({
    required this._getCategories,
    required this._archive,
    required this._restore,
    required this._onMutation,
    Stream<UuidValue>? invalidations,
  }) : super(const CategoriesState()) {
    _subscription = invalidations?.listen((_) {
      _dirty = true;
      if (_started && !state.loading && !isClosed) unawaited(refresh());
    });
  }

  final GetCategoriesUseCase _getCategories;
  final ArchiveCategoryUseCase _archive;
  final RestoreCategoryUseCase _restore;
  final void Function() _onMutation;
  StreamSubscription<UuidValue>? _subscription;
  bool _started = false;
  bool _dirty = false;

  Future<void> initialize() async {
    if (_started || isClosed) return;
    _started = true;
    await _load();
  }

  Future<void> refresh() async {
    if (isClosed || state.loading) return;
    await _load();
  }

  void selectType(CategoryType type) {
    if (isClosed || type == state.type) return;
    emit(
      CategoriesState(
        type: type,
        categories: state.categories,
        loading: state.loading,
        failure: state.failure,
        mutatingId: state.mutatingId,
        hasLoaded: state.hasLoaded,
      ),
    );
  }

  Future<void> _load() async {
    _dirty = false;
    emit(
      CategoriesState(
        type: state.type,
        categories: state.categories,
        mutatingId: state.mutatingId,
        hasLoaded: state.hasLoaded,
      ),
    );
    final result = await _getCategories((includeArchived: true, type: null));
    if (isClosed) return;
    emit(
      CategoriesState(
        type: state.type,
        categories: result.match((_) => state.categories, List.unmodifiable),
        loading: false,
        failure: result.getLeft().toNullable(),
        mutatingId: state.mutatingId,
        hasLoaded: state.hasLoaded || result.isRight(),
      ),
    );
    if (_dirty) await refresh();
  }

  Future<Failure?> setArchived(int id, {required bool archived}) async {
    if (isClosed || state.mutatingId != null) return null;
    _setMutating(id);
    final result = archived ? await _archive(id) : await _restore(id);
    if (isClosed) return null;
    _setMutating(null);
    return result.match((failure) => failure, (_) {
      _onMutation();
      return null;
    });
  }

  void _setMutating(int? id) => emit(
    CategoriesState(
      type: state.type,
      categories: state.categories,
      loading: state.loading,
      failure: state.failure,
      mutatingId: id,
      hasLoaded: state.hasLoaded,
    ),
  );

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    await super.close();
    await cancellation;
  }
}
