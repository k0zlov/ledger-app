import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_form.dart';
import 'package:ledger/features/budgets/view/budget_form_cubit.dart';
import 'package:ledger/features/budgets/view/budget_form_state.dart';
import 'package:ledger/features/budgets/view/budget_view_helpers.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class BudgetFormScreen extends StatefulWidget {
  const BudgetFormScreen({
    required this.settings,
    required this.onClose,
    required this.onCategories,
    super.key,
  });

  final UserSettings settings;
  final VoidCallback onClose;
  final VoidCallback onCategories;

  @override
  State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> {
  final _amount = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _selectPeriod(BudgetFormCubit cubit, MonthPeriod period) async {
    final selected = await showBudgetMonthPicker(
      context,
      period: period,
      locale: widget.settings.locale,
    );
    if (mounted && selected != null) await cubit.selectPeriod(selected);
  }

  Future<void> _save(BudgetFormCubit cubit) async {
    final amount = LedgerMoney.tryParse(
      _amount.text,
      locale: widget.settings.locale,
    );
    if (await cubit.save(amount) && mounted) widget.onClose();
  }

  Future<void> _delete(BudgetFormCubit cubit, String name) async {
    if (!await confirmBudgetDeletion(context, name) || !mounted) return;
    if (await cubit.delete() && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BudgetFormCubit>();
    final editing = cubit.id != null;
    final size = recordFormIsDesktop(context)
        ? LedgerInputSize.small
        : LedgerInputSize.medium;
    return BlocBuilder<BudgetFormCubit, BudgetFormState>(
      builder: (context, state) {
        final original = state.original;
        if (!_filled && original != null) {
          _filled = true;
          _amount.text = LedgerMoney.formatInput(
            original.budget.amount,
            locale: widget.settings.locale,
          );
        }
        final month = budgetMonthLabel(state.period, widget.settings.locale);
        return LedgerRecordForm(
          title: editing ? context.l10n.editBudget : context.l10n.createBudget,
          submitLabel: editing
              ? context.l10n.saveChanges
              : context.l10n.createBudget,
          submitting: state.submitting,
          onClose: widget.onClose,
          onSubmit: state.canEdit && (editing || state.categories.isNotEmpty)
              ? () => unawaited(_save(cubit))
              : null,
          content: recordFormContent(
            context: context,
            loading: state.loading,
            loadError: context.optionalFailureMessage(state.loadFailure),
            submitError: context.optionalFailureMessage(state.failure),
            retry: () => unawaited(cubit.retry()),
            fields: [
              if (original != null) ...[
                _ReadOnlyBudgetField(
                  label: context.l10n.expenseCategory,
                  value: original.category.isArchived
                      ? context.l10n.archivedName(original.category.name)
                      : original.category.name,
                ),
                _ReadOnlyBudgetField(
                  label: context.l10n.reportingMonth,
                  value: month,
                ),
              ] else ...[
                LedgerPickerButton(
                  label: context.l10n.reportingMonth,
                  value: month,
                  icon: LedgerIcons.calendar,
                  onPressed: state.canEdit
                      ? () => unawaited(_selectPeriod(cubit, state.period))
                      : null,
                ),
                if (state.categories.isEmpty)
                  LedgerEmptyState(
                    title: context.l10n.noEligibleExpenseCategories,
                    description: context
                        .l10n
                        .chooseAnotherMonthOrAddAnActiveExpenseCategory,
                    icon: LedgerIcons.category,
                    action: LedgerButton(
                      label: context.l10n.manageCategories,
                      variant: LedgerButtonVariant.tertiary,
                      onPressed: state.canEdit ? widget.onCategories : null,
                    ),
                  )
                else
                  LedgerSelect<int>(
                    label: context.l10n.expenseCategory,
                    isRequired: true,
                    placeholder: context.l10n.selectAnExpenseCategory,
                    value: state.categoryId,
                    size: size,
                    errorText: context.validationMessage(state.categoryError),
                    helperText: context
                        .l10n
                        .categoriesWithABudgetForThisMonthAreExcluded,
                    options: [
                      for (final category in state.categories)
                        if (category.id case final id?)
                          LedgerSelectOption(
                            value: id,
                            label: category.name,
                            icon: LedgerIcons.forId(category.icon),
                          ),
                    ],
                    onChanged: state.canEdit ? cubit.selectCategory : null,
                  ),
              ],
              LedgerAmountField(
                label: context.l10n.budgetAmount,
                isRequired: true,
                placeholder: LedgerMoney.formatInput(
                  0,
                  locale: widget.settings.locale,
                ),
                controller: _amount,
                currencyLabel: widget.settings.currency,
                locale: widget.settings.locale,
                size: size,
                enabled: state.canEdit,
                errorText: context.validationMessage(state.amountError),
              ),
              if (original != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LedgerButton(
                    label: context.l10n.deleteBudget,
                    variant: LedgerButtonVariant.destructiveText,
                    onPressed: state.canEdit
                        ? () =>
                              unawaited(_delete(cubit, original.category.name))
                        : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ReadOnlyBudgetField extends StatelessWidget {
  const _ReadOnlyBudgetField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.xXSmall,
      children: [
        Text(
          label,
          style: theme.typography.labelMedium.copyWith(
            color: theme.colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: theme.typography.bodyMedium.copyWith(
            color: theme.colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
