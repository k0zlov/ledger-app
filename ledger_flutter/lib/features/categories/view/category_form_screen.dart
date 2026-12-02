import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/theme/ledger_palette.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/management/ledger_record_form.dart';
import 'package:ledger/core/ui_kit/management/record_appearance_fields.dart';
import 'package:ledger/core/ui_kit/management/record_form_state.dart';
import 'package:ledger/features/categories/view/category_form_cubit.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

List<LedgerSelectOption<CategoryType>> categoryTypeOptions(
  BuildContext context,
) => [
  LedgerSelectOption(value: CategoryType.expense, label: context.l10n.expense),
  LedgerSelectOption(value: CategoryType.income, label: context.l10n.income),
];

class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({
    required this.onClose,
    this.initialType = CategoryType.expense,
    super.key,
  });

  final VoidCallback onClose;
  final CategoryType initialType;

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _name = TextEditingController();
  late CategoryType _type = widget.initialType;
  String _icon = 'category';
  String _color = ledgerColorHex(LedgerPalette.primary500);
  bool _filled = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(CategoryFormCubit cubit) async {
    final saved = await cubit.save((
      name: _name.text,
      type: _type,
      icon: _icon,
      color: _color,
    ));
    if (saved && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoryFormCubit>();
    final editing = cubit.id != null;
    final size = recordFormIsDesktop(context)
        ? LedgerInputSize.small
        : LedgerInputSize.medium;
    return BlocBuilder<CategoryFormCubit, RecordFormState<Category>>(
      builder: (context, state) {
        final category = state.record;
        if (!_filled && !state.loading && state.loadFailure == null) {
          _filled = true;
          _name.text = category?.name ?? '';
          _type = category?.type ?? _type;
          _icon = category?.icon ?? _icon;
          _color = category?.color ?? _color;
        }
        final enabled = !state.busy && state.loadFailure == null;
        return LedgerRecordForm(
          title: editing ? context.l10n.editCategory : context.l10n.addCategory,
          submitLabel: editing
              ? context.l10n.saveChanges
              : context.l10n.addCategory,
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
                label: context.l10n.categoryName,
                isRequired: true,
                controller: _name,
                enabled: enabled,
                errorText: context.validationMessage(state.errors['name']),
                size: size,
              ),
              LedgerSelect<CategoryType>(
                label: context.l10n.categoryType,
                value: _type,
                size: size,
                options: categoryTypeOptions(context),
                onChanged: enabled && !editing
                    ? (type) => setState(() => _type = type)
                    : null,
                errorText: context.validationMessage(state.errors['type']),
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
