import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/failures/failures.dart';
import 'package:ledger/core/ui_kit/management/record_form_state.dart';
import 'package:ledger/features/accounts/domain/account_use_cases.dart';
import 'package:ledger_client/ledger_client.dart';

typedef AccountDraft = ({
  String name,
  AccountType type,
  int? openingBalance,
  String icon,
  String color,
});

final class AccountFormCubit extends Cubit<RecordFormState<AccountSummary>> {
  AccountFormCubit({
    required this._get,
    required this._create,
    required this._update,
    required this._onMutation,
    this.id,
  }) : super(RecordFormState(loading: id != null));

  final GetAccountUseCase _get;
  final CreateAccountUseCase _create;
  final UpdateAccountUseCase _update;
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
        (record) => record.account.isArchived
            ? const RecordFormState(
                loadFailure: ConflictFailure(
                  'Restore this account before editing it.',
                  reason: 'account.archived',
                ),
              )
            : RecordFormState(record: record),
      ),
    );
  }

  Future<bool> save(AccountDraft draft) async {
    if (isClosed || state.busy || state.loadFailure != null) return false;
    final summary = state.record;
    final account = summary?.account;
    final name = draft.name.trim();
    final color = draft.color.toUpperCase();
    final amount = draft.openingBalance;
    final errors = {
      ...recordDisplayErrors(name: name, icon: draft.icon, color: color),
      if (amount == null)
        'initialBalance':
            'Enter an opening balance with at most two decimal places.',
    };
    if (errors.isNotEmpty) {
      emit(RecordFormState(record: summary, errors: Map.unmodifiable(errors)));
      return false;
    }

    if (account != null &&
        name == account.name &&
        draft.type == account.type &&
        amount == account.initialBalance &&
        draft.icon == account.icon &&
        color == account.color.toUpperCase()) {
      return true;
    }

    emit(RecordFormState(record: summary, submitting: true));
    final result = account == null
        ? await _create(
            CreateAccountRequest(
              name: name,
              type: draft.type,
              initialBalance: amount,
              icon: draft.icon,
              color: color,
            ),
          )
        : await _update((
            id: id!,
            request: UpdateAccountRequest(
              name: name == account.name ? null : name,
              type: draft.type == account.type ? null : draft.type,
              initialBalance: amount == account.initialBalance ? null : amount,
              icon: draft.icon == account.icon ? null : draft.icon,
              color: color == account.color.toUpperCase() ? null : color,
            ),
          ));
    if (isClosed) return false;
    return result.match(
      (failure) {
        emit(RecordFormState.rejected(summary, failure));
        return false;
      },
      (_) {
        _onMutation();
        emit(RecordFormState(record: summary));
        return true;
      },
    );
  }
}
