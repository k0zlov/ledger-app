import 'package:intl/intl.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_month_picker.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

String budgetMonthLabel(MonthPeriod period, String locale) =>
    DateFormat.yMMMM(locale).format(DateTime.utc(period.year, period.month));

Future<MonthPeriod?> showBudgetMonthPicker(
  BuildContext context, {
  required MonthPeriod period,
  required String locale,
  VoidCallback? onRefresh,
}) => LedgerDialog.show<MonthPeriod>(
  context,
  builder: (_) =>
      LedgerMonthPicker(selected: period, locale: locale, onRefresh: onRefresh),
);

Future<bool> confirmBudgetDeletion(BuildContext context, String name) async =>
    await LedgerDialog.show<bool>(
      context,
      builder: (context) => LedgerDialog(
        title: context.l10n.deleteBudgetQuestion,
        description: context.l10n.confirmBudgetDelete(name),
        intent: LedgerDialogIntent.destructive,
        primaryLabel: context.l10n.delete,
        secondaryLabel: context.l10n.cancel,
        onPrimaryPressed: () => Navigator.of(context).pop(true),
      ),
    ) ??
    false;
