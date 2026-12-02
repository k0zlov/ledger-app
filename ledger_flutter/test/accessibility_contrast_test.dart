import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/core/theme/ledger_color_scheme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, theme) in [
    ('light', LedgerTheme.light),
    ('dark', LedgerTheme.dark),
  ]) {
    test('$name theme meets contrast targets for enabled content', () {
      final colors = theme.colors;
      final pairs = _pairs(colors);
      final failures = <String>[];
      final readings = <String>[];
      for (final entry in pairs.entries) {
        final (foreground, background, minimum) = entry.value;
        final contrast = _contrast(foreground, background);
        final reading = '${entry.key} ${contrast.toStringAsFixed(2)}:1';
        readings.add(reading);
        if (contrast < minimum) failures.add(reading);
      }
      final report = '$name\n${readings.join('\n')}';
      if (const bool.fromEnvironment('LEDGER_CONTRAST_REPORT')) {
        debugPrint(report);
      }
      expect(failures, isEmpty, reason: report);
    });
  }
}

Map<String, (Color, Color, double)> _pairs(LedgerColorScheme c) {
  final glass = Color.alphaBlend(c.navigationGlassSurface, c.background);
  return {
    'Primary text on page': (c.textPrimary, c.background, 4.5),
    'Secondary text on card': (c.textSecondary, c.cardBackground, 4.5),
    'Muted text on card': (c.textMuted, c.cardBackground, 4.5),
    'Muted helper text on popup': (c.textMuted, c.popupSurface, 4.5),
    'Large balance on card': (c.textPrimary, c.cardBackground, 3),
    'Primary button': (c.primaryOn, c.primary, 4.5),
    'Primary button hovered': (c.primaryOn, c.primaryHover, 4.5),
    'Primary button pressed': (c.primaryOn, c.primaryPressed, 4.5),
    'Secondary button': (c.textPrimary, c.surface, 4.5),
    'Secondary button pressed': (
      c.textPrimary,
      Color.alphaBlend(c.interactionPressed, c.surface),
      4.5,
    ),
    'Tertiary button pressed on page': (
      c.primaryPressed,
      Color.alphaBlend(c.interactionPressed, c.background),
      4.5,
    ),
    'Destructive button': (c.primaryOn, c.error, 4.5),
    'Destructive button pressed': (c.primaryOn, c.errorPressed, 4.5),
    'Validation text on card': (c.error, c.cardBackground, 4.5),
    'Destructive menu label on popup': (c.error, c.popupSurface, 4.5),
    'Input text': (c.inputText, c.inputBackground, 4.5),
    'Input placeholder on hover': (
      c.inputPlaceholder,
      c.inputBackgroundHover,
      4.5,
    ),
    'Input outline against field': (c.inputBorder, c.inputBackground, 3),
    'Input outline against page': (c.inputBorder, c.background, 3),
    'Input hover outline': (c.inputBorderHover, c.inputBackgroundHover, 3),
    'Focus ring against surface': (c.focusRing, c.surface, 3),
    'Inactive navigation label': (c.navigationItem, glass, 4.5),
    'Hovered navigation label': (
      c.navigationItem,
      Color.alphaBlend(c.navigationItemHover, glass),
      4.5,
    ),
    'Active navigation label': (
      c.navigationItemActive,
      c.navigationItemActiveBackground,
      4.5,
    ),
    'Income amount on hovered card': (c.income, c.cardBackgroundHover, 4.5),
    'Expense amount on hovered card': (c.expense, c.cardBackgroundHover, 4.5),
    'Transfer amount on hovered card': (c.transfer, c.cardBackgroundHover, 4.5),
  };
}

double _contrast(Color foreground, Color background) {
  final a = Color.alphaBlend(foreground, background).computeLuminance();
  final b = background.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}
