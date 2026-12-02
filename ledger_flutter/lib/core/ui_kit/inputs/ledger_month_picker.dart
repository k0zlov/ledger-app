import 'package:intl/intl.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:ledger_client/ledger_client.dart';
import 'package:material_ui/material_ui.dart';

class LedgerMonthPicker extends StatefulWidget {
  const LedgerMonthPicker({
    required this.selected,
    required this.locale,
    this.onRefresh,
    this.firstMonthInYearOne = 1,
    super.key,
  });

  final MonthPeriod selected;
  final String locale;
  final VoidCallback? onRefresh;
  final int firstMonthInYearOne;

  @override
  State<LedgerMonthPicker> createState() => _LedgerMonthPickerState();
}

class _LedgerMonthPickerState extends State<LedgerMonthPicker> {
  late int _year = widget.selected.year;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final labels = DateFormat.MMM(widget.locale);
    final accessible = DateFormat.yMMMM(widget.locale);
    return LedgerDialog(
      title: context.l10n.reportingMonthHeading,
      showIcon: false,
      secondaryLabel: widget.onRefresh == null
          ? null
          : context.l10n.refreshOverview,
      onSecondaryPressed: widget.onRefresh,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.medium,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LedgerIconButton(
                icon: LedgerIcons.back,
                tooltip: context.l10n.previousYear,
                onPressed: _year > 1 ? () => setState(() => _year--) : null,
              ),
              Flexible(
                child: Text(
                  NumberFormat('0', widget.locale).format(_year),
                  style: theme.typography.headingH4.copyWith(
                    color: theme.colors.textPrimary,
                  ),
                ),
              ),
              LedgerIconButton(
                icon: LedgerIcons.forward,
                tooltip: context.l10n.nextYear,
                onPressed: _year < 9999 ? () => setState(() => _year++) : null,
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final gap = theme.spacing.xSmall;
              final columns = constraints.maxWidth < 210 ? 2 : 3;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var month = 1; month <= 12; month++)
                    SizedBox(
                      width: width,
                      child: Semantics(
                        label: accessible.format(DateTime.utc(_year, month)),
                        selected:
                            _year == widget.selected.year &&
                            month == widget.selected.month,
                        child: LedgerButton(
                          label: labels.format(DateTime.utc(_year, month)),
                          variant:
                              _year == widget.selected.year &&
                                  month == widget.selected.month
                              ? LedgerButtonVariant.primary
                              : LedgerButtonVariant.tertiary,
                          onPressed:
                              _year == 1 && month < widget.firstMonthInYearOne
                              ? null
                              : () => Navigator.of(context).pop(
                                  MonthPeriod(year: _year, month: month),
                                ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
