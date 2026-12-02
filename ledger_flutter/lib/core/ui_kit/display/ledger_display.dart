import 'package:ledger/core/theme/ledger_color_scheme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:material_ui/material_ui.dart';

enum LedgerTone {
  neutral,
  success,
  warning,
  danger,
  information;

  Color container(LedgerColorScheme colors) => switch (this) {
    neutral => colors.surfaceSecondary,
    success => colors.successContainer,
    warning => colors.warningContainer,
    danger => colors.errorContainer,
    information => colors.infoContainer,
  };

  Color onContainer(LedgerColorScheme colors) => switch (this) {
    neutral => colors.textSecondary,
    success => colors.successOnContainer,
    warning => colors.warningOnContainer,
    danger => colors.errorOnContainer,
    information => colors.infoOnContainer,
  };
}

class LedgerBadge extends StatelessWidget {
  const LedgerBadge({
    required this.label,
    this.tone = LedgerTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final LedgerTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final foreground = tone.onContainer(theme.colors);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.xSmall,
        vertical: theme.spacing.xXSmall,
      ),
      decoration: BoxDecoration(
        color: tone.container(theme.colors),
        borderRadius: BorderRadius.circular(theme.radius.medium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.xXSmall,
        children: [
          if (icon case final symbol?)
            Icon(symbol, size: theme.layout.iconSmall, color: foreground),
          Flexible(
            child: Text(
              label,
              style: theme.typography.captionMedium.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

enum LedgerProgressState { normal, warning, exceeded }

class LedgerProgressIndicator extends StatelessWidget {
  const LedgerProgressIndicator({
    required this.value,
    this.state = LedgerProgressState.normal,
    this.semanticLabel,
    this.semanticValue,
    super.key,
  });

  final double value;
  final LedgerProgressState state;
  final String? semanticLabel;
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final visual = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    final fill = switch (state) {
      LedgerProgressState.normal => theme.colors.primary,
      LedgerProgressState.warning => theme.colors.warning,
      LedgerProgressState.exceeded => theme.colors.error,
    };
    final radius = BorderRadius.circular(theme.radius.small);
    return Semantics(
      label: semanticLabel,
      value: semanticValue,
      child: LayoutBuilder(
        builder: (context, constraints) => SizedBox(
          height: theme.layout.progressTrackHeight,
          width: constraints.hasBoundedWidth
              ? constraints.maxWidth
              : theme.layout.progressTrackWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.surfaceTertiary,
              borderRadius: radius,
            ),
            child: TweenAnimationBuilder<double>(
              duration: ledgerAnimationDuration(context),
              curve: theme.motion.themeCurve,
              tween: Tween(end: visual),
              builder: (context, fraction, child) => Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: fraction,
                  heightFactor: 1,
                  child: child,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(color: fill, borderRadius: radius),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
