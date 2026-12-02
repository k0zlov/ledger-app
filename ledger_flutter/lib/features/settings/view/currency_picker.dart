import 'package:intl/intl.dart';
import 'package:ledger/core/formatting/currency_codes.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/l10n/currency_names.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

class CurrencyPicker extends StatefulWidget {
  const CurrencyPicker({required this.selected, super.key});

  final String selected;

  @override
  State<CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<CurrencyPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final names = currencyDisplayNames[locale];
    final rows =
        [
              for (final code in ledgerCurrencyCodes)
                (
                  code: code,
                  name: names?[code] ?? code,
                  symbol: NumberFormat.simpleCurrency(
                    locale: locale,
                    name: code,
                  ).currencySymbol,
                ),
            ]
            .where(
              (row) => '${row.code} ${row.name} ${row.symbol}'
                  .toLowerCase()
                  .contains(_query),
            )
            .toList(growable: false);

    return LedgerDialog(
      title: l10n.chooseCurrency,
      showIcon: false,
      content: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.49,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.small,
          children: [
            LedgerTextField(
              label: l10n.searchCurrencies,
              placeholder: l10n.codeNameOrSymbol,
              leading: const Icon(LedgerIcons.search),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
            Expanded(
              child: rows.isEmpty
                  ? Center(child: Text(l10n.noMatchingCurrencies))
                  : ListView.builder(
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        final label = [
                          row.code,
                          if (row.name != row.code) row.name,
                          if (row.symbol != row.code) row.symbol,
                        ].join(' · ');
                        return Semantics(
                          selected: row.code == widget.selected,
                          child: LedgerButton(
                            label: label,
                            variant: LedgerButtonVariant.tertiary,
                            trailingIcon: row.code == widget.selected
                                ? LedgerIcons.check
                                : null,
                            onPressed: () =>
                                Navigator.of(context).pop(row.code),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
