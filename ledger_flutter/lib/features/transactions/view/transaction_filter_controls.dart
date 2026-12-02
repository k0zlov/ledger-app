import 'package:intl/intl.dart';
import 'package:ledger/core/formatting/ledger_calendar.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/features/transactions/domain/get_transaction_references_use_case.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

const _allReferences = 0;

Widget transactionAccountFilter(
  BuildContext context,
  TransactionReferences? refs,
  TransactionFilter filter,
  ValueChanged<int?> changed,
) => LedgerSelect<int>(
  label: context.l10n.account,
  size: LedgerInputSize.small,
  leading: const Icon(LedgerIcons.account),
  options: [
    LedgerSelectOption(value: _allReferences, label: context.l10n.allAccounts),
    for (final account in refs?.accounts ?? const <Account>[])
      if (account.id case final id?)
        LedgerSelectOption(
          value: id,
          label: account.isArchived
              ? context.l10n.archivedName(account.name)
              : account.name,
        ),
  ],
  value: filter.accountId ?? _allReferences,
  onChanged: (value) => changed(value == _allReferences ? null : value),
);

Widget transactionCategoryFilter(
  BuildContext context,
  TransactionReferences? refs,
  TransactionFilter filter,
  ValueChanged<int?> changed,
) => LedgerSelect<int>(
  label: context.l10n.category,
  size: LedgerInputSize.small,
  leading: const Icon(LedgerIcons.category),
  options: [
    LedgerSelectOption(
      value: _allReferences,
      label: context.l10n.allCategories,
    ),
    for (final category in refs?.categories ?? const <Category>[])
      if (category.id case final id?)
        LedgerSelectOption(
          value: id,
          label: category.isArchived
              ? context.l10n.archivedName(category.name)
              : category.name,
        ),
  ],
  value: filter.categoryId ?? _allReferences,
  onChanged: (value) => changed(value == _allReferences ? null : value),
);

Widget transactionSortFilter(
  BuildContext context,
  TransactionSort sort,
  ValueChanged<TransactionSort> changed, {
  String? label,
}) => LedgerSelect<TransactionSort>(
  label: label,
  size: LedgerInputSize.small,
  options: [
    LedgerSelectOption(
      value: TransactionSort.dateDescending,
      label: context.l10n.newestFirst,
    ),
    LedgerSelectOption(
      value: TransactionSort.dateAscending,
      label: context.l10n.oldestFirst,
    ),
    LedgerSelectOption(
      value: TransactionSort.amountDescending,
      label: context.l10n.highestAmount,
    ),
    LedgerSelectOption(
      value: TransactionSort.amountAscending,
      label: context.l10n.lowestAmount,
    ),
  ],
  value: sort,
  onChanged: changed,
);

String transactionDateLabel(DateTime date, UserSettings settings) =>
    LedgerCalendar.formatDate(
      date,
      format: settings.dateFormat,
      locale: settings.locale,
    );

String transactionPeriodLabel(
  BuildContext context,
  TransactionFilter filter,
  UserSettings settings,
) {
  final start = filter.startDate;
  final end = filter.endDate;
  if (start == null && end == null) return context.l10n.allDates;
  if (start != null && end != null) {
    if (start.day == 1 && end == DateTime.utc(start.year, start.month + 1, 0)) {
      return DateFormat.yMMMM(settings.locale).format(start);
    }
    return '${transactionDateLabel(start, settings)} – ${transactionDateLabel(end, settings)}';
  }
  return start == null
      ? context.l10n.dateUntil(transactionDateLabel(end!, settings))
      : context.l10n.dateFrom(transactionDateLabel(start, settings));
}

Future<TransactionFilter?> showTransactionFilters(
  BuildContext context, {
  required TransactionFilter filter,
  required UserSettings settings,
  required TransactionReferences? references,
  required bool compact,
}) => LedgerDialog.show<TransactionFilter>(
  context,
  builder: (_) => _TransactionFilterDialog(
    filter: filter,
    settings: settings,
    references: references,
    compact: compact,
  ),
);

class _TransactionFilterDialog extends StatefulWidget {
  const _TransactionFilterDialog({
    required this.filter,
    required this.settings,
    required this.references,
    required this.compact,
  });

  final TransactionFilter filter;
  final UserSettings settings;
  final TransactionReferences? references;
  final bool compact;

  @override
  State<_TransactionFilterDialog> createState() =>
      _TransactionFilterDialogState();
}

class _TransactionFilterDialogState extends State<_TransactionFilterDialog> {
  late TransactionFilter _draft = widget.filter.copyWith();

  void _change(TransactionFilter filter) => setState(() => _draft = filter);

  void _month(int offset) {
    final today = DateTime.now();
    final start = DateTime.utc(today.year, today.month + offset);
    _change(
      _draft.copyWith(
        startDate: start,
        endDate: DateTime.utc(start.year, start.month + 1, 0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final start = _draft.startDate;
    final end = _draft.endDate;
    final inverted = start != null && end != null && end.isBefore(start);
    return LedgerDialog(
      title: widget.compact
          ? context.l10n.filters
          : context.l10n.reportingPeriod,
      showIcon: false,
      secondaryLabel: context.l10n.cancel,
      primaryLabel: context.l10n.applyFilters,
      onPrimaryPressed: inverted
          ? null
          : () => Navigator.of(context).pop(_draft),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.small,
        children: [
          Wrap(
            spacing: theme.spacing.xSmall,
            runSpacing: theme.spacing.xSmall,
            children: [
              LedgerButton(
                label: context.l10n.thisMonth,
                size: LedgerButtonSize.small,
                variant: LedgerButtonVariant.secondary,
                onPressed: () => _month(0),
              ),
              LedgerButton(
                label: context.l10n.previousMonth,
                size: LedgerButtonSize.small,
                variant: LedgerButtonVariant.secondary,
                onPressed: () => _month(-1),
              ),
              LedgerButton(
                label: context.l10n.allDates,
                size: LedgerButtonSize.small,
                variant: LedgerButtonVariant.tertiary,
                onPressed: () =>
                    _change(_draft.copyWith(startDate: null, endDate: null)),
              ),
            ],
          ),
          _date(
            context.l10n.startDate,
            start,
            (date) => _change(_draft.copyWith(startDate: date)),
          ),
          _date(
            context.l10n.endDate,
            end,
            (date) => _change(_draft.copyWith(endDate: date)),
            error: inverted
                ? context.l10n.endDateMustBeOnOrAfterTheStartDate
                : null,
          ),
          if (widget.compact) ...[
            transactionAccountFilter(
              context,
              widget.references,
              _draft,
              (id) => _change(_draft.copyWith(accountId: id)),
            ),
            transactionCategoryFilter(
              context,
              widget.references,
              _draft,
              (id) => _change(_draft.copyWith(categoryId: id)),
            ),
            transactionSortFilter(
              context,
              _draft.sort,
              (sort) => _change(_draft.copyWith(sort: sort)),
              label: context.l10n.sort,
            ),
            LedgerButton(
              label: context.l10n.clearFilters,
              variant: LedgerButtonVariant.tertiary,
              onPressed: () => Navigator.of(context).pop(TransactionFilter()),
            ),
          ],
        ],
      ),
    );
  }

  Widget _date(
    String label,
    DateTime? value,
    ValueChanged<DateTime> onChanged, {
    String? error,
  }) => LedgerDateField(
    label: label,
    size: LedgerInputSize.small,
    value: value,
    firstDate: DateTime.utc(1),
    lastDate: DateTime.utc(9999, 12, 31),
    onChanged: onChanged,
    errorText: error,
    formatDate: (date) => transactionDateLabel(date, widget.settings),
  );
}
