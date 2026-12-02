import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger/core/navigation/desktop_scroll_behavior.dart';
import 'package:ledger/core/navigation/routes.dart';
import 'package:ledger/core/theme/ledger_layout.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LedgerApplicationShell extends StatefulWidget {
  const LedgerApplicationShell({
    required this.uri,
    required this.navigator,
    required this.onSettings,
    this.profileName,
    this.profileEmail,
    this.profileInitials,
    this.onSignOut,
    super.key,
  });

  final Uri uri;
  final Widget navigator;
  final VoidCallback onSettings;
  final String? profileName;
  final String? profileEmail;
  final String? profileInitials;
  final VoidCallback? onSignOut;

  @override
  State<LedgerApplicationShell> createState() => _LedgerApplicationShellState();
}

class _LedgerApplicationShellState extends State<LedgerApplicationShell> {
  final GlobalKey _primaryBranches = GlobalKey();
  final _navigationFocus = FocusScopeNode(
    traversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
  );

  @override
  void dispose() {
    _navigationFocus.dispose();
    super.dispose();
  }

  KeyEventResult _escapeEmptyPageScope(FocusNode _, KeyEvent event) {
    final focused = FocusManager.instance.primaryFocus;
    // Flutter keeps focus on an empty route scope when Tab has no first target.
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.tab ||
        focused is! FocusScopeNode ||
        focused.traversalDescendants.isNotEmpty) {
      return KeyEventResult.ignored;
    }
    final controls = _navigationFocus.traversalDescendants;
    final target = HardwareKeyboard.instance.isShiftPressed
        ? controls.lastOrNull
        : controls.firstOrNull;
    if (target == null) return KeyEventResult.ignored;
    target.requestFocus();
    return KeyEventResult.handled;
  }

  StatefulNavigationShell? get _primaryShell =>
      (_primaryBranches.currentWidget as KeyedSubtree?)?.child
          as StatefulNavigationShell?;

  bool get _settingsOpen => widget.uri.path == const SettingsRoute().location;

  void _selectBranch(int index) {
    final shell = _primaryShell;
    if (shell == null) {
      context.go(_Destination.values[index].location);
    } else {
      shell.goBranch(
        index,
        initialLocation: !_settingsOpen && index == shell.currentIndex,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _Destination.values.indexWhere(
      (item) => item.location == widget.uri.path,
    );
    final visualSelection = selectedIndex >= 0 ? selectedIndex : null;
    final theme = context.ledgerTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth =
            constraints.maxWidth - MediaQuery.paddingOf(context).horizontal;
        final wide = availableWidth >= LedgerLayout.desktopSidebarBreakpoint;
        final desktopInset = theme.spacing.xLarge;
        final compact = availableWidth < LedgerLayout.compactNavigationWidth;
        final mobileGutter = compact
            ? theme.spacing.xSmall
            : theme.layout.mobilePagePadding;
        final navigationHeight = compact
            ? theme.layout.buttonLargeHeight
            : theme.layout.bottomBarHeight;
        return LedgerShellLayout(
          wide: wide,
          primaryBranchesKey: _primaryBranches,
          mobileNavigationHeight: wide ? null : navigationHeight,
          child: Scaffold(
            backgroundColor: theme.colors.background,
            body: Stack(
              fit: StackFit.expand,
              children: [
                SafeArea(
                  bottom: wide,
                  child: Padding(
                    padding: wide
                        ? EdgeInsetsDirectional.fromSTEB(
                            desktopInset,
                            desktopInset,
                            theme.layout.desktopPagePadding -
                                theme.layout.desktopScrollbarGutter,
                            desktopInset,
                          )
                        : EdgeInsets.only(top: theme.spacing.small),
                    child: Row(
                      spacing: wide ? theme.layout.desktopPagePadding : 0,
                      children: [
                        SizedBox(
                          width: wide ? theme.layout.sidebarWidth : 0,
                          child: wide
                              ? FocusScope.withExternalFocusNode(
                                  focusScopeNode: _navigationFocus,
                                  child: _DesktopSidebar(
                                    selectedIndex: visualSelection,
                                    onSelected: _selectBranch,
                                    profileName: widget.profileName,
                                    profileEmail: widget.profileEmail,
                                    profileInitials: widget.profileInitials,
                                    onSettings: widget.onSettings,
                                    onSignOut: widget.onSignOut,
                                  ),
                                )
                              : null,
                        ),
                        // This slot stays mounted when the navigation presentation
                        // changes. GoRouter owns the branch Navigators in this slot.
                        Expanded(
                          child: ScrollConfiguration(
                            behavior: wide
                                ? const LedgerDesktopScrollBehavior()
                                : ScrollConfiguration.of(context),
                            child: Focus(
                              canRequestFocus: false,
                              onKeyEvent: _escapeEmptyPageScope,
                              child: Semantics(
                                role: SemanticsRole.main,
                                container: true,
                                explicitChildNodes: true,
                                child: widget.navigator,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!wide)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: FocusScope.withExternalFocusNode(
                      focusScopeNode: _navigationFocus,
                      child: _MobileNavigation(
                        selectedIndex: visualSelection,
                        onSelected: _selectBranch,
                        compact: compact,
                        height: navigationHeight,
                        gutter: mobileGutter,
                        profile: LedgerProfileMenu(
                          name: widget.profileName ?? context.l10n.profile,
                          subtitle: widget.profileEmail,
                          initials: widget.profileInitials,
                          mobileGutter: mobileGutter,
                          onSettings: widget.onSettings,
                          onSignOut: widget.onSignOut,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class LedgerShellLayout extends InheritedWidget {
  const LedgerShellLayout({
    required this.wide,
    required super.child,
    this.mobileNavigationHeight,
    this.primaryBranchesKey,
    super.key,
  });

  final bool wide;
  final double? mobileNavigationHeight;
  final GlobalKey? primaryBranchesKey;

  static GlobalKey? primaryBranchesKeyOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LedgerShellLayout>()
      ?.primaryBranchesKey;

  static bool isWide(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerShellLayout>()?.wide ??
      false;

  static double bottomContentInset(BuildContext context) {
    final height = context
        .dependOnInheritedWidgetOfExactType<LedgerShellLayout>()
        ?.mobileNavigationHeight;
    if (height == null) return 0;
    return height +
        context.ledgerTheme.layout.mobilePagePadding +
        MediaQuery.paddingOf(context).bottom;
  }

  @override
  bool updateShouldNotify(LedgerShellLayout oldWidget) =>
      oldWidget.wide != wide ||
      oldWidget.mobileNavigationHeight != mobileNavigationHeight ||
      oldWidget.primaryBranchesKey != primaryBranchesKey;
}

// Keep the order aligned with the typed branches in routes.dart.
enum _Destination {
  dashboard(LedgerIcons.home),
  transactions(LedgerIcons.transactions),
  analytics(LedgerIcons.analytics),
  budgets(LedgerIcons.budgets),
  accounts(LedgerIcons.account);

  const _Destination(this.icon);

  final IconData icon;

  String get location => switch (this) {
    dashboard => const DashboardRoute().location,
    transactions => const TransactionsRoute().location,
    analytics => const AnalyticsRoute().location,
    budgets => const BudgetsRoute().location,
    accounts => const AccountsRoute().location,
  };

  String label(BuildContext context, {bool mobile = false}) => switch (this) {
    dashboard => mobile ? context.l10n.home : context.l10n.dashboard,
    transactions => context.l10n.transactions,
    analytics => context.l10n.analytics,
    budgets => context.l10n.budgets,
    accounts => context.l10n.accounts,
  };

  int mobileFlex({required bool compact}) =>
      !compact && this == transactions ? 9 : 8;
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.selectedIndex,
    required this.onSelected,
    required this.profileName,
    required this.profileEmail,
    required this.profileInitials,
    required this.onSettings,
    required this.onSignOut,
  });

  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final String? profileName;
  final String? profileEmail;
  final String? profileInitials;
  final VoidCallback onSettings;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: LedgerNavigationGlass(
        radius: theme.radius.card,
        child: Padding(
          padding: EdgeInsets.all(
            theme.spacing.medium + theme.layout.borderWidth,
          ),
          child: CustomScrollView(
            primary: false,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: theme.spacing.xLarge,
                  children: [
                    Text(
                      'Ledger',
                      style: theme.typography.headingH3.copyWith(
                        color: theme.colors.textPrimary,
                      ),
                    ),
                    Semantics(
                      role: SemanticsRole.navigation,
                      label: context.l10n.primaryNavigation,
                      container: true,
                      explicitChildNodes: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: theme.spacing.xXSmall,
                        children: [
                          for (final destination in _Destination.values)
                            LedgerSidebarItem(
                              label: destination.label(context),
                              icon: destination.icon,
                              selected: selectedIndex == destination.index,
                              iconSize: selectedIndex == destination.index
                                  ? theme.layout.iconLarge
                                  : null,
                              iconColor: selectedIndex == destination.index
                                  ? theme.colors.iconPrimary
                                  : null,
                              onPressed: () => onSelected(destination.index),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Align(
                  alignment: AlignmentDirectional.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(top: theme.spacing.xLarge),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: theme.spacing.medium,
                      children: [
                        Divider(height: theme.layout.borderWidth),
                        LedgerProfileMenu(
                          name: profileName ?? context.l10n.profile,
                          subtitle: profileEmail,
                          initials: profileInitials,
                          avatar: profileInitials == null
                              ? ColoredBox(
                                  color: theme.colors.primaryContainer,
                                  child: Icon(
                                    LedgerIcons.profile,
                                    size: theme.layout.iconMedium,
                                    color: theme.colors.primaryOnContainer,
                                  ),
                                )
                              : null,
                          onSettings: onSettings,
                          onSignOut: onSignOut,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileNavigation extends StatefulWidget {
  const _MobileNavigation({
    required this.selectedIndex,
    required this.onSelected,
    required this.compact,
    required this.height,
    required this.gutter,
    required this.profile,
  });

  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  final bool compact;
  final double height;
  final double gutter;
  final Widget profile;

  @override
  State<_MobileNavigation> createState() => _MobileNavigationState();
}

class _MobileNavigationState extends State<_MobileNavigation> {
  double? _dragFraction;
  static const List<_Destination> _destinations = _Destination.values;
  int _flex(_Destination item) => item.mobileFlex(compact: widget.compact);
  int get _totalFlex => _destinations.fold(0, (sum, item) => sum + _flex(item));

  @override
  void didUpdateWidget(covariant _MobileNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.compact != widget.compact) {
      _dragFraction = null;
    }
  }

  int _indexAt(double fraction) {
    var end = 0;
    for (final destination in _destinations) {
      end += _flex(destination);
      if (fraction < end / _totalFlex) return destination.index;
    }
    return _destinations.last.index;
  }

  double _fraction(BuildContext context, Offset position, double width) {
    final x = position.dx / width;
    return (Directionality.of(context) == TextDirection.ltr ? x : 1 - x).clamp(
      0,
      1,
    );
  }

  void _finishDrag({required bool select}) {
    final fraction = _dragFraction;
    if (fraction == null) return;
    setState(() => _dragFraction = null);
    final next = _indexAt(fraction);
    if (select && next != widget.selectedIndex) widget.onSelected(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final profileDiameter = math.max(
      theme.layout.buttonMediumHeight,
      widget.height - theme.spacing.xSmall,
    );
    final inset = widget.compact
        ? theme.spacing.xXSmall
        : theme.spacing.xSmall + theme.layout.borderWidth;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          widget.gutter,
          0,
          widget.gutter,
          theme.layout.mobilePagePadding,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth:
                theme.layout.bottomBarMaxWidth +
                theme.spacing.xSmall +
                profileDiameter,
          ),
          child: SizedBox(
            height: widget.height,
            child: Row(
              spacing: theme.spacing.xSmall,
              children: [
                Expanded(
                  child: LedgerNavigationGlass(
                    radius: theme.radius.pill,
                    child: Padding(
                      padding: EdgeInsets.all(inset),
                      child: Semantics(
                        role: SemanticsRole.navigation,
                        label: context.l10n.primaryNavigation,
                        container: true,
                        explicitChildNodes: true,
                        child: LayoutBuilder(builder: _buildTrack),
                      ),
                    ),
                  ),
                ),
                SizedBox.square(
                  dimension: profileDiameter,
                  child: widget.profile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrack(BuildContext context, BoxConstraints constraints) {
    final theme = context.ledgerTheme;
    final track = constraints.maxWidth;
    final drag = _dragFraction;
    final selected = widget.selectedIndex;
    final index = selected == null || drag == null ? selected : _indexAt(drag);
    final extent = index == null
        ? 0.0
        : track * _flex(_destinations[index]) / _totalFlex;
    final leading = index == null
        ? 0.0
        : drag == null
        ? track *
              _destinations
                  .take(index)
                  .fold(0, (sum, item) => sum + _flex(item)) /
              _totalFlex
        : (track * drag - extent / 2).clamp(0.0, track - extent);
    return Listener(
      // An accepted horizontal drag may report a pointer cancellation as an end.
      onPointerCancel: (_) => _finishDrag(select: false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onHorizontalDragStart: (details) => setState(
          () =>
              _dragFraction = _fraction(context, details.localPosition, track),
        ),
        onHorizontalDragUpdate: (details) {
          if (_dragFraction != null) {
            setState(
              () => _dragFraction = _fraction(
                context,
                details.localPosition,
                track,
              ),
            );
          }
        },
        onHorizontalDragEnd: (_) => _finishDrag(select: true),
        onHorizontalDragCancel: () => _finishDrag(select: false),
        child: Stack(
          children: [
            if (index != null)
              AnimatedPositionedDirectional(
                key: const ValueKey('bottom-navigation-indicator'),
                duration:
                    drag != null || MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : theme.motion.branchDuration,
                curve: theme.motion.branchCurve,
                start: leading,
                width: extent,
                top: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colors.navigationItemActiveBackground,
                      borderRadius: BorderRadius.circular(theme.radius.pill),
                    ),
                  ),
                ),
              ),
            Row(
              children: [
                for (final destination in _destinations)
                  Expanded(
                    flex: _flex(destination),
                    child: LedgerBottomItem(
                      label: destination.label(context, mobile: true),
                      icon: destination.icon,
                      selected: widget.selectedIndex == destination.index,
                      iconSize: widget.selectedIndex == destination.index
                          ? theme.layout.iconLarge
                          : null,
                      iconColor: widget.selectedIndex == destination.index
                          ? theme.colors.iconPrimary
                          : null,
                      sharedIndicator: true,
                      iconOnly: widget.compact,
                      onPressed: () => widget.onSelected(destination.index),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
