import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/internal/ledger_focus_visibility.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:material_ui/material_ui.dart';

enum LedgerButtonVariant {
  primary,
  secondary,
  tertiary,
  destructive,
  destructiveText,
}

enum LedgerButtonSize { small, medium, large }

class LedgerButton extends StatelessWidget {
  const LedgerButton({
    required this.label,
    required this.onPressed,
    this.variant = LedgerButtonVariant.primary,
    this.size = LedgerButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.loading = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final LedgerButtonVariant variant;
  final LedgerButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool loading;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final (height, insets, iconSize, gap, textStyle) = switch (size) {
      LedgerButtonSize.small => (
        theme.layout.buttonSmallHeight,
        theme.spacing.small,
        theme.layout.iconSmall,
        6.0,
        theme.typography.labelSmall,
      ),
      LedgerButtonSize.medium => (
        theme.layout.buttonMediumHeight,
        theme.spacing.medium,
        18.0,
        theme.spacing.xSmall,
        theme.typography.labelMedium,
      ),
      LedgerButtonSize.large => (
        theme.layout.buttonLargeHeight,
        theme.spacing.large,
        theme.layout.iconMedium,
        theme.spacing.xSmall,
        theme.typography.labelLarge,
      ),
    };
    final colors = theme.colors;
    final style = _buttonStyle(
      context,
      minimumSize: Size(0, height),
      padding: EdgeInsets.symmetric(horizontal: insets),
      background: (states) {
        if (states.contains(WidgetState.disabled)) {
          return switch (variant) {
            LedgerButtonVariant.tertiary ||
            LedgerButtonVariant.destructiveText => Colors.transparent,
            LedgerButtonVariant.secondary => colors.surface,
            _ => colors.controlDisabledBackground,
          };
        }
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        return switch (variant) {
          LedgerButtonVariant.primary =>
            pressed
                ? colors.primaryPressed
                : hovered
                ? colors.primaryHover
                : colors.primary,
          LedgerButtonVariant.secondary =>
            pressed
                ? Color.alphaBlend(colors.interactionPressed, colors.surface)
                : hovered
                ? Color.alphaBlend(colors.interactionHover, colors.surface)
                : colors.surface,
          LedgerButtonVariant.tertiary || LedgerButtonVariant.destructiveText =>
            pressed
                ? colors.interactionPressed
                : hovered
                ? colors.interactionHover
                : Colors.transparent,
          LedgerButtonVariant.destructive =>
            pressed
                ? colors.errorPressed
                : hovered
                ? colors.errorHover
                : colors.error,
        };
      },
      foreground: switch (variant) {
        LedgerButtonVariant.primary ||
        LedgerButtonVariant.destructive => colors.primaryOn,
        LedgerButtonVariant.secondary => colors.textPrimary,
        LedgerButtonVariant.tertiary => colors.primary,
        LedgerButtonVariant.destructiveText => colors.error,
      },
      pressedForeground: variant == LedgerButtonVariant.tertiary
          ? colors.primaryPressed
          : null,
      textStyle: textStyle,
      side: (states) {
        if (variant != LedgerButtonVariant.secondary) return BorderSide.none;
        return BorderSide(
          color: states.contains(WidgetState.disabled)
              ? colors.borderSubtle
              : colors.borderStrong,
          width: theme.layout.borderWidth,
        );
      },
    );
    return TextButton(
      focusNode: focusNode,
      onPressed: loading ? null : onPressed,
      style: style,
      child: Row(
        spacing: gap,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            SizedBox.square(
              dimension: iconSize,
              child: CircularProgressIndicator(
                color: colors.controlDisabledContent,
                strokeWidth: theme.layout.selectedBorderWidth,
                value: ledgerAnimationDuration(context) == Duration.zero
                    ? 0.75
                    : null,
              ),
            )
          else if (leadingIcon case final icon?)
            Icon(icon, size: iconSize),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (trailingIcon case final icon?) Icon(icon, size: iconSize),
        ],
      ),
    );
  }
}

class LedgerIconButton extends StatelessWidget {
  const LedgerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = LedgerButtonSize.medium,
    this.iconSize,
    this.focusNode,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final LedgerButtonSize size;
  final double? iconSize;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final (extent, defaultIconSize) = switch (size) {
      LedgerButtonSize.small => (theme.layout.buttonSmallHeight, 18.0),
      LedgerButtonSize.medium => (
        theme.layout.buttonMediumHeight,
        theme.layout.iconMedium,
      ),
      LedgerButtonSize.large => (
        theme.layout.buttonLargeHeight,
        theme.layout.iconLarge,
      ),
    };
    final colors = theme.colors;
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: TextButton(
          onPressed: onPressed,
          focusNode: focusNode,
          style: _buttonStyle(
            context,
            minimumSize: Size.square(extent),
            padding: EdgeInsets.zero,
            background: (states) {
              if (states.contains(WidgetState.disabled)) {
                return colors.controlDisabledBackground;
              }
              if (states.contains(WidgetState.pressed)) {
                return colors.controlBackgroundPressed;
              }
              if (states.contains(WidgetState.hovered)) {
                return colors.controlBackgroundHover;
              }
              return colors.controlBackground;
            },
            foreground: colors.iconPrimary,
          ),
          child: Icon(icon, size: iconSize ?? defaultIconSize),
        ),
      ),
    );
  }
}

ButtonStyle _buttonStyle(
  BuildContext context, {
  required Size minimumSize,
  required EdgeInsetsGeometry padding,
  required Color Function(Set<WidgetState>) background,
  required Color foreground,
  Color? pressedForeground,
  TextStyle? textStyle,
  BorderSide Function(Set<WidgetState>)? side,
}) {
  final theme = context.ledgerTheme;
  final showFocus = LedgerFocusVisibility.of(context);
  return ButtonStyle(
    minimumSize: WidgetStatePropertyAll(minimumSize),
    padding: WidgetStatePropertyAll(padding),
    textStyle: WidgetStatePropertyAll(textStyle),
    backgroundColor: WidgetStateProperty.resolveWith(background),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? theme.colors.controlDisabledContent
          : states.contains(WidgetState.pressed)
          ? pressedForeground ?? foreground
          : foreground,
    ),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    splashFactory: NoSplash.splashFactory,
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.radius.large),
      ),
    ),
    side: WidgetStateProperty.resolveWith((states) {
      if (showFocus && states.contains(WidgetState.focused)) {
        return BorderSide(
          color: theme.colors.focusRing,
          width: theme.layout.selectedBorderWidth,
        );
      }
      return side?.call(states) ?? BorderSide.none;
    }),
    mouseCursor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
    ),
    animationDuration: ledgerAnimationDuration(context),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.standard,
  );
}
