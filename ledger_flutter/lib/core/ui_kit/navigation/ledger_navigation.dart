import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/theme/ledger_typography.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/controls/ledger_controls.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu_lifecycle.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LedgerSidebarItem extends StatelessWidget {
  const LedgerSidebarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
    this.iconSize,
    this.iconColor,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onPressed;
  final double? iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return _NavigationButton(
      selected: selected,
      onPressed: onPressed,
      borderRadius: BorderRadius.circular(theme.radius.medium),
      builder: (context, foreground) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: theme.layout.buttonMediumHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.layout.sidebarItemHorizontalPadding,
                vertical: theme.layout.sidebarItemVerticalPadding,
              ),
              child: Row(
                spacing: theme.spacing.xSmall,
                children: [
                  Icon(
                    icon,
                    size: iconSize ?? theme.layout.iconMedium,
                    color: iconColor ?? foreground,
                  ),
                  Flexible(
                    child: Text(
                      label,
                      style: theme.typography.bodySmallMedium.copyWith(
                        color: foreground,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (selected)
            SizedBox(
              width: theme.layout.selectedBorderWidth,
              height: theme.layout.iconMedium,
              child: ColoredBox(color: theme.colors.primary),
            ),
        ],
      ),
    );
  }
}

class LedgerBottomItem extends StatelessWidget {
  const LedgerBottomItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
    this.iconSize,
    this.iconColor,
    this.sharedIndicator = false,
    this.iconOnly = false,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onPressed;
  final double? iconSize;
  final Color? iconColor;
  final bool sharedIndicator;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: theme.layout.bottomItemWidth),
      child: _NavigationButton(
        selected: selected,
        onPressed: onPressed,
        borderRadius: BorderRadius.circular(theme.radius.pill),
        paintSelection: !sharedIndicator,
        semanticLabel: iconOnly ? label : null,
        builder: (context, foreground) => Stack(
          alignment: Alignment.topCenter,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: iconOnly
                    ? theme.layout.buttonMediumHeight
                    : theme.layout.bottomItemHeight,
              ),
              child: SizedBox(
                width: theme.layout.bottomItemWidth,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: theme.spacing.xXSmall,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: theme.spacing.xXSmall,
                    children: [
                      Icon(
                        icon,
                        size: iconSize ?? theme.layout.iconMedium,
                        color: iconColor ?? foreground,
                      ),
                      if (!iconOnly)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: theme.spacing.xXSmall,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: theme.typography.labelSmall.copyWith(
                                color: onPressed == null || selected
                                    ? foreground
                                    : theme.colors.textSecondary,
                                fontSize: LedgerTypography.size2xs,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (selected && !sharedIndicator)
              SizedBox(
                width: theme.layout.iconLarge,
                height: theme.layout.selectedBorderWidth,
                child: ColoredBox(color: theme.colors.primary),
              ),
          ],
        ),
      ),
    );
  }
}

class LedgerTabItem extends StatelessWidget {
  const LedgerTabItem({
    required this.label,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return _NavigationButton(
      selected: selected,
      onPressed: onPressed,
      tab: true,
      borderRadius: BorderRadius.zero,
      builder: (context, foreground) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: theme.layout.selectedBorderWidth,
              color: selected ? theme.colors.primary : Colors.transparent,
            ),
          ),
        ),
        child: Container(
          constraints: BoxConstraints(
            minHeight: theme.layout.buttonMediumHeight,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.small,
            vertical: theme.spacing.xSmall,
          ),
          child: Center(
            child: Text(
              label,
              style: theme.typography.bodySmallMedium.copyWith(
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LedgerTabSelector<T extends Object> extends StatelessWidget {
  const LedgerTabSelector({
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.disabledValues = const {},
    super.key,
  });

  final List<LedgerChoice<T>> tabs;
  final T? value;
  final ValueChanged<T>? onChanged;
  final Set<T> disabledValues;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.colors.divider,
            width: theme.layout.borderWidth,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final tab in tabs)
              LedgerTabItem(
                key: ValueKey(tab.value),
                label: tab.label,
                selected: value == tab.value,
                onPressed:
                    onChanged == null || disabledValues.contains(tab.value)
                    ? null
                    : () => onChanged!(tab.value),
              ),
          ],
        ),
      ),
    );
  }
}

class LedgerPageHeader extends StatelessWidget {
  const LedgerPageHeader({
    required this.title,
    this.subtitle,
    this.leading,
    this.action,
    this.onBack,
    this.compact,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? action;
  final VoidCallback? onBack;
  final bool? compact;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final loc = MaterialLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = compact ?? constraints.maxWidth < 480;
        return Container(
          alignment: AlignmentDirectional.centerStart,
          constraints: BoxConstraints(
            minHeight: isCompact
                ? theme.layout.buttonLargeHeight
                : theme.layout.inputLargeHeight,
          ),
          padding: isCompact
              ? EdgeInsets.symmetric(
                  horizontal: theme.layout.mobilePagePadding,
                  vertical: theme.spacing.xXSmall,
                )
              : EdgeInsets.zero,
          child: Row(
            spacing: isCompact ? theme.spacing.xSmall : theme.spacing.xLarge,
            children: [
              if (leading case final item?)
                item
              else if (onBack != null)
                LedgerIconButton(
                  icon: LedgerIcons.back,
                  tooltip: loc.backButtonTooltip,
                  onPressed: onBack,
                  iconSize: theme.layout.iconLarge,
                ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: theme.spacing.xXSmall,
                  children: [
                    Semantics(
                      container: true,
                      headingLevel: 1,
                      child: Text(
                        title,
                        style:
                            (isCompact
                                    ? theme.typography.headingH5
                                    : theme.typography.headingH3)
                                .copyWith(color: theme.colors.textPrimary),
                      ),
                    ),
                    if (subtitle case final text? when !isCompact)
                      Text(
                        text,
                        style: theme.typography.bodySmall.copyWith(
                          color: theme.colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (action case final item?) Flexible(child: item),
            ],
          ),
        );
      },
    );
  }
}

class LedgerProfileTile extends StatelessWidget {
  const LedgerProfileTile({
    required this.name,
    required this.onPressed,
    this.subtitle,
    this.initials,
    this.avatar,
    this.open = false,
    this.focusNode,
    super.key,
  });

  final String name;
  final String? subtitle;
  final String? initials;
  final Widget? avatar;
  final bool open;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final radius = BorderRadius.circular(theme.radius.large);
    return SizedBox(
      width: theme.layout.userProfileWidth,
      child: Semantics(
        label: [name, ?subtitle].join(', '),
        button: true,
        expanded: open,
        enabled: onPressed != null,
        child: LedgerInteractive(
          onPressed: onPressed,
          borderRadius: radius,
          focusNode: focusNode,
          builder: (context, states) => AnimatedContainer(
            duration: ledgerAnimationDuration(context),
            curve: theme.motion.themeCurve,
            padding: EdgeInsets.all(theme.spacing.xSmall),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: open || states.contains(WidgetState.pressed)
                  ? colors.controlBackgroundPressed
                  : states.contains(WidgetState.hovered)
                  ? colors.controlBackgroundHover
                  : colors.controlBackground,
              border: states.contains(WidgetState.focused)
                  ? Border.all(
                      color: colors.focusRing,
                      width: theme.layout.selectedBorderWidth,
                    )
                  : null,
            ),
            child: ExcludeSemantics(
              child: Row(
                spacing: theme.spacing.xSmall,
                children: [
                  if (avatar case final content?)
                    SizedBox.square(
                      dimension: theme.spacing.xXLarge,
                      child: ClipOval(child: content),
                    )
                  else if (initials case final text?)
                    Container(
                      width: theme.spacing.xXLarge,
                      height: theme.spacing.xXLarge,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primaryContainer,
                      ),
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: theme.typography.labelSmall.copyWith(
                          color: colors.primaryOnContainer,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: theme.spacing.xXSmall,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.labelSmall.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        if (subtitle case final text?)
                          Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.captionRegular.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    LedgerIcons.settings,
                    size: theme.layout.iconMedium,
                    color: colors.iconSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LedgerProfileMenu extends StatefulWidget {
  const LedgerProfileMenu({
    required this.name,
    required this.onSettings,
    required this.onSignOut,
    this.subtitle,
    this.initials,
    this.avatar,
    this.mobileGutter,
    super.key,
  });

  final String name;
  final String? subtitle;
  final String? initials;
  final Widget? avatar;
  final double? mobileGutter;
  final VoidCallback onSettings;
  final VoidCallback? onSignOut;

  @override
  State<LedgerProfileMenu> createState() => _LedgerProfileMenuState();
}

class _LedgerProfileMenuState extends State<LedgerProfileMenu>
    with SingleTickerProviderStateMixin {
  final _menu = MenuController();
  final _focusNode = FocusNode();
  final _menuFocus = FocusScopeNode();
  late final _animation = AnimationController(vsync: this)
    ..addStatusListener(_handleStatus);
  VoidCallback? _hide;
  bool _open = false;
  bool _closing = false;
  bool _immediateClose = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.ledgerTheme.motion;
    final reduced = MediaQuery.disableAnimationsOf(context);
    _animation
      ..duration = reduced ? Duration.zero : motion.profileMenuOpen
      ..reverseDuration = reduced ? Duration.zero : motion.profileMenuClose;
  }

  void _handleStatus(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    final hide = _hide;
    _hide = null;
    hide?.call();
  }

  void _show(Offset? _, VoidCallback showOverlay) {
    _hide = null;
    setState(() => _closing = false);
    showOverlay();
    _animation.forward();
  }

  void _close(VoidCallback hideOverlay) {
    if (_immediateClose) {
      _hide = null;
      _animation.value = 0;
      hideOverlay();
      return;
    }
    if (_closing) return;
    if (!_menu.isOpen || _animation.isDismissed) {
      hideOverlay();
      return;
    }
    if (_menuFocus.hasFocus) _focusNode.requestFocus();
    setState(() => _closing = true);
    _hide = hideOverlay;
    _animation.reverse();
  }

  void _dismissImmediately() {
    _immediateClose = true;
    try {
      _menu.close();
    } finally {
      _immediateClose = false;
    }
  }

  void _select(VoidCallback action) {
    _dismissImmediately();
    action();
  }

  void _focusMenu({required bool first}) {
    final items = _menuFocus.traversalDescendants;
    (first ? items.firstOrNull : items.lastOrNull)?.requestFocus();
  }

  @override
  void dispose() {
    _animation.dispose();
    _menuFocus.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LedgerMenuLifecycle(
    controller: _menu,
    onNavigate: _dismissImmediately,
    builder: (menu) => RawMenuAnchor(
      controller: menu,
      childFocusNode: _focusNode,
      useRootOverlay: true,
      onOpenRequested: _show,
      onCloseRequested: _close,
      onOpen: () => setState(() => _open = true),
      onClose: () {
        if (mounted) {
          setState(() {
            _open = false;
            _closing = false;
          });
        }
      },
      builder: (context, controller, _) {
        void toggle() {
          if (controller.isOpen) {
            controller.close();
          } else {
            controller.open();
          }
        }

        final open = _open && !_closing;
        final trigger = widget.mobileGutter != null
            ? _buildCircularButton(context, open: open, onPressed: toggle)
            : LedgerProfileTile(
                name: widget.name,
                subtitle: widget.subtitle,
                initials: widget.initials,
                avatar: widget.avatar,
                focusNode: _focusNode,
                open: open,
                onPressed: toggle,
              );
        return CallbackShortcuts(
          bindings: open
              ? {
                  const SingleActivator(LogicalKeyboardKey.escape):
                      controller.close,
                  const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                      _focusMenu(first: true),
                  const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                      _focusMenu(first: false),
                }
              : const {},
          child: trigger,
        );
      },
      overlayBuilder: _buildOverlay,
    ),
  );

  Widget _buildCircularButton(
    BuildContext context, {
    required bool open,
    required VoidCallback onPressed,
  }) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final initials = widget.initials;
    return Semantics(
      label: context.l10n.profile,
      button: true,
      expanded: open,
      child: LedgerNavigationGlass(
        radius: theme.radius.pill,
        child: LedgerInteractive(
          focusNode: _focusNode,
          borderRadius: BorderRadius.circular(theme.radius.pill),
          onPressed: onPressed,
          builder: (context, states) => DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: open || states.contains(WidgetState.pressed)
                  ? colors.navigationItemActiveBackground
                  : states.contains(WidgetState.hovered)
                  ? colors.controlBackgroundHover
                  : null,
              border: states.contains(WidgetState.focused)
                  ? Border.all(
                      color: colors.focusRing,
                      width: theme.layout.selectedBorderWidth,
                    )
                  : null,
            ),
            child: Padding(
              padding: EdgeInsets.all(theme.spacing.xSmall),
              child: ExcludeSemantics(
                child: ClipOval(
                  child: SizedBox.expand(
                    key: const ValueKey('profile-button-avatar'),
                    child:
                        widget.avatar ??
                        ColoredBox(
                          color: colors.primaryContainer,
                          child: Center(
                            child: initials == null
                                ? Icon(
                                    LedgerIcons.profile,
                                    color: colors.primaryOnContainer,
                                    size: theme.layout.iconLarge,
                                  )
                                : FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      initials,
                                      maxLines: 1,
                                      style: theme.typography.labelLarge
                                          .copyWith(
                                            color: colors.primaryOnContainer,
                                          ),
                                    ),
                                  ),
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context, RawMenuOverlayInfo info) {
    final theme = context.ledgerTheme;
    final mobileGutter = widget.mobileGutter;
    final gap = mobileGutter == null
        ? theme.spacing.xXSmall
        : theme.spacing.xSmall;
    final inset = theme.spacing.xSmall;
    final safe = MediaQueryData.fromView(View.of(context)).padding;
    final left = mobileGutter == null ? inset : safe.left + mobileGutter;
    final right = mobileGutter == null ? inset : safe.right + mobileGutter;
    final availableWidth = math.max<double>(
      0,
      info.overlaySize.width - left - right,
    );
    final width = mobileGutter == null
        ? math.min(theme.layout.sidebarWidth, availableWidth)
        : math.min(
            availableWidth,
            ((info.overlaySize.width - safe.left - safe.right) * 0.65).clamp(
              220.0,
              340.0,
            ),
          );
    final anchor = info.anchorRect;
    final above = anchor.top - gap - inset - safe.top;
    final below = info.overlaySize.height - anchor.bottom - gap - inset;
    final showAbove = mobileGutter != null || above >= below;
    final start = mobileGutter != null
        ? anchor.right - width
        : anchor.center.dx - width / 2;
    return Positioned(
      left: start.clamp(
        left,
        math.max(left, info.overlaySize.width - width - right),
      ),
      top: showAbove ? null : anchor.bottom + gap,
      bottom: showAbove ? info.overlaySize.height - anchor.top + gap : null,
      width: width,
      child: FadeTransition(
        key: const ValueKey('profile-menu-transition'),
        opacity: _animation.drive(CurveTween(curve: Curves.easeOut)),
        child: ExcludeFocus(
          excluding: _closing,
          child: ExcludeSemantics(
            excluding: _closing,
            child: IgnorePointer(
              ignoring: _closing,
              child: TapRegion(
                groupId: info.tapRegionGroupId,
                onTapOutside: (_) => _menu.close(),
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.escape):
                        _menu.close,
                  },
                  child: FocusScope(
                    node: _menuFocus,
                    child: Material(
                      color: theme.colors.popupSurface,
                      surfaceTintColor: Colors.transparent,
                      elevation:
                          theme.elevation.overlayPanelShadows.first.offset.dy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(theme.radius.large),
                        side: BorderSide(
                          color: theme.colors.border,
                          width: theme.layout.borderWidth,
                        ),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: math.max(0, showAbove ? above : below),
                        ),
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(gap),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            spacing: gap,
                            children: [
                              if (mobileGutter != null) ...[
                                Padding(
                                  padding: EdgeInsets.all(inset),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: gap,
                                    children: [
                                      Text(
                                        widget.name,
                                        style: theme.typography.labelSmall,
                                      ),
                                      if (widget.subtitle case final email?
                                          when email != widget.name)
                                        Text(
                                          email,
                                          style: theme.typography.captionRegular
                                              .copyWith(
                                                color:
                                                    theme.colors.textSecondary,
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                                Divider(height: theme.layout.borderWidth),
                              ],
                              LedgerMenuItem(
                                label: context.l10n.settings,
                                icon: LedgerIcons.settings,
                                compact: true,
                                closeOnActivate: false,
                                onPressed: () => _select(widget.onSettings),
                              ),
                              Divider(height: theme.layout.borderWidth),
                              LedgerMenuItem(
                                label: context.l10n.signOut,
                                icon: LedgerIcons.back,
                                compact: true,
                                destructive: true,
                                closeOnActivate: false,
                                onPressed: widget.onSignOut == null
                                    ? null
                                    : () => _select(widget.onSignOut!),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.selected,
    required this.onPressed,
    required this.borderRadius,
    required this.builder,
    this.tab = false,
    this.paintSelection = true,
    this.semanticLabel,
  });

  final bool selected;
  final VoidCallback? onPressed;
  final BorderRadius borderRadius;
  final Widget Function(BuildContext, Color) builder;
  final bool tab;
  final bool paintSelection;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    return Semantics(
      label: semanticLabel,
      button: true,
      selected: selected,
      enabled: onPressed != null,
      child: LedgerInteractive(
        onPressed: onPressed,
        borderRadius: borderRadius,
        builder: (context, states) {
          final disabled = states.contains(WidgetState.disabled);
          final focused = states.contains(WidgetState.focused);
          final foreground = disabled
              ? colors.textDisabled
              : selected
              ? tab
                    ? colors.primary
                    : colors.navigationItemActive
              : tab
              ? colors.textSecondary
              : colors.navigationItem;
          final background = selected && !tab && paintSelection
              ? colors.navigationItemActiveBackground
              : Colors.transparent;
          final fill = disabled
              ? Colors.transparent
              : states.contains(WidgetState.pressed)
              ? Color.alphaBlend(colors.interactionPressed, background)
              : states.contains(WidgetState.hovered)
              ? Color.alphaBlend(colors.navigationItemHover, background)
              : background;
          return AnimatedContainer(
            duration: ledgerAnimationDuration(context),
            curve: theme.motion.themeCurve,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color: fill,
            ),
            foregroundDecoration: focused
                ? BoxDecoration(
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: colors.focusRing,
                      width: theme.layout.selectedBorderWidth,
                    ),
                  )
                : null,
            child: builder(context, foreground),
          );
        },
      ),
    );
  }
}

class LedgerNavigationGlass extends StatelessWidget {
  const LedgerNavigationGlass({
    required this.radius,
    required this.child,
    super.key,
  });

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final borderRadius = BorderRadius.circular(radius);
    // Figma's blur radius is rendered as half that value in the filter.
    final sigma = theme.elevation.navigationGlassBlur / 2;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: theme.elevation.navigationGlassShadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.navigationGlassSurface,
              borderRadius: borderRadius,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(
                  color: theme.colors.navigationGlassBorder,
                  width: theme.layout.borderWidth,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
