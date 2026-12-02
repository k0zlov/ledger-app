import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_focus_visibility.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:material_ui/material_ui.dart';

void _noop() {}

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'shared hover is subtle and focus remains distinct in ${dark ? 'dark' : 'light'} mode',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? AppTheme.dark : AppTheme.light,
            builder: (_, child) => LedgerFocusVisibility(child: child!),
            home: const Scaffold(
              body: Column(
                children: [
                  LedgerButton(label: 'Primary', onPressed: _noop),
                  LedgerButton(
                    label: 'Secondary',
                    variant: LedgerButtonVariant.secondary,
                    onPressed: _noop,
                  ),
                  LedgerButton(
                    label: 'Tertiary',
                    variant: LedgerButtonVariant.tertiary,
                    onPressed: _noop,
                  ),
                  LedgerIconButton(
                    icon: LedgerIcons.add,
                    tooltip: 'Icon',
                    onPressed: _noop,
                  ),
                  LedgerMenuItem(label: 'Menu', onPressed: _noop),
                  LedgerSidebarItem(
                    label: 'Navigation',
                    icon: LedgerIcons.home,
                    selected: false,
                    onPressed: _noop,
                  ),
                ],
              ),
            ),
          ),
        );
        final colors = (dark ? LedgerTheme.dark : LedgerTheme.light).colors;
        final buttons = find.byType(TextButton);
        final primaryBeforeKeyboard =
            tester.widget<TextButton>(buttons.first).style!;
        expect(
          primaryBeforeKeyboard.side!.resolve({WidgetState.focused}),
          BorderSide.none,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        for (var i = 0; i < 5; i++) {
          final style = tester.widget<TextButton>(buttons.at(i)).style!;
          expect(
            style.backgroundColor!.resolve({WidgetState.hovered}),
            isNot(style.backgroundColor!.resolve({})),
          );
          expect(
            style.backgroundColor!.resolve({WidgetState.pressed}),
            isNot(style.backgroundColor!.resolve({WidgetState.hovered})),
          );
          expect(
            style.overlayColor!.resolve({
              WidgetState.hovered,
              WidgetState.pressed,
            }),
            Colors.transparent,
          );
          expect(
            style.side!.resolve({WidgetState.focused})?.color,
            colors.focusRing,
          );
        }

        final primary = tester.widget<TextButton>(buttons.first).style!;
        final base = HSLColor.fromColor(colors.primary);
        final hover = HSLColor.fromColor(
          primary.backgroundColor!.resolve({WidgetState.hovered})!,
        );
        expect((base.hue - hover.hue).abs(), lessThan(12));
        expect((base.lightness - hover.lightness).abs(), lessThan(0.10));
        final contrast = _contrast(hover.toColor(), colors.primaryOn);
        expect(contrast, greaterThanOrEqualTo(4.5));

        final nav = find.byType(LedgerSidebarItem);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(nav));
        await tester.pumpAndSettle();
        final box =
            tester
                    .widget<AnimatedContainer>(
                      find.descendant(
                        of: nav,
                        matching: find.byType(AnimatedContainer),
                      ),
                    )
                    .decoration!
                as BoxDecoration;
        expect(box.color!.toARGB32(), colors.navigationItemHover.toARGB32());
        expect(box.color!.a, lessThan(0.1));
        expect(
          _contrast(
            Color.alphaBlend(box.color!, colors.navigationGlassSurface),
            colors.navigationItem,
          ),
          greaterThanOrEqualTo(4.5),
        );
      },
    );
  }
}

double _contrast(Color a, Color b) {
  final aa = a.computeLuminance();
  final bb = b.computeLuminance();
  return aa > bb ? (aa + 0.05) / (bb + 0.05) : (bb + 0.05) / (aa + 0.05);
}
