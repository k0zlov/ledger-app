import 'package:ledger/core/theme/ledger_palette.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

Color? ledgerRecordColor(String hex) {
  if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}

String ledgerColorHex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class RecordAppearanceFields extends StatelessWidget {
  const RecordAppearanceFields({
    required this.icon,
    required this.color,
    required this.onIcon,
    required this.onColor,
    this.size = LedgerInputSize.medium,
    this.iconError,
    this.colorError,
    super.key,
  });

  final String icon;
  final String color;
  final ValueChanged<String>? onIcon;
  final ValueChanged<String>? onColor;
  final LedgerInputSize size;
  final String? iconError;
  final String? colorError;

  @override
  Widget build(BuildContext context) {
    final icons = {
      'wallet': context.l10n.wallet,
      'account_balance': context.l10n.bank,
      'credit_card': context.l10n.card,
      'savings': context.l10n.savings,
      'payments': context.l10n.cash,
      'home': context.l10n.home,
      'shopping_cart': context.l10n.groceries,
      'restaurant': context.l10n.dining,
      'directions_car': context.l10n.transport,
      'shopping_bag': context.l10n.shopping,
      'medical_services': context.l10n.health,
      'movie': context.l10n.entertainment,
      'school': context.l10n.education,
      'work': context.l10n.work,
      'redeem': context.l10n.gift,
      'trending_up': context.l10n.income,
      'category': context.l10n.category,
      'more_horiz': context.l10n.other,
    };

    final palette = <String, Color>{
      context.l10n.teal: LedgerPalette.primary500,
      context.l10n.blue: LedgerPalette.chart2,
      context.l10n.violet: LedgerPalette.chart3,
      context.l10n.amber: LedgerPalette.chart4,
      context.l10n.pink: LedgerPalette.chart5,
      context.l10n.lime: LedgerPalette.chart6,
      context.l10n.orange: LedgerPalette.chart7,
      context.l10n.cyan: LedgerPalette.chart8,
      context.l10n.green: LedgerPalette.financeIncome,
      context.l10n.red: LedgerPalette.financeExpense,
      context.l10n.slate: LedgerPalette.neutral500,
    };

    final theme = context.ledgerTheme;
    final colorValue = color.toUpperCase();
    final colors = {
      for (final entry in palette.entries)
        ledgerColorHex(entry.value): entry.key,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.small,
      children: [
        LedgerSelect<String>(
          label: context.l10n.icon,
          value: icon,
          leading: Icon(LedgerIcons.forId(icon)),
          size: size,
          options: [
            for (final entry in icons.entries)
              LedgerSelectOption(
                value: entry.key,
                label: entry.value,
                icon: LedgerIcons.forId(entry.key),
              ),
            if (!icons.containsKey(icon))
              LedgerSelectOption(
                value: icon,
                label: context.l10n.currentIcon(icon),
                icon: LedgerIcons.forId(icon),
              ),
          ],
          onChanged: onIcon,
          errorText: iconError,
        ),
        LedgerSelect<String>(
          label: context.l10n.color,
          value: colorValue,
          leading: _swatch(context, colorValue),
          size: size,
          options: [
            for (final entry in colors.entries)
              LedgerSelectOption(value: entry.key, label: entry.value),
            if (!colors.containsKey(colorValue))
              LedgerSelectOption(
                value: colorValue,
                label: context.l10n.customColor(colorValue),
              ),
          ],
          itemBuilder: (context, option) => Row(
            spacing: theme.spacing.xSmall,
            children: [
              _swatch(context, option.value),
              Flexible(child: Text(option.label)),
            ],
          ),
          onChanged: onColor,
          errorText: colorError,
        ),
      ],
    );
  }

  Widget _swatch(BuildContext context, String value) => DecoratedBox(
    decoration: BoxDecoration(
      color: ledgerRecordColor(value) ?? context.ledgerTheme.colors.iconMuted,
      shape: BoxShape.circle,
      border: Border.all(color: context.ledgerTheme.colors.borderStrong),
    ),
    child: SizedBox.square(dimension: context.ledgerTheme.layout.iconSmall),
  );
}
