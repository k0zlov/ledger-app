import 'package:ledger/core/theme/ledger_color_scheme.dart';
import 'package:ledger/core/theme/ledger_elevation.dart';
import 'package:ledger/core/theme/ledger_layout.dart';
import 'package:ledger/core/theme/ledger_motion.dart';
import 'package:ledger/core/theme/ledger_radius.dart';
import 'package:ledger/core/theme/ledger_spacing.dart';
import 'package:ledger/core/theme/ledger_typography.dart';
import 'package:material_ui/material_ui.dart';

@immutable
final class LedgerTheme extends ThemeExtension<LedgerTheme> {
  const LedgerTheme({
    required this.colors,
    this.typography = LedgerTypography.inter,
    this.spacing = const LedgerSpacing(),
    this.layout = const LedgerLayout(),
    this.radius = const LedgerRadius(),
    this.elevation = LedgerElevation.figma,
    this.motion = const LedgerMotion(),
  });

  final LedgerColorScheme colors;
  final LedgerTypography typography;
  final LedgerSpacing spacing;
  final LedgerLayout layout;
  final LedgerRadius radius;
  final LedgerElevation elevation;
  final LedgerMotion motion;

  static final light = LedgerTheme(colors: LedgerColorScheme.light);
  static final dark = LedgerTheme(colors: LedgerColorScheme.dark);

  @override
  LedgerTheme copyWith({
    LedgerColorScheme? colors,
    LedgerTypography? typography,
    LedgerSpacing? spacing,
    LedgerLayout? layout,
    LedgerRadius? radius,
    LedgerElevation? elevation,
    LedgerMotion? motion,
  }) => LedgerTheme(
    colors: colors ?? this.colors,
    typography: typography ?? this.typography,
    spacing: spacing ?? this.spacing,
    layout: layout ?? this.layout,
    radius: radius ?? this.radius,
    elevation: elevation ?? this.elevation,
    motion: motion ?? this.motion,
  );

  @override
  LedgerTheme lerp(covariant LedgerTheme? other, double t) {
    if (other == null) return this;
    return LedgerTheme(
      colors: colors.lerp(other.colors, t),
      typography: typography.lerp(other.typography, t),
      spacing: spacing.lerp(other.spacing, t),
      layout: layout.lerp(other.layout, t),
      radius: radius.lerp(other.radius, t),
      elevation: elevation.lerp(other.elevation, t),
      motion: motion.lerp(other.motion, t),
    );
  }
}

extension LedgerThemeContext on BuildContext {
  LedgerTheme get ledgerTheme => Theme.of(this).extension<LedgerTheme>()!;
}
