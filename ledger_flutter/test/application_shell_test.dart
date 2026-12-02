import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ledger/application.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/desktop_scroll_behavior.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/navigation/router.dart';
import 'package:ledger/core/navigation/routes.dart';
import 'package:ledger/core/navigation/section_page.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/theme/ledger_layout.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/internal/ledger_focus_visibility.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'desktop sidebar renders the five typed destinations and profile',
    (
      tester,
    ) async {
      final router = await _mount(tester, width: 1440);
      expect(router.state.uri.path, const DashboardRoute().location);
      expect(find.byType(LedgerApplicationShell), findsOneWidget);
      expect(find.text('Ledger'), findsOneWidget);
      expect(find.byType(LedgerBottomItem), findsNothing);
      expect(
        tester
            .widgetList<LedgerSidebarItem>(find.byType(LedgerSidebarItem))
            .map((item) => item.label),
        ['Dashboard', 'Transactions', 'Analytics', 'Budgets', 'Accounts'],
      );
      expect(_selection(tester), 'Dashboard');
      final profile = find.byType(LedgerProfileTile);
      expect(tester.widget<LedgerProfileTile>(profile).name, 'Profile');
      expect(tester.getBottomLeft(profile).dy, greaterThan(800));
      expect(tester.getTopLeft(_screen('Dashboard')).dx, 288);
    },
  );

  testWidgets('mobile home uses the Dashboard branch and reserves safe area', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.resetPadding);
    final router = await _mount(tester, width: 390);
    expect(find.byType(LedgerSidebarItem), findsNothing);
    expect(find.byType(LedgerProfileTile), findsNothing);
    expect(
      tester
          .widgetList<LedgerBottomItem>(find.byType(LedgerBottomItem))
          .map((item) => item.label),
      ['Home', 'Transactions', 'Analytics', 'Budgets', 'Accounts'],
    );
    expect(_selection(tester), 'Home');
    expect(router.state.uri.path, const DashboardRoute().location);
    expect(find.text('Dashboard'), findsOneWidget);
    final barItem = find.byType(LedgerBottomItem).first;
    expect(
      tester.getBottomLeft(_screen('Dashboard')).dy,
      greaterThan(tester.getBottomLeft(barItem).dy),
    );
    expect(tester.getBottomLeft(barItem).dy, lessThan(900 - 34));
    expect(tester.getTopLeft(barItem).dy, greaterThan(750));
  });

  testWidgets('each destination updates the actual location and active item', (
    tester,
  ) async {
    final router = await _mount(tester, width: 390);
    for (final (label, title, location) in [
      ('Transactions', 'Transactions', const TransactionsRoute().location),
      ('Analytics', 'Analytics', const AnalyticsRoute().location),
      ('Budgets', 'Budgets', const BudgetsRoute().location),
      ('Accounts', 'Accounts', const AccountsRoute().location),
      ('Home', 'Dashboard', const DashboardRoute().location),
    ]) {
      await _select(tester, label);

      expect(router.state.uri.path, location);
      expect(_selection(tester), label);
      expect(_screen(title), findsOneWidget);
    }

    await _select(tester, 'Home');
    await _select(tester, 'Home');
    expect(router.state.uri.path, const DashboardRoute().location);
    expect(router.canPop(), isFalse);
  });

  testWidgets('compact profile opens above five accessible destinations', (
    tester,
  ) async {
    final router = await _mount(tester, width: 320);
    final profile = find.byType(LedgerProfileMenu);
    final last = _bottom('Accounts');
    final target = LedgerTheme.light.layout.buttonMediumHeight;
    expect(tester.getSize(last).width, greaterThanOrEqualTo(target));
    expect(tester.getSize(last).height, greaterThanOrEqualTo(target));
    expect(
      tester.getTopLeft(profile).dx,
      greaterThan(tester.getTopRight(last).dx),
    );
    final semantics = tester.ensureSemantics();
    try {
      await tester.pump();
      expect(find.bySemanticsLabel('Accounts'), findsOneWidget);
    } finally {
      semantics.dispose();
    }

    final avatar = find.byKey(const ValueKey('profile-button-avatar'));
    expect(tester.getSize(profile), Size.square(target));
    expect(tester.getCenter(avatar), tester.getCenter(profile));
    expect(tester.getCenter(profile).dy, tester.getCenter(last).dy);
    expect(
      (tester.getSize(profile).width - tester.getSize(avatar).width) / 2,
      LedgerTheme.light.spacing.xSmall,
    );
    await tester.tap(profile);
    await tester.pumpAndSettle();
    final menu = find.byKey(const ValueKey('profile-menu-transition'));
    expect(
      tester.getBottomRight(menu).dy,
      lessThan(tester.getTopRight(profile).dy),
    );
    expect(tester.getSize(menu).width, 220);
    expect(tester.getTopRight(menu).dx, tester.getTopRight(profile).dx);
    expect(router.state.uri.path, const DashboardRoute().location);
    await tester.tap(find.widgetWithText(LedgerMenuItem, 'Settings'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, const SettingsRoute().location);
    expect(menu, findsNothing);
  });

  testWidgets(
    'scroll content passes under the header and clears the floating bar',
    (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final refreshing = ValueNotifier(false);
      addTearDown(refreshing.dispose);
      const first = ValueKey('first-row');
      const last = ValueKey('last-row');
      const navigationHeight = 52.0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: LedgerShellLayout(
              wide: false,
              mobileNavigationHeight: navigationHeight,
              child: ValueListenableBuilder(
                valueListenable: refreshing,
                builder: (_, busy, _) => LedgerScrollPage(
                  controller: controller,
                  padding: EdgeInsets.zero,
                  mobileHeader: const LedgerPageHeader(title: 'Test Ledger'),
                  refreshLabel: busy ? 'Refreshing' : null,
                  slivers: const [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          SizedBox(key: first, height: 80),
                          SizedBox(height: 1000),
                          SizedBox(key: last, height: 45),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final header = find.byType(LedgerPageHeader);
      final firstRow = find.byKey(first);
      expect(tester.getTopLeft(firstRow).dy, tester.getBottomLeft(header).dy);
      controller.jumpTo(40);
      await tester.pump();
      final rowPosition = tester.getTopLeft(firstRow);
      expect(rowPosition.dy, lessThan(tester.getBottomLeft(header).dy));
      refreshing.value = true;
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(tester.getTopLeft(firstRow), rowPosition);
      expect(controller.offset, 40);
      refreshing.value = false;
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(
        tester.getBottomLeft(find.byKey(last)).dy,
        600 - navigationHeight - LedgerTheme.light.layout.mobilePagePadding,
      );
    },
  );

  testWidgets(
    'keyboard traversal shows focus and pointer activation hides it',
    (
      tester,
    ) async {
      final router = await _mount(tester, width: 1024);
      final sidebar = find.byType(LedgerSidebarItem);
      bool showsFocus() =>
          LedgerFocusVisibility.of(tester.element(sidebar.first));
      expect(showsFocus(), isFalse);
      String? sidebarFocus() => FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<LedgerSidebarItem>()
          ?.label;
      for (var step = 0; step < 8 && sidebarFocus() != 'Transactions'; step++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(showsFocus(), isTrue);
      expect(sidebarFocus(), 'Transactions');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const TransactionsRoute().location);

      final mouse = await tester.startGesture(
        tester.getCenter(find.widgetWithText(LedgerSidebarItem, 'Accounts')),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_selection(tester), 'Accounts');
      expect(showsFocus(), isFalse);
      await tester.sendKeyDownEvent(
        LogicalKeyboardKey.shiftLeft,
        physicalKey: PhysicalKeyboardKey.shiftLeft,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(showsFocus(), isTrue);
    },
  );

  testWidgets(
    'desktop profile opens typed Settings and preserves the prior page',
    (
      tester,
    ) async {
      final router = await _mount(tester, width: 1024);
      final dashboard = tester.element(_screen('Dashboard'));
      await tester.tap(find.byType(LedgerProfileTile));
      await tester.pumpAndSettle();
      final signOutItem = find.widgetWithText(LedgerMenuItem, 'Sign Out');
      final signOut = tester.widget<LedgerMenuItem>(signOutItem);
      expect(signOut.onPressed, isNull);
      final panel = find.ancestor(
        of: signOutItem,
        matching: find.byType(Material),
      );
      expect(
        tester.getSize(panel.first).width,
        LedgerTheme.light.layout.sidebarWidth,
      );
      final sidebar = find.ancestor(
        of: find.byType(LedgerProfileTile),
        matching: find.byType(LedgerNavigationGlass),
      );
      expect(tester.getTopLeft(panel.first).dx, tester.getTopLeft(sidebar).dx);

      await tester.tap(find.widgetWithText(LedgerMenuItem, 'Settings'));
      await tester.pumpAndSettle();
      expect(_screen('Settings'), findsOneWidget);
      expect(router.state.uri.path, const SettingsRoute().location);
      expect(find.byType(LedgerSidebarItem), findsNWidgets(5));
      expect(router.canPop(), isTrue);

      expect(find.byType(LedgerMenuItem), findsNothing);

      await tester.tap(_tooltip('Back'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const DashboardRoute().location);
      expect(tester.element(_screen('Dashboard')), same(dashboard));

      await tester.tap(find.byType(LedgerProfileTile));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(LedgerMenuItem, 'Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(LedgerSidebarItem, 'Transactions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(_screen('Settings'), findsNothing);
      expect(_screen('Transactions'), findsOneWidget);
    },
  );

  testWidgets('Settings stays outside the retained primary branches', (
    tester,
  ) async {
    final router = await _mount(tester, width: 390);
    await _select(tester, 'Transactions');
    router.go(const TransactionsRoute(accountId: 7).location);
    await tester.pumpAndSettle();
    final transactions = tester.element(_screen('Transactions'));
    await _select(tester, 'Accounts');
    final accounts = tester.element(_screen('Accounts'));
    expect(_tooltip('Settings'), findsNothing);

    Future<void> openSettings() async {
      await tester.tap(find.byType(LedgerProfileMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(LedgerMenuItem, 'Settings'));
      await tester.pumpAndSettle();
      expect(_screen('Settings'), findsOneWidget);
      final items = tester.widgetList<LedgerBottomItem>(
        find.byType(LedgerBottomItem),
      );
      expect(items, hasLength(5));
      expect(items.where((item) => item.selected), isEmpty);
      expect(
        find.byKey(const ValueKey('bottom-navigation-indicator')),
        findsNothing,
      );
    }

    await openSettings();
    await tester.tap(_bottom('Transactions'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(_screen('Settings'), findsNothing);
    await tester.pumpAndSettle();
    expect(
      router.state.uri.toString(),
      const TransactionsRoute(accountId: 7).location,
    );
    expect(tester.element(_screen('Transactions')), same(transactions));
    await _select(tester, 'Accounts');
    expect(router.state.uri.path, const AccountsRoute().location);
    expect(tester.element(_screen('Accounts')), same(accounts));
    expect(_screen('Settings'), findsNothing);

    for (final (label, title, location) in [
      ('Accounts', 'Accounts', const AccountsRoute().location),
      ('Home', 'Dashboard', const DashboardRoute().location),
      ('Analytics', 'Analytics', const AnalyticsRoute().location),
      ('Budgets', 'Budgets', const BudgetsRoute().location),
    ]) {
      await openSettings();
      await _select(tester, label);
      expect(router.state.uri.path, location);
      expect(_screen(title), findsOneWidget);
      expect(_selection(tester), label);
      expect(
        find.byKey(const ValueKey('bottom-navigation-indicator')),
        findsOneWidget,
      );
      expect(_screen('Settings'), findsNothing);
      if (label == 'Accounts') {
        expect(tester.element(_screen('Accounts')), same(accounts));
      }
    }
  });

  testWidgets(
    'profile dismisses on outside taps, trigger taps and route changes',
    (
      tester,
    ) async {
      final router = await _mount(tester, width: 390);
      final trigger = find.byType(LedgerProfileMenu);
      final popup = find.byKey(const ValueKey('profile-menu-transition'));
      Future<void> open() async {
        await tester.tap(trigger);
        await tester.pumpAndSettle();
        expect(popup, findsOneWidget);
      }

      await open();
      expect(tester.getSize(popup).width, closeTo(390 * 0.65, 0.001));
      expect(tester.getTopRight(popup).dx, tester.getTopRight(trigger).dx);
      final theme = LedgerTheme.light;
      expect(
        tester.getSize(trigger),
        Size.square(theme.layout.bottomBarHeight - theme.spacing.xSmall),
      );
      expect(
        tester.getCenter(trigger).dy,
        tester.getCenter(_bottom('Home')).dy,
      );
      expect(
        find.descendant(
          of: popup,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Material && widget.color == theme.colors.popupSurface,
          ),
        ),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(24, 28));
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
      await open();
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
      await open();
      router.go(const BudgetsRoute().location);
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
      expect(_screen('Budgets'), findsOneWidget);
    },
  );

  testWidgets('platform route updates activate the matching generated branch', (
    tester,
  ) async {
    final router = await _mount(
      tester,
      width: 768,
      platformLocation: const ForecastRoute().location,
    );
    expect(
      router.state.uri.toString(),
      const AnalyticsRoute(forecast: true).location,
    );
    expect(_screen('Analytics'), findsOneWidget);
    expect(find.text('Forecasting is unavailable'), findsOneWidget);
    expect(_selection(tester), 'Analytics');

    await router.routeInformationProvider.didPushRouteInformation(
      RouteInformation(uri: Uri.parse(const SettingsRoute().location)),
    );
    await tester.pumpAndSettle();
    expect(_screen('Settings'), findsOneWidget);
    expect(
      tester
          .widgetList<LedgerBottomItem>(find.byType(LedgerBottomItem))
          .where((item) => item.selected),
      isEmpty,
    );
    expect(
      find.byKey(const ValueKey('bottom-navigation-indicator')),
      findsNothing,
    );

    await tester.tap(_tooltip('Back'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, const AccountsRoute().location);
  });

  testWidgets('representative widths and enlarged text fit without overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _mount(tester, width: 320);
    for (final width in [320.0, 390.0, 768.0, 840.0, 1024.0, 1440.0]) {
      await _resize(tester, width);
      if (width < LedgerLayout.desktopSidebarBreakpoint) {
        expect(find.byType(LedgerBottomItem), findsNWidgets(5));
        expect(find.byType(LedgerSidebarItem), findsNothing);
      } else {
        expect(find.byType(LedgerSidebarItem), findsNWidgets(5));
        expect(find.byType(LedgerBottomItem), findsNothing);
      }
      expect(tester.takeException(), isNull, reason: 'Width $width');
    }
  });

  testWidgets(
    'one capsule indicator animates between the first and last destinations',
    (tester) async {
      await _mount(tester, width: 390);
      final indicator = find.byKey(
        const ValueKey('bottom-navigation-indicator'),
      );
      final barClip = find.ancestor(
        of: _bottom('Home'),
        matching: find.byType(ClipRRect),
      );
      final capsule =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: indicator,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(
        capsule.borderRadius,
        tester.widget<ClipRRect>(barClip.first).borderRadius,
      );
      expect(
        capsule.borderRadius,
        BorderRadius.circular(LedgerTheme.light.radius.pill),
      );
      final home = tester.getCenter(_bottom('Home')).dx;
      final accounts = tester.getCenter(_bottom('Accounts')).dx;
      expect(tester.getCenter(indicator).dx, closeTo(home, 1));

      await tester.tap(_bottom('Accounts'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      expect(tester.getCenter(indicator).dx, inExclusiveRange(home, accounts));
      await tester.pumpAndSettle();
      expect(tester.getCenter(indicator).dx, closeTo(accounts, 1));
    },
  );

  testWidgets(
    'horizontal drag previews, commits once, and cancels without routing',
    (tester) async {
      final router = await _mount(tester, width: 390);
      final indicator = find.byKey(
        const ValueKey('bottom-navigation-indicator'),
      );
      final home = tester.getCenter(_bottom('Home'));
      final accounts = tester.getCenter(_bottom('Accounts'));
      final go = await tester.startGesture(home);
      await go.moveTo(home + const Offset(35, 0));
      await go.moveTo(accounts);
      await tester.pump();
      expect(router.state.uri.path, const DashboardRoute().location);
      expect(tester.getCenter(indicator).dx, closeTo(accounts.dx, 1));
      await go.up();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const AccountsRoute().location);

      final cancel = await tester.startGesture(accounts);
      await cancel.moveTo(accounts - const Offset(35, 0));
      await cancel.moveTo(home);
      await tester.pump();
      expect(tester.getCenter(indicator).dx, closeTo(home.dx, 1));
      await cancel.cancel();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const AccountsRoute().location);
      expect(tester.getCenter(indicator).dx, closeTo(accounts.dx, 1));
    },
  );

  testWidgets(
    'forward and reverse slides retain branches across rapid changes',
    (tester) async {
      final router = await _mount(tester, width: 390);
      final dashboard = tester.element(_screen('Dashboard'));
      final profile = find.byType(LedgerProfileMenu);
      final profilePosition = tester.getCenter(profile);
      await tester.tap(_bottom('Transactions'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(_screen('Dashboard')).dx, lessThan(0));
      expect(tester.getTopLeft(_screen('Transactions')).dx, greaterThan(0));
      expect(
        tester.getTopRight(_screen('Dashboard')).dx,
        closeTo(tester.getTopLeft(_screen('Transactions')).dx, 0.001),
      );
      final transactions = tester.element(_screen('Transactions'));

      await tester.tap(_bottom('Accounts'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(_bottom('Home'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(_screen('Dashboard')).dx, lessThan(0));
      expect(tester.getTopLeft(_screen('Accounts')).dx, greaterThan(0));
      expect(
        tester.getTopRight(_screen('Dashboard')).dx,
        closeTo(tester.getTopLeft(_screen('Accounts')).dx, 0.001),
      );
      expect(_screen('Transactions'), findsNothing);
      expect(tester.getCenter(profile), profilePosition);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, const DashboardRoute().location);
      expect(tester.element(_screen('Dashboard')), same(dashboard));
      expect(_screen('Accounts'), findsNothing);
      await _select(tester, 'Transactions');
      expect(tester.element(_screen('Transactions')), same(transactions));
    },
  );

  testWidgets('reduced motion switches branches and indicators immediately', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _mount(tester, width: 390);
    await tester.tap(_bottom('Accounts'));
    await tester.pump();
    expect(_screen('Dashboard'), findsNothing);
    expect(tester.getTopLeft(_screen('Accounts')).dx, 0);
    final indicator = find.byKey(const ValueKey('bottom-navigation-indicator'));
    expect(
      tester.getCenter(indicator).dx,
      closeTo(tester.getCenter(_bottom('Accounts')).dx, 1),
    );
  });

  testWidgets(
    'compact profile menu fades in and out and Escape restores focus',
    (tester) async {
      await _mount(tester, width: 840);
      final tile = find.byType(LedgerProfileTile);
      await tester.tap(tile);
      await tester.pump();
      final item = find.widgetWithText(LedgerMenuItem, 'Settings');
      final fade = find.byKey(const ValueKey('profile-menu-transition'));
      final motion = LedgerTheme.light.motion;
      await tester.pump(const Duration(milliseconds: 75));
      expect(
        tester.widget<FadeTransition>(fade).opacity.value,
        inExclusiveRange(0, 1),
      );
      await tester.pump(
        motion.profileMenuOpen - const Duration(milliseconds: 75),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1);
      expect(
        tester.getSize(item).height,
        LedgerTheme.light.layout.buttonSmallHeight,
      );
      expect(
        tester.getSize(fade).width,
        LedgerTheme.light.layout.sidebarWidth,
      );
      expect(
        tester.getBottomLeft(fade).dy,
        lessThan(tester.getTopLeft(tile).dy),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(
        tester.widget<FadeTransition>(fade).opacity.value,
        inExclusiveRange(0, 1),
      );
      await tester.pump(motion.profileMenuClose);
      expect(item, findsNothing);
      expect(
        tester.widget<LedgerProfileTile>(tile).focusNode?.hasFocus,
        isTrue,
      );
    },
  );

  testWidgets(
    'desktop scrollbar shares the controller and stays outside content',
    (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      const content = ValueKey('scroll-content');
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 410,
                height: 360,
                child: ScrollConfiguration(
                  behavior: const LedgerDesktopScrollBehavior(),
                  child: ListView(
                    controller: controller,
                    children: const [
                      SizedBox(key: content, height: 520),
                      SizedBox(height: 520),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final bar = find.byType(Scrollbar);
      expect(bar, findsOneWidget);
      expect(tester.widget<Scrollbar>(bar).controller, same(controller));
      expect(
        tester.getTopRight(bar).dx - tester.getTopRight(find.byKey(content)).dx,
        LedgerTheme.light.layout.desktopScrollbarGutter,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(bar));
      await tester.dragFrom(tester.getCenter(bar), const Offset(0, -110));
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
    },
  );

  testWidgets('light, dark and system themes style both navigation layouts', (
    tester,
  ) async {
    final router = await _mount(
      tester,
      width: 1440,
      themeMode: ThemeMode.light,
    );
    BuildContext chrome() => tester.element(
      find.byType(LedgerSidebarItem).first,
    );
    expect(
      chrome().ledgerTheme.colors.navigationGlassSurface,
      LedgerTheme.light.colors.navigationGlassSurface,
    );

    await tester.pumpWidget(
      Application(router: router, themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();
    expect(
      chrome().ledgerTheme.colors.navigationGlassSurface,
      LedgerTheme.dark.colors.navigationGlassSurface,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await _resize(tester, 390);
    await tester.pumpWidget(Application(router: router));
    await tester.pumpAndSettle();
    final mobileItem = tester.element(find.byType(LedgerBottomItem).first);
    expect(
      mobileItem.ledgerTheme.colors.navigationGlassSurface,
      LedgerTheme.light.colors.navigationGlassSurface,
    );
    expect(_selection(tester), 'Home');
  });
}

Future<GoRouter> _mount(
  WidgetTester tester, {
  required double width,
  ThemeMode themeMode = ThemeMode.system,
  String? platformLocation,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  if (platformLocation != null) {
    tester.platformDispatcher.defaultRouteNameTestValue = platformLocation;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
  }
  final router = createRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(Application(router: router, themeMode: themeMode));
  await tester.pumpAndSettle();
  return router;
}

Future<void> _resize(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 900);
  await tester.pumpAndSettle();
}

Future<void> _select(WidgetTester tester, String label) async {
  final item = find.byWidgetPredicate(
    (widget) => switch (widget) {
      LedgerSidebarItem() => widget.label == label,
      LedgerBottomItem() => widget.label == label,
      _ => false,
    },
  );
  await tester.tap(item);
  await tester.pumpAndSettle();
}

Finder _bottom(String label) => find.byWidgetPredicate(
  (widget) => widget is LedgerBottomItem && widget.label == label,
);

String _selection(WidgetTester tester) => tester
    .widgetList(
      find.byWidgetPredicate(
        (widget) => switch (widget) {
          LedgerSidebarItem() => widget.selected,
          LedgerBottomItem() => widget.selected,
          _ => false,
        },
      ),
    )
    .map(
      (widget) => switch (widget) {
        LedgerSidebarItem() => widget.label,
        LedgerBottomItem() => widget.label,
        _ => throw StateError('Expected a shell navigation item.'),
      },
    )
    .single;

Finder _screen(String title) => find.byWidgetPredicate(
  (widget) => widget is LedgerSectionPage && widget.title == title,
);

Finder _tooltip(String label) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == label,
);
