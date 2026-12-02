import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_focus_visibility.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu_lifecycle.dart';
import 'package:material_ui/material_ui.dart';

class LedgerDropdownMenu extends StatelessWidget {
  const LedgerDropdownMenu({
    required this.builder,
    required this.items,
    this.width,
    this.focusNode,
    this.onOpen,
    this.onClose,
    super.key,
  });

  final MenuAnchorChildBuilder builder;
  final List<Widget> items;
  final double? width;
  final FocusNode? focusNode;
  final VoidCallback? onOpen;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final menuWidth = width ?? theme.layout.menuItemWidth + theme.spacing.large;
    final shadow = theme.elevation.overlayPanelShadows.first;
    return LedgerMenuLifecycle(
      builder: (controller) => MenuAnchor(
        controller: controller,
        builder: builder,
        childFocusNode: focusNode,
        onOpen: onOpen,
        onClose: onClose,
        crossAxisUnconstrained: false,
        useRootOverlay: true,
        alignmentOffset: Offset(0, theme.spacing.xXSmall),
        style: MenuStyle(
          alignment: AlignmentDirectional.bottomStart,
          visualDensity: VisualDensity.standard,
          backgroundColor: WidgetStatePropertyAll(theme.colors.popupSurface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          padding: WidgetStatePropertyAll(EdgeInsets.all(theme.spacing.xSmall)),
          minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
          maximumSize: WidgetStatePropertyAll(Size(menuWidth, double.infinity)),
          elevation: WidgetStatePropertyAll(shadow.offset.dy),
          shadowColor: WidgetStatePropertyAll(shadow.color),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: theme.colors.border,
              width: theme.layout.borderWidth,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(theme.radius.large),
            ),
          ),
        ),
        menuChildren: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) SizedBox(height: theme.spacing.xXSmall),
            item,
          ],
        ],
      ),
    );
  }
}

class LedgerMenuItem extends StatelessWidget {
  const LedgerMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconSize,
    this.textStyle,
    this.focusNode,
    this.selected = false,
    this.showCheck = true,
    this.destructive = false,
    this.compact = false,
    this.closeOnActivate = true,
    this.child,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double? iconSize;
  final TextStyle? textStyle;
  final FocusNode? focusNode;
  final bool selected;
  final bool showCheck;
  final bool destructive;
  final bool compact;
  final bool closeOnActivate;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final showFocus = LedgerFocusVisibility.of(context);
    return Semantics(
      selected: selected,
      child: MenuItemButton(
        onPressed: onPressed,
        focusNode: focusNode,
        closeOnActivate: closeOnActivate,
        overflowAxis: compact ? Axis.vertical : Axis.horizontal,
        semanticsLabel: label,
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(
              0,
              compact
                  ? theme.layout.buttonSmallHeight
                  : theme.layout.buttonMediumHeight,
            ),
          ),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: compact ? theme.spacing.xSmall : theme.spacing.small,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(theme.radius.medium),
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            textStyle ??
                (compact
                    ? theme.typography.bodySmall
                    : theme.typography.labelMedium),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return Colors.transparent;
            }
            final pressed = states.contains(WidgetState.pressed);
            final hovered = states.contains(WidgetState.hovered);
            final base = !selected
                ? Colors.transparent
                : destructive
                ? colors.errorContainer
                : colors.controlSelected;
            if (!pressed && !hovered) return base;
            final tint = pressed
                ? colors.interactionPressed
                : colors.interactionHover;
            return Color.alphaBlend(
              destructive ? colors.error.withValues(alpha: tint.a) : tint,
              base,
            );
          }),
          side: WidgetStateProperty.resolveWith(
            (states) => showFocus && states.contains(WidgetState.focused)
                ? BorderSide(
                    color: colors.focusRing,
                    width: theme.layout.selectedBorderWidth,
                  )
                : BorderSide.none,
          ),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.textDisabled;
            }
            if (destructive) {
              return selected ? colors.errorOnContainer : colors.error;
            }
            return selected
                ? colors.controlSelectedContent
                : colors.textPrimary;
          }),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          animationDuration: ledgerAnimationDuration(context),
          mouseCursor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
          ),
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        leadingIcon: icon == null || compact
            ? null
            : Icon(icon, size: iconSize ?? theme.layout.iconMedium),
        trailingIcon: selected && showCheck
            ? Icon(LedgerIcons.check, size: theme.layout.iconSmall)
            : null,
        child:
            child ??
            (compact && icon != null
                ? Row(
                    spacing: theme.spacing.xSmall,
                    children: [
                      Icon(icon, size: iconSize ?? theme.layout.iconSmall),
                      Flexible(
                        child: Text(label, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  )
                : Text(label, overflow: TextOverflow.ellipsis)),
      ),
    );
  }
}
