import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/theme/ledger_typography.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(LedgerTheme.light, Brightness.light);
  static final ThemeData dark = _build(LedgerTheme.dark, Brightness.dark);

  static ThemeData _build(LedgerTheme tokens, Brightness brightness) {
    final colors = tokens.colors;
    final text = tokens.typography;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.primaryOn,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.primaryOnContainer,
      secondary: colors.secondary,
      onSecondary: colors.secondaryOn,
      secondaryContainer: colors.secondaryContainer,
      onSecondaryContainer: colors.secondaryOnContainer,
      tertiary: colors.info,
      onTertiary: colors.textInverse,
      tertiaryContainer: colors.infoContainer,
      onTertiaryContainer: colors.infoOnContainer,
      error: colors.error,
      onError: colors.textInverse,
      errorContainer: colors.errorContainer,
      onErrorContainer: colors.errorOnContainer,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceDim: colors.surfaceSunken,
      surfaceBright: colors.surfaceElevated,
      surfaceContainerLowest: colors.surfaceSunken,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surfaceSecondary,
      surfaceContainerHigh: colors.surfaceElevated,
      surfaceContainerHighest: colors.surfaceTertiary,
      outline: colors.border,
      outlineVariant: colors.borderSubtle,
      shadow: tokens.elevation.overlayPanelShadows.first.color,
      scrim: colors.scrim,
      inverseSurface: colors.textPrimary,
      onInverseSurface: colors.textInverse,
      inversePrimary: colors.primaryOnContainer,
    );
    final textTheme = TextTheme(
      displayLarge: text.displayLarge,
      displayMedium: text.displaySmall,
      displaySmall: text.headingH1,
      headlineLarge: text.headingH2,
      headlineMedium: text.headingH3,
      headlineSmall: text.headingH4,
      titleLarge: text.headingH5,
      titleMedium: text.headingH6,
      titleSmall: text.bodySmallMedium,
      bodyLarge: text.bodyLarge,
      bodyMedium: text.bodyRegular,
      bodySmall: text.bodySmall,
      labelLarge: text.labelLarge,
      labelMedium: text.labelMedium,
      labelSmall: text.labelSmall,
    ).apply(bodyColor: colors.textPrimary, displayColor: colors.textPrimary);

    OutlineInputBorder inputBorder(Color color, double width) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radius.large),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      fontFamily: LedgerTypography.fontFamily,
      textTheme: textTheme,
      iconTheme: IconThemeData(
        color: colors.iconPrimary,
        size: tokens.layout.iconMedium,
      ),
      disabledColor: colors.textDisabled,
      focusColor: colors.focusRing,
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: tokens.layout.borderWidth,
      ),
      cardTheme: CardThemeData(
        color: colors.cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius.card),
          side: BorderSide(
            color: colors.cardBorder,
            width: tokens.layout.borderWidth,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.inputBackground,
        hoverColor: colors.inputBackgroundHover,
        hintStyle: text.bodySmall.copyWith(color: colors.inputPlaceholder),
        enabledBorder: inputBorder(
          colors.inputBorder,
          tokens.layout.borderWidth,
        ),
        focusedBorder: inputBorder(
          colors.inputBorderFocus,
          tokens.layout.selectedBorderWidth,
        ),
        errorBorder: inputBorder(
          colors.inputErrorBorder,
          tokens.layout.borderWidth,
        ),
        focusedErrorBorder: inputBorder(
          colors.inputErrorBorder,
          tokens.layout.borderWidth,
        ),
        disabledBorder: inputBorder(
          colors.borderSubtle,
          tokens.layout.borderWidth,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.primaryDisabled;
            }
            if (states.contains(WidgetState.pressed)) {
              return colors.primaryPressed;
            }
            if (states.contains(WidgetState.hovered)) {
              return colors.primaryHover;
            }
            return colors.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.textDisabled
                : colors.primaryOn,
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? BorderSide(
                    color: colors.focusRing,
                    width: tokens.layout.selectedBorderWidth,
                  )
                : BorderSide.none,
          ),
          minimumSize: WidgetStatePropertyAll(
            Size(0, tokens.layout.buttonMediumHeight),
          ),
          textStyle: WidgetStatePropertyAll(text.labelMedium),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radius.large),
            ),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.navigationBackground,
        height: tokens.layout.bottomBarHeight,
        indicatorColor: colors.navigationItemActiveBackground,
      ),
      extensions: [tokens],
    );
  }
}
