import 'package:equatable/equatable.dart';
import 'package:ledger/core/failures/failures.dart';

final class RecordFormState<T> extends Equatable {
  const RecordFormState({
    this.record,
    this.loading = false,
    this.submitting = false,
    this.loadFailure,
    this.failure,
    this.errors = const {},
  });

  factory RecordFormState.rejected(T? record, Failure failure) =>
      RecordFormState(
        record: record,
        failure: failure.field == null ? failure : null,
        errors: {?failure.field: failure.message},
      );

  final T? record;
  final bool loading;
  final bool submitting;
  final Failure? loadFailure;
  final Failure? failure;
  final Map<String, String> errors;

  bool get busy => loading || submitting;

  @override
  List<Object?> get props => [
    record,
    loading,
    submitting,
    loadFailure,
    failure,
    errors,
  ];
}

final _iconId = RegExp(r'^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$');
final _recordColor = RegExp(r'^#[0-9A-F]{6}$');

Map<String, String> recordDisplayErrors({
  required String name,
  required String icon,
  required String color,
}) => {
  if (name.isEmpty || name.runes.length > 100 || name.contains('\u0000'))
    'name': 'Enter a non-empty name of at most 100 characters.',
  if (icon.length > 64 || !_iconId.hasMatch(icon))
    'icon': 'Select a valid icon.',
  if (!_recordColor.hasMatch(color)) 'color': 'Select a valid color.',
};
