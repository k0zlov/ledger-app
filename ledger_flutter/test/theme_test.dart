import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/application.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/router.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/theme/ledger_color_scheme.dart';
import 'package:ledger/core/theme/ledger_palette.dart';
import 'package:ledger/core/theme/ledger_spacing.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/theme/ledger_typography.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'preserves all semantic roles and authored values in both Figma modes',
    () {
      expect(LedgerColorToken.values, hasLength(109));
      for (final token in LedgerColorToken.values) {
        expect(LedgerColorScheme.light[token], isA<Color>());
        expect(LedgerColorScheme.dark[token], isA<Color>());
      }
      expect(LedgerColorScheme.light.background, LedgerPalette.neutral50);
      expect(LedgerColorScheme.dark.background, LedgerPalette.neutral950);
      expect(LedgerColorScheme.dark.chartPrimary, LedgerPalette.chart1);
      expect(
        LedgerColorScheme.light.navigationGlassBorder.a,
        closeTo(0.45, 1e-6),
      );
      expect(
        LedgerColorScheme.dark.navigationGlassSurface.a,
        closeTo(0.84, 1e-6),
      );
      expect(LedgerTextToken.values, hasLength(24));
      expect(LedgerTypography.inter.headingH1.fontFamily, 'Inter');
      expect(LedgerTypography.inter.headingH1.height, 40 / 32);
      expect(LedgerTheme.dark.layout.sidebarWidth, 228);
      expect(LedgerTheme.dark.radius.card, 18);
      expect(LedgerTheme.dark.elevation.navigationGlassBlur, 20);
    },
  );

  test('copyWith and lerp interpolate colors, styles, and numeric tokens', () {
    final start = LedgerTheme.light;
    final target = LedgerTheme.dark.copyWith(
      colors: LedgerTheme.dark.colors.copyWith(
        colors: {LedgerColorToken.primary: LedgerPalette.primary500},
      ),
      typography: LedgerTheme.dark.typography.copyWith(
        styles: {
          LedgerTextToken.headingH1: LedgerTypography.inter.headingH1.copyWith(
            fontSize: 40,
          ),
        },
      ),
      spacing: const LedgerSpacing(medium: 24),
    );
    final half = start.lerp(target, 0.5);

    expect(target.colors.primary, LedgerPalette.primary500);
    expect(start.spacing.medium, 16);
    expect(
      half.colors.background,
      Color.lerp(start.colors.background, target.colors.background, 0.5),
    );
    expect(
      half.colors.background,
      isNot(anyOf(start.colors.background, target.colors.background)),
    );
    expect(half.typography.headingH1.fontSize, 36);
    expect(half.spacing.medium, 20);
  });

  test('Material themes use the Ledger extension, typography, and colors', () {
    for (final (material, ledger) in [
      (AppTheme.light, LedgerTheme.light),
      (AppTheme.dark, LedgerTheme.dark),
    ]) {
      expect(material.extension<LedgerTheme>(), same(ledger));
      expect(material.colorScheme.primary, ledger.colors.primary);
      expect(material.scaffoldBackgroundColor, ledger.colors.background);
      expect(material.textTheme.bodyMedium!.fontFamily, 'Inter');
      expect(
        material.textTheme.bodyMedium!.fontSize,
        ledger.typography.bodyRegular.fontSize,
      );
      expect(material.dividerTheme.thickness, ledger.layout.borderWidth);
    }
  });

  testWidgets('MaterialApp animates intermediate Ledger color values', (
    tester,
  ) async {
    final router = createRouter();
    addTearDown(router.dispose);
    Color background() => tester
        .element(find.byType(LedgerApplicationShell))
        .ledgerTheme
        .colors
        .background;

    await tester.pumpWidget(
      Application(router: router, themeMode: ThemeMode.light),
    );
    await tester.pumpAndSettle();
    expect(background(), LedgerTheme.light.colors.background);

    await tester.pumpWidget(
      Application(router: router, themeMode: ThemeMode.dark),
    );
    await tester.pump(LedgerTheme.light.motion.themeDuration ~/ 2);
    expect(
      background(),
      isNot(
        anyOf(
          LedgerTheme.light.colors.background,
          LedgerTheme.dark.colors.background,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(background(), LedgerTheme.dark.colors.background);
  });
}
