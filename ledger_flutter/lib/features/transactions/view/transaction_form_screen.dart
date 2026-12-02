import 'dart:async';
import 'dart:ui' show SemanticsRole;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_layout.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/controls/ledger_controls.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/features/transactions/view/transaction_form_cubit.dart';
import 'package:ledger/features/transactions/view/transaction_form_state.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showReceiptUnavailable(BuildContext context) =>
    LedgerDialog.show<void>(
      context,
      builder: (_) => LedgerDialog(
        title: context.l10n.receiptScanningUnavailable,
        description: context.l10n.youCanEnterTheTransactionDetailsManually,
        secondaryLabel: context.l10n.close,
      ),
    );

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({
    required this.editing,
    required this.settings,
    required this.onClose,
    required this.onAccounts,
    this.onCategories,
    super.key,
  });

  final bool editing;
  final UserSettings settings;
  final VoidCallback onClose;
  final VoidCallback onAccounts;
  final ValueChanged<CategoryType>? onCategories;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cubit = context.read<TransactionFormCubit>();
    if (await cubit.save() && mounted) widget.onClose();
  }

  Future<void> _confirmDelete() async {
    final cubit = context.read<TransactionFormCubit>();
    final confirmed = await LedgerDialog.show<bool>(
      context,
      builder: (context) => LedgerDialog(
        title: context.l10n.deleteTransactionQuestion,
        description: context.l10n.thisTransactionWillBePermanentlyRemoved,
        intent: LedgerDialogIntent.destructive,
        secondaryLabel: context.l10n.cancel,
        primaryLabel: context.l10n.delete,
        onPrimaryPressed: () => Navigator.of(context).pop(true),
      ),
    );
    if (confirmed != true || !mounted) return;
    if (await cubit.delete() && mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final available =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal;
    final desktop = available >= LedgerLayout.desktopSidebarBreakpoint;
    final title = widget.editing
        ? context.l10n.editTransaction
        : context.l10n.addTransaction;
    final theme = context.ledgerTheme;
    final cubit = context.read<TransactionFormCubit>();

    return BlocBuilder<TransactionFormCubit, TransactionFormState>(
      builder: (context, state) {
        final canSave = state.references != null && !state.submitting;
        if (!_filled && state.references != null) {
          _filled = true;
          if (state.amount case final amount?) {
            _amount.text = LedgerMoney.formatInput(
              amount,
              locale: widget.settings.locale,
            );
          }
          _description.text = state.description;
        }
        final fields = Semantics(
          role: SemanticsRole.form,
          label: title,
          container: true,
          explicitChildNodes: true,
          child: _body(context, cubit, state, desktop: desktop),
        );
        final cancel = LedgerButton(
          label: context.l10n.cancel,
          variant: LedgerButtonVariant.secondary,
          onPressed: state.submitting ? null : widget.onClose,
        );
        final submit = LedgerButton(
          label: widget.editing
              ? context.l10n.saveChanges
              : desktop
              ? context.l10n.addTransaction
              : context.l10n.saveTransaction,
          loading: state.submitting,
          onPressed: canSave ? () => unawaited(_save()) : null,
        );
        final delete = LedgerButton(
          label: context.l10n.deleteTransaction,
          variant: LedgerButtonVariant.destructiveText,
          onPressed: canSave ? () => unawaited(_confirmDelete()) : null,
        );
        return PopScope(
          canPop: !state.submitting,
          child: desktop
              ? LedgerDialog(
                  title: title,
                  showIcon: false,
                  showClose: !state.submitting,
                  onClose: widget.onClose,
                  maxWidth: 480,
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: theme.spacing.medium,
                    children: [
                      fields,
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: theme.spacing.small,
                        runSpacing: theme.spacing.xSmall,
                        children: [if (widget.editing) delete, cancel, submit],
                      ),
                    ],
                  ),
                )
              : Scaffold(
                  backgroundColor: theme.colors.background,
                  body: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: theme.spacing.small),
                        LedgerPageHeader(
                          title: title,
                          compact: true,
                          leading: LedgerIconButton(
                            icon: LedgerIcons.back,
                            tooltip: context.l10n.back,
                            onPressed: state.submitting ? null : widget.onClose,
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: EdgeInsets.symmetric(
                              horizontal: theme.layout.mobilePagePadding,
                              vertical: theme.spacing.small,
                            ),
                            child: fields,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            theme.layout.mobilePagePadding,
                            theme.spacing.xSmall,
                            theme.layout.mobilePagePadding,
                            theme.spacing.medium,
                          ),
                          child: Column(
                            spacing: theme.spacing.xSmall,
                            children: [
                              if (widget.editing) delete,
                              Row(
                                spacing: theme.spacing.xSmall,
                                children: [
                                  cancel,
                                  Expanded(child: submit),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    TransactionFormCubit cubit,
    TransactionFormState state, {
    required bool desktop,
  }) {
    if (state.loading) {
      return LedgerLoadingState(label: context.l10n.loadingTransaction);
    }
    final refs = state.references;
    if (refs == null) {
      return LedgerErrorState(
        title: context.l10n.couldNotLoadTransaction,
        description: context.optionalFailureMessage(state.failure),
        retryLabel: context.l10n.tryAgain,
        onRetry: () => unawaited(cubit.retry()),
      );
    }
    final transfer = state.type == TransactionType.transfer;
    final categoryType = state.type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;
    final theme = context.ledgerTheme;
    final size = desktop ? LedgerInputSize.small : LedgerInputSize.medium;
    final enabled = !state.submitting;
    final categories = refs.categories
        .where((value) => value.type == categoryType && !value.isArchived)
        .toList();
    final accounts = refs.accounts.where((value) => !value.isArchived).toList();
    final historicalCategory = state.original?.category;
    if (historicalCategory != null &&
        historicalCategory.type == categoryType &&
        !categories.any((category) => category.id == historicalCategory.id)) {
      categories.add(historicalCategory);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: desktop ? theme.spacing.medium : theme.spacing.small,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LedgerSegmentedControl<TransactionType>(
            choices: [
              (value: TransactionType.expense, label: context.l10n.expense),
              (value: TransactionType.income, label: context.l10n.income),
              (value: TransactionType.transfer, label: context.l10n.transfer),
            ],
            stretch: desktop,
            value: state.type,
            onChanged: enabled ? cubit.setType : null,
          ),
        ),
        if (!desktop && !widget.editing && !transfer)
          LedgerButton(
            label: context.l10n.scanReceipt,
            leadingIcon: LedgerIcons.receiptCamera,
            variant: LedgerButtonVariant.secondary,
            onPressed: enabled
                ? () => unawaited(showReceiptUnavailable(context))
                : null,
          ),
        if (state.failure case final failure?)
          Semantics(
            liveRegion: true,
            child: Text(
              context.failureMessage(failure),
              style: theme.typography.bodySmall.copyWith(
                color: theme.colors.error,
              ),
            ),
          ),
        if (state.referenceFailure case final failure?)
          LedgerErrorState(
            title: context.l10n.couldNotRefreshAccountsAndCategories,
            description: context.failureMessage(failure),
            retryLabel: context.l10n.tryAgain,
            onRetry: () => unawaited(cubit.refreshReferences()),
          ),
        if (accounts.isEmpty ||
            (transfer && accounts.length < 2 && state.original == null))
          LedgerEmptyState(
            title: accounts.isEmpty
                ? context.l10n.noActiveAccountsAvailable
                : context.l10n.aTransferRequiresTwoAccounts,
            action: LedgerButton(
              label: context.l10n.addAccount,
              variant: LedgerButtonVariant.tertiary,
              onPressed: enabled ? widget.onAccounts : null,
            ),
          ),
        if (!transfer && categories.isEmpty)
          LedgerEmptyState(
            title: context.l10n.noMatchingActiveCategoriesAvailable,
            action: LedgerButton(
              label: context.l10n.addCategory,
              variant: LedgerButtonVariant.tertiary,
              onPressed: enabled && widget.onCategories != null
                  ? () => widget.onCategories!(categoryType)
                  : null,
            ),
          ),
        LedgerAmountField(
          controller: _amount,
          label: context.l10n.amount,
          isRequired: true,
          placeholder: LedgerMoney.formatInput(
            0,
            locale: widget.settings.locale,
          ),
          currencyLabel: widget.settings.currency,
          locale: widget.settings.locale,
          size: size,
          enabled: enabled,
          errorText: context.validationMessage(state.errors['amount']),
          onAmountChanged: cubit.setAmount,
        ),
        if (!transfer)
          LedgerSelect<int>(
            label: context.l10n.category,
            isRequired: true,
            placeholder: context.l10n.selectCategory,
            options: [
              for (final category in categories)
                if (category.id case final id?)
                  LedgerSelectOption(
                    value: id,
                    label: category.isArchived
                        ? context.l10n.archivedName(category.name)
                        : category.name,
                  ),
            ],
            value: state.categoryId,
            onChanged: enabled ? cubit.setCategory : null,
            errorText: context.validationMessage(state.errors['categoryId']),
            size: size,
          ),
        LedgerSelect<int>(
          label: transfer ? context.l10n.fromAccount : context.l10n.account,
          isRequired: true,
          placeholder: context.l10n.selectAccount,
          options: _accountOptions(accounts, state.original?.account),
          value: state.accountId,
          onChanged: enabled ? cubit.setAccount : null,
          errorText: context.validationMessage(state.errors['accountId']),
          size: size,
        ),
        if (transfer)
          LedgerSelect<int>(
            label: context.l10n.toAccount,
            isRequired: true,
            placeholder: context.l10n.selectDestinationAccount,
            options: _accountOptions(
              accounts,
              state.original?.destinationAccount,
            ),
            value: state.destinationAccountId,
            onChanged: enabled ? cubit.setDestination : null,
            errorText: context.validationMessage(
              state.errors['destinationAccountId'],
            ),
            size: size,
          ),
        LedgerDateField(
          label: context.l10n.date,
          isRequired: true,
          value: state.date,
          firstDate: DateTime.utc(1),
          lastDate: DateTime.utc(9999, 12, 31),
          onChanged: enabled ? cubit.setDate : null,
          size: size,
          errorText: context.validationMessage(state.errors['date']),
          formatDate: (day) => LedgerCalendar.formatDate(
            day,
            format: widget.settings.dateFormat,
            locale: widget.settings.locale,
          ),
        ),
        LedgerTextArea(
          label: context.l10n.descriptionOptional,
          placeholder: context.l10n.addADescription,
          controller: _description,
          enabled: enabled,
          errorText: context.validationMessage(state.errors['description']),
          onChanged: cubit.setDescription,
        ),
      ],
    );
  }

  List<LedgerSelectOption<int>> _accountOptions(
    List<Account> active,
    Account? historical,
  ) => [
    for (final account in [
      ...active,
      if (historical != null &&
          !active.any((value) => value.id == historical.id))
        historical,
    ])
      if (account.id case final id?)
        LedgerSelectOption(
          value: id,
          label: account.isArchived
              ? context.l10n.archivedName(account.name)
              : account.name,
        ),
  ];
}
