import 'package:intl/intl.dart';
import 'package:ledger/core/formatting/ledger_money.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/display/ledger_display.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LedgerSurface extends StatelessWidget {
  const LedgerSurface({
    required this.child,
    this.padding,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Container(
      padding: padding ?? EdgeInsets.all(theme.spacing.medium),
      decoration: BoxDecoration(
        color: theme.colors.cardBackground,
        borderRadius: BorderRadius.circular(theme.radius.card),
        border: Border.all(
          color: theme.colors.cardBorder,
          width: theme.layout.borderWidth,
        ),
      ),
      child: child,
    );
  }
}

class LedgerKpiCard extends StatelessWidget {
  const LedgerKpiCard({
    required this.label,
    required this.amount,
    required this.currency,
    this.locale = 'en',
    this.icon,
    this.changeLabel,
    this.changeTone = LedgerTone.neutral,
    this.subtitle,
    this.prominent = false,
    this.compact = false,
    this.showPositiveSign = false,
    this.valueColor,
    super.key,
  }) : value = null;

  const LedgerKpiCard.value({
    required this.label,
    required this.value,
    this.prominent = false,
    this.compact = false,
    this.valueColor,
    this.subtitle,
    super.key,
  }) : amount = null,
       currency = null,
       locale = 'en',
       icon = null,
       changeLabel = null,
       changeTone = LedgerTone.neutral,
       showPositiveSign = false;

  final String? value;
  final String label;
  final int? amount;
  final String? currency;
  final String locale;
  final IconData? icon;
  final String? changeLabel;
  final LedgerTone changeTone;
  final String? subtitle;
  final bool prominent;
  final bool compact;
  final bool showPositiveSign;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final money =
        value ??
        LedgerMoney.format(
          amount!,
          currency: currency!,
          locale: locale,
        );
    final amountStyle =
        (prominent ? theme.typography.numberHero : theme.typography.numberLarge)
            .copyWith(color: valueColor ?? theme.colors.textPrimary);
    return LedgerSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: compact ? theme.spacing.xSmall : theme.spacing.medium,
        children: [
          Row(
            spacing: theme.spacing.xSmall,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.typography.labelMedium.copyWith(
                    color: theme.colors.textSecondary,
                  ),
                ),
              ),
              if (icon case final symbol?)
                Icon(
                  symbol,
                  size: theme.layout.iconMedium,
                  color: theme.colors.iconSecondary,
                ),
            ],
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.textScalerOf(
                    context,
                  ).scale(amountStyle.fontSize!) *
                  amountStyle.height!,
            ),
            child: FittedBox(
              alignment: AlignmentDirectional.centerStart,
              fit: BoxFit.scaleDown,
              child: Text(
                showPositiveSign && amount! > 0 ? '+$money' : money,
                style: amountStyle,
              ),
            ),
          ),
          if (changeLabel case final text?)
            LedgerBadge(label: text, tone: changeTone),
          if (subtitle case final text?)
            Text(
              text,
              style: theme.typography.captionRegular.copyWith(
                color: theme.colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class LedgerAccountCard extends StatelessWidget {
  const LedgerAccountCard({
    required this.name,
    required this.balance,
    required this.currency,
    this.locale = 'en',
    this.icon,
    this.accountTypeLabel,
    this.subtitle,
    this.iconColor,
    this.actions,
    this.compact = false,
    super.key,
  });

  final String name;
  final int balance;
  final String currency;
  final String locale;
  final IconData? icon;
  final String? accountTypeLabel;
  final String? subtitle;
  final Color? iconColor;
  final Widget? actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final heading = _CardHeading(label: name, icon: icon, iconColor: iconColor);
    final type = Text(
      accountTypeLabel == null ? currency : '$accountTypeLabel · $currency',
      style: theme.typography.bodySmall.copyWith(
        color: theme.colors.textSecondary,
      ),
    );
    return LedgerSurface(
      padding: compact ? EdgeInsets.all(theme.spacing.large) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.medium,
        children: [
          Row(
            spacing: compact ? theme.spacing.small : 0,
            crossAxisAlignment: compact
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: theme.spacing.xSmall,
                        children: [heading, type],
                      )
                    : heading,
              ),
              ?actions,
            ],
          ),
          if (!compact) type,
          FittedBox(
            alignment: AlignmentDirectional.centerStart,
            fit: BoxFit.scaleDown,
            child: Text(
              LedgerMoney.format(balance, currency: currency, locale: locale),
              style: theme.typography.numberLarge.copyWith(
                color: theme.colors.textPrimary,
              ),
            ),
          ),
          if (subtitle case final text?)
            Text(
              text,
              style: theme.typography.captionRegular.copyWith(
                color: theme.colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

enum LedgerBudgetStatus { onTrack, approachingLimit, atLimit, exceeded }

LedgerBudgetStatus ledgerBudgetStatus(num usage) => switch (usage) {
  > 100 => LedgerBudgetStatus.exceeded,
  == 100 => LedgerBudgetStatus.atLimit,
  >= 80 => LedgerBudgetStatus.approachingLimit,
  _ => LedgerBudgetStatus.onTrack,
};

String ledgerBudgetPercentage(num usage, String locale) =>
    (NumberFormat.decimalPercentPattern(
      locale: locale,
      decimalDigits: 1,
    )..minimumFractionDigits = 0).format(usage.isFinite ? usage / 100 : 0);

class LedgerBudgetCard extends StatelessWidget {
  const LedgerBudgetCard({
    required this.category,
    required this.spent,
    required this.limit,
    required this.remaining,
    required this.percentUsed,
    required this.currency,
    required this.status,
    this.locale = 'en',
    this.icon,
    this.iconColor,
    this.actions,
    this.onPressed,
    this.statusLabel,
    this.showStatus = true,
    this.percentLabel,
    this.remainingLabel,
    this.compact = false,
    super.key,
  });

  final String category;
  final int spent;
  final int limit;
  final int remaining;
  final num percentUsed;
  final String currency;
  final LedgerBudgetStatus status;
  final String locale;
  final IconData? icon;
  final Color? iconColor;
  final Widget? actions;
  final VoidCallback? onPressed;
  final String? statusLabel;
  final bool showStatus;
  final String Function(String formattedPercent)? percentLabel;
  final String Function(String formattedAmount)? remainingLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final (progress, tone, defaultStatusLabel) = switch (status) {
      LedgerBudgetStatus.onTrack => (
        LedgerProgressState.normal,
        LedgerTone.neutral,
        context.l10n.onTrack,
      ),
      LedgerBudgetStatus.approachingLimit => (
        LedgerProgressState.warning,
        LedgerTone.warning,
        context.l10n.nearLimit,
      ),
      LedgerBudgetStatus.atLimit => (
        compact ? LedgerProgressState.warning : LedgerProgressState.normal,
        compact ? LedgerTone.warning : LedgerTone.neutral,
        context.l10n.atLimit,
      ),
      LedgerBudgetStatus.exceeded => (
        LedgerProgressState.exceeded,
        LedgerTone.danger,
        context.l10n.exceeded,
      ),
    };
    final percent = ledgerBudgetPercentage(percentUsed, locale);
    final remainingAmount = LedgerMoney.format(
      remaining,
      currency: currency,
      locale: locale,
    );
    final secondary = theme.typography.captionRegular.copyWith(
      color: theme.colors.textSecondary,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: compact ? theme.spacing.xSmall : theme.spacing.medium,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            end: actions == null
                ? 0
                : theme.layout.buttonSmallHeight + theme.spacing.xSmall,
          ),
          child: _CardHeading(
            label: category,
            icon: icon,
            iconColor: iconColor,
          ),
        ),
        Text.rich(
          TextSpan(
            style: theme.typography.bodySmall.copyWith(
              color: theme.colors.textSecondary,
            ),
            children: [
              TextSpan(
                text: LedgerMoney.format(
                  spent,
                  currency: currency,
                  locale: locale,
                ),
                style: TextStyle(color: theme.colors.textPrimary),
              ),
              const TextSpan(text: ' / '),
              TextSpan(
                text: LedgerMoney.format(
                  limit,
                  currency: currency,
                  locale: locale,
                ),
              ),
            ],
          ),
        ),
        LedgerProgressIndicator(value: percentUsed / 100, state: progress),
        Text(percentLabel?.call(percent) ?? percent, style: secondary),
        Text(
          remainingLabel?.call(remainingAmount) ?? remainingAmount,
          style: remaining < 0
              ? secondary.copyWith(color: theme.colors.error)
              : secondary,
        ),
        if (showStatus)
          LedgerBadge(label: statusLabel ?? defaultStatusLabel, tone: tone),
      ],
    );
    final surface = LedgerSurface(
      child: actions == null
          ? content
          : Stack(
              children: [
                content,
                PositionedDirectional(top: 0, end: 0, child: actions!),
              ],
            ),
    );
    if (onPressed == null) return surface;
    final radius = BorderRadius.circular(theme.radius.card);
    return LedgerInteractive(
      onPressed: onPressed,
      borderRadius: radius,
      builder: (context, states) => AnimatedContainer(
        duration: ledgerAnimationDuration(context),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? theme.colors.focusRing
                : states.contains(WidgetState.hovered)
                ? theme.colors.borderStrong
                : Colors.transparent,
          ),
        ),
        child: surface,
      ),
    );
  }
}

class _CardHeading extends StatelessWidget {
  const _CardHeading({required this.label, this.icon, this.iconColor});

  final String label;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Row(
      spacing: theme.spacing.xSmall,
      children: [
        if (icon case final symbol?)
          Icon(
            symbol,
            size: theme.layout.iconMedium,
            color: iconColor ?? theme.colors.iconSecondary,
          ),
        Expanded(
          child: Text(
            label,
            style: theme.typography.labelMedium.copyWith(
              color: theme.colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
