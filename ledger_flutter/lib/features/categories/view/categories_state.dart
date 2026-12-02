import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger_client/ledger_client.dart';

final class CategoriesState extends Equatable {
  const CategoriesState({
    this.type = CategoryType.expense,
    this.categories = const [],
    this.loading = true,
    this.failure,
    this.mutatingId,
    this.hasLoaded = false,
  });

  final CategoryType type;
  final List<Category> categories;
  final bool loading;
  final Failure? failure;
  final int? mutatingId;

  Iterable<Category> get active => categories.where(
    (category) => category.type == type && !category.isArchived,
  );
  Iterable<Category> get archived => categories.where(
    (category) => category.type == type && category.isArchived,
  );

  final bool hasLoaded;

  @override
  List<Object?> get props => [
    type,
    categories,
    loading,
    failure,
    mutatingId,
    hasLoaded,
  ];
}
