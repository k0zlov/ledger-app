import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_palette.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_form.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/core/ui_kit/management/record_form_state.dart';
import 'package:ledger/features/accounts/view/account_form_cubit.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

String accountTypeLabel(BuildContext context, AccountType type) =>
    switch (type) {
      AccountType.cash => context.l10n.cashWallet,
      AccountType.bank => context.l10n.bankAccount,
      AccountType.savings => context.l10n.savingsAccount,
      AccountType.other => context.l10n.other,
    };

class AccountFormScreen extends StatefulWidget {
  const AccountFormScreen({
    required this.settings,
    required this.onClose,
    super.key,
  });

  final UserSettings settings;
  final VoidCallback onClose;

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _name = TextEditingController();
  final _opening = TextEditingController();
  AccountType _type = AccountType.cash;
  String _icon = 'wallet';
  String _color = ledgerColorHex(LedgerPalette.primary500);
  bool _filled = false;

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _save(AccountFormCubit cubit) async {
    final text = _opening.text.trim();
    final saved = await cubit.save((
      name: _name.text,
      type: _type,
      openingBalance: text.isEmpty
          ? 0
          : LedgerMoney.tryParse(text, locale: widget.settings.locale),
      icon: _icon,
      color: _color,
    ));
    if (saved && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountFormCubit>();
    final editing = cubit.id != null;
    final size = recordFormIsDesktop(context)
        ? LedgerInputSize.small
        : LedgerInputSize.medium;
    return BlocBuilder<AccountFormCubit, RecordFormState<AccountSummary>>(
      builder: (context, state) {
        final account = state.record?.account;
        if (!_filled && !state.loading && state.loadFailure == null) {
          _filled = true;
          _name.text = account?.name ?? '';
          _opening.text = LedgerMoney.formatInput(
            account?.initialBalance ?? 0,
            locale: widget.settings.locale,
          );
          _type = account?.type ?? _type;
          _icon = account?.icon ?? _icon;
          _color = account?.color ?? _color;
        }
        final enabled = !state.busy && state.loadFailure == null;
        return LedgerRecordForm(
          title: editing ? context.l10n.editAccount : context.l10n.addAccount,
          submitLabel: editing
              ? context.l10n.saveChanges
              : context.l10n.addAccount,
          submitting: state.submitting,
          onClose: widget.onClose,
          onSubmit: enabled ? () => unawaited(_save(cubit)) : null,
          content: recordFormContent(
            context: context,
            loading: state.loading,
            loadError: context.optionalFailureMessage(state.loadFailure),
            submitError: context.optionalFailureMessage(state.failure),
            retry: () => unawaited(cubit.retry()),
            fields: [
              LedgerTextField(
                label: context.l10n.accountName,
                isRequired: true,
                controller: _name,
                enabled: enabled,
                errorText: context.validationMessage(state.errors['name']),
                size: size,
              ),
              LedgerSelect<AccountType>(
                label: context.l10n.accountType,
                value: _type,
                size: size,
                options: [
                  for (final type in AccountType.values)
                    LedgerSelectOption(
                      value: type,
                      label: accountTypeLabel(context, type),
                    ),
                ],
                onChanged: enabled
                    ? (type) => setState(() => _type = type)
                    : null,
                errorText: context.validationMessage(state.errors['type']),
              ),
              LedgerAmountField(
                controller: _opening,
                label: context.l10n.openingBalance,
                currencyLabel: widget.settings.currency,
                locale: widget.settings.locale,
                size: size,
                enabled: enabled,
                errorText: context.validationMessage(
                  state.errors['initialBalance'],
                ),
                helperText: state.record == null
                    ? null
                    : context.l10n.currentBalance(
                        LedgerMoney.format(
                          state.record!.balance,
                          currency: widget.settings.currency,
                          locale: widget.settings.locale,
                        ),
                      ),
              ),
              RecordAppearanceFields(
                icon: _icon,
                color: _color,
                size: size,
                iconError: context.validationMessage(state.errors['icon']),
                colorError: context.validationMessage(state.errors['color']),
                onIcon: enabled ? (icon) => setState(() => _icon = icon) : null,
                onColor: enabled
                    ? (color) => setState(() => _color = color)
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
