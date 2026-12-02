import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/display/ledger_display.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger_client/ledger_client.dart' show TransactionType;
import 'package:material_ui/material_ui.dart';

class LedgerTransactionRow extends StatelessWidget {
  const LedgerTransactionRow({
    required this.title,
    required this.type,
    required this.amount,
    required this.currency,
    this.locale = 'en',
    this.icon,
    this.category,
    this.dateLabel,
    this.description,
    this.account,
    this.actions,
    this.compact = false,
    this.preferInlineAmount = false,
    this.backgroundColor,
    this.iconAccent,
    super.key,
  });

  final String title;
  final TransactionType type;
  final int amount;
  final String currency;
  final String locale;
  final IconData? icon;
  final String? category;
  final String? dateLabel;
  final String? description;
  final String? account;
  final Widget? actions;
  final bool compact;
  final bool preferInlineAmount;
  final Color? backgroundColor;
  final Color? iconAccent;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final (accent, container, onContainer, defaultIcon) = switch (type) {
      TransactionType.income => (
        colors.income,
        colors.incomeContainer,
        colors.incomeOnContainer,
        LedgerIcons.income,
      ),
      TransactionType.expense => (
        colors.expense,
        colors.expenseContainer,
        colors.expenseOnContainer,
        LedgerIcons.expense,
      ),
      TransactionType.transfer => (
        colors.transfer,
        colors.transferContainer,
        colors.transferOnContainer,
        LedgerIcons.transfer,
      ),
    };
    final negativeAmount = type == TransactionType.expense && amount > 0
        ? -amount
        : amount;
    final money = LedgerMoney.format(
      negativeAmount,
      currency: currency,
      locale: locale,
    );
    final amountLabel = type == TransactionType.income && amount > 0
        ? '+$money'
        : money;
    final supportingText = [category, dateLabel].nonNulls.join(' · ');
    final secondary = theme.typography.captionRegular.copyWith(
      color: colors.textSecondary,
    );
    final values = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: theme.spacing.xXSmall,
      children: [
        if (type == TransactionType.transfer)
          Icon(
            LedgerIcons.transfer,
            color: accent,
            size: theme.layout.iconSmall,
          ),
        Text(
          amountLabel,
          textAlign: TextAlign.end,
          style: theme.typography.labelMedium.copyWith(color: accent),
        ),
        ?actions,
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < (preferInlineAmount ? 272 : 360) ||
            MediaQuery.textScalerOf(context).scale(14) > 20;
        final details = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: theme.spacing.xXSmall,
          children: [
            Text(
              title,
              style: theme.typography.bodySmallMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
            if (supportingText.isNotEmpty)
              Text(supportingText, style: secondary),
            if (description case final text?) Text(text, style: secondary),
            if (account case final text?)
              Text(text, style: secondary.copyWith(color: colors.textMuted)),
            if (stacked) values,
          ],
        );
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.small,
            vertical: compact ? theme.spacing.xSmall : theme.spacing.small,
          ),
          color: backgroundColor ?? colors.cardBackground,
          child: Row(
            spacing: theme.spacing.small,
            children: [
              Container(
                height: theme.layout.buttonSmallHeight,
                width: theme.layout.buttonSmallHeight,
                decoration: BoxDecoration(
                  color: container,
                  border: iconAccent == null
                      ? null
                      : Border.all(color: iconAccent!),
                  borderRadius: BorderRadius.circular(theme.radius.medium),
                ),
                child: Icon(
                  icon ?? defaultIcon,
                  size: theme.layout.iconMedium,
                  color: onContainer,
                ),
              ),
              Expanded(child: details),
              if (!stacked)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.45,
                  ),
                  child: values,
                ),
            ],
          ),
        );
      },
    );
  }
}

class LedgerCategoryRow extends StatelessWidget {
  const LedgerCategoryRow({
    required this.label,
    this.amount,
    this.currency,
    this.locale = 'en',
    this.icon,
    this.iconColor,
    this.shareLabel,
    this.progress,
    this.actions,
    super.key,
  });

  final String label;
  final int? amount;
  final String? currency;
  final String locale;
  final IconData? icon;
  final Color? iconColor;
  final String? shareLabel;
  final double? progress;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final amount = this.amount;
        final currency = this.currency;
        final hasMetrics = amount != null && currency != null;
        final stacked =
            hasMetrics &&
            (constraints.maxWidth < 340 ||
                MediaQuery.textScalerOf(context).scale(14) > 20);
        final values = Wrap(
          spacing: theme.spacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (hasMetrics)
              Text(
                LedgerMoney.format(amount, currency: currency, locale: locale),
                style: theme.typography.labelMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            if (shareLabel case final text?)
              Text(
                text,
                style: theme.typography.captionRegular.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ?actions,
          ],
        );
        return ColoredBox(
          color: colors.cardBackground,
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.small),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacing.small,
              children: [
                Row(
                  spacing: theme.spacing.small,
                  children: [
                    Icon(
                      icon ?? LedgerIcons.category,
                      size: theme.layout.iconMedium,
                      color: iconColor ?? colors.iconSecondary,
                    ),
                    Expanded(
                      child: Text(
                        label,
                        style: theme.typography.bodySmallMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (!hasMetrics)
                      ?actions
                    else if (!stacked)
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: values,
                        ),
                      ),
                  ],
                ),
                if (stacked) values,
                if (progress case final value?)
                  LedgerProgressIndicator(value: value),
              ],
            ),
          ),
        );
      },
    );
  }
}
