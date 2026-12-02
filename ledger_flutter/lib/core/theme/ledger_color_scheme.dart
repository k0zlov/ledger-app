import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:ledger/core/theme/ledger_palette.dart';

/// Names match the Figma Theme collection.
enum LedgerColorToken {
  background('Background'),
  backgroundSecondary('Background Secondary'),
  backgroundTertiary('Background Tertiary'),
  surface('Surface'),
  surfaceSecondary('Surface Secondary'),
  surfaceTertiary('Surface Tertiary'),
  surfaceElevated('Surface Elevated'),
  popupSurface('Popup Surface'),
  surfaceSunken('Surface Sunken'),
  surfaceSelected('Surface Selected'),
  textPrimary('Text Primary'),
  textSecondary('Text Secondary'),
  textMuted('Text Muted'),
  textDisabled('Text Disabled'),
  textInverse('Text Inverse'),
  textLink('Text Link'),
  textLinkHover('Text Link Hover'),
  iconPrimary('Icon Primary'),
  iconSecondary('Icon Secondary'),
  iconMuted('Icon Muted'),
  iconDisabled('Icon Disabled'),
  iconInverse('Icon Inverse'),
  border('Border'),
  borderStrong('Border Strong'),
  borderSubtle('Border Subtle'),
  borderFocus('Border Focus'),
  divider('Divider'),
  primary('Primary'),
  primaryHover('Primary Hover'),
  primaryPressed('Primary Pressed'),
  primaryDisabled('Primary Disabled'),
  primaryContainer('Primary Container'),
  primaryContainerHover('Primary Container Hover'),
  primaryOn('Primary On'),
  primaryOnContainer('Primary On Container'),
  secondary('Secondary'),
  secondaryHover('Secondary Hover'),
  secondaryPressed('Secondary Pressed'),
  secondaryDisabled('Secondary Disabled'),
  secondaryContainer('Secondary Container'),
  secondaryContainerHover('Secondary Container Hover'),
  secondaryOn('Secondary On'),
  secondaryOnContainer('Secondary On Container'),
  success('Success'),
  successHover('Success Hover'),
  successContainer('Success Container'),
  successOnContainer('Success On Container'),
  warning('Warning'),
  warningHover('Warning Hover'),
  warningContainer('Warning Container'),
  warningOnContainer('Warning On Container'),
  error('Error'),
  errorHover('Error Hover'),
  errorPressed('Error Pressed'),
  errorContainer('Error Container'),
  errorOnContainer('Error On Container'),
  info('Info'),
  infoHover('Info Hover'),
  infoContainer('Info Container'),
  infoOnContainer('Info On Container'),
  income('Income'),
  incomeContainer('Income Container'),
  incomeOnContainer('Income On Container'),
  expense('Expense'),
  expenseContainer('Expense Container'),
  expenseOnContainer('Expense On Container'),
  transfer('Transfer'),
  transferContainer('Transfer Container'),
  transferOnContainer('Transfer On Container'),
  interactionHover('Interaction Hover'),
  interactionPressed('Interaction Pressed'),
  controlBackground('Control Background'),
  controlBackgroundHover('Control Background Hover'),
  controlBackgroundPressed('Control Background Pressed'),
  controlSelected('Control Selected'),
  controlSelectedContent('Control Selected Content'),
  controlDisabledBackground('Control Disabled Background'),
  controlDisabledContent('Control Disabled Content'),
  inputBackground('Input Background'),
  inputBackgroundHover('Input Background Hover'),
  inputBorder('Input Border'),
  inputBorderHover('Input Border Hover'),
  inputBorderFocus('Input Border Focus'),
  inputPlaceholder('Input Placeholder'),
  inputText('Input Text'),
  inputErrorBorder('Input Error Border'),
  cardBackground('Card Background'),
  cardBackgroundHover('Card Background Hover'),
  cardBorder('Card Border'),
  cardSelected('Card Selected'),
  navigationBackground('Navigation Background'),
  navigationItem('Navigation Item'),
  navigationItemHover('Navigation Item Hover'),
  navigationItemActive('Navigation Item Active'),
  navigationItemActiveBackground('Navigation Item Active Background'),
  selectionBackground('Selection Background'),
  selectionContent('Selection Content'),
  overlay('Overlay'),
  scrim('Scrim'),
  focusRing('Focus Ring'),
  chartPrimary('Chart Primary'),
  chartSecondary('Chart Secondary'),
  chartTertiary('Chart Tertiary'),
  chartAccent1('Chart Accent 1'),
  chartAccent2('Chart Accent 2'),
  chartAccent3('Chart Accent 3'),
  chartAccent4('Chart Accent 4'),
  chartAccent5('Chart Accent 5'),
  navigationGlassSurface('Navigation Glass Surface'),
  navigationGlassBorder('Navigation Glass Border');

  const LedgerColorToken(this.figmaName);

  final String figmaName;
}

@immutable
final class LedgerColorScheme {
  const LedgerColorScheme._(this._colors);

  final Map<LedgerColorToken, Color> _colors;

  Color operator [](LedgerColorToken token) => _colors[token]!;

  Color get background => this[LedgerColorToken.background];
  Color get backgroundSecondary => this[LedgerColorToken.backgroundSecondary];
  Color get backgroundTertiary => this[LedgerColorToken.backgroundTertiary];
  Color get surface => this[LedgerColorToken.surface];
  Color get surfaceSecondary => this[LedgerColorToken.surfaceSecondary];
  Color get surfaceTertiary => this[LedgerColorToken.surfaceTertiary];
  Color get surfaceElevated => this[LedgerColorToken.surfaceElevated];
  Color get popupSurface => this[LedgerColorToken.popupSurface];
  Color get surfaceSunken => this[LedgerColorToken.surfaceSunken];
  Color get surfaceSelected => this[LedgerColorToken.surfaceSelected];
  Color get textPrimary => this[LedgerColorToken.textPrimary];
  Color get textSecondary => this[LedgerColorToken.textSecondary];
  Color get textMuted => this[LedgerColorToken.textMuted];
  Color get textDisabled => this[LedgerColorToken.textDisabled];
  Color get textInverse => this[LedgerColorToken.textInverse];
  Color get textLink => this[LedgerColorToken.textLink];
  Color get textLinkHover => this[LedgerColorToken.textLinkHover];
  Color get iconPrimary => this[LedgerColorToken.iconPrimary];
  Color get iconSecondary => this[LedgerColorToken.iconSecondary];
  Color get iconMuted => this[LedgerColorToken.iconMuted];
  Color get iconDisabled => this[LedgerColorToken.iconDisabled];
  Color get iconInverse => this[LedgerColorToken.iconInverse];
  Color get border => this[LedgerColorToken.border];
  Color get borderStrong => this[LedgerColorToken.borderStrong];
  Color get borderSubtle => this[LedgerColorToken.borderSubtle];
  Color get borderFocus => this[LedgerColorToken.borderFocus];
  Color get divider => this[LedgerColorToken.divider];
  Color get primary => this[LedgerColorToken.primary];
  Color get primaryHover => this[LedgerColorToken.primaryHover];
  Color get primaryPressed => this[LedgerColorToken.primaryPressed];
  Color get primaryDisabled => this[LedgerColorToken.primaryDisabled];
  Color get primaryContainer => this[LedgerColorToken.primaryContainer];
  Color get primaryContainerHover =>
      this[LedgerColorToken.primaryContainerHover];
  Color get primaryOn => this[LedgerColorToken.primaryOn];
  Color get primaryOnContainer => this[LedgerColorToken.primaryOnContainer];
  Color get secondary => this[LedgerColorToken.secondary];
  Color get secondaryHover => this[LedgerColorToken.secondaryHover];
  Color get secondaryPressed => this[LedgerColorToken.secondaryPressed];
  Color get secondaryDisabled => this[LedgerColorToken.secondaryDisabled];
  Color get secondaryContainer => this[LedgerColorToken.secondaryContainer];
  Color get secondaryContainerHover =>
      this[LedgerColorToken.secondaryContainerHover];
  Color get secondaryOn => this[LedgerColorToken.secondaryOn];
  Color get secondaryOnContainer => this[LedgerColorToken.secondaryOnContainer];
  Color get success => this[LedgerColorToken.success];
  Color get successHover => this[LedgerColorToken.successHover];
  Color get successContainer => this[LedgerColorToken.successContainer];
  Color get successOnContainer => this[LedgerColorToken.successOnContainer];
  Color get warning => this[LedgerColorToken.warning];
  Color get warningHover => this[LedgerColorToken.warningHover];
  Color get warningContainer => this[LedgerColorToken.warningContainer];
  Color get warningOnContainer => this[LedgerColorToken.warningOnContainer];
  Color get error => this[LedgerColorToken.error];
  Color get errorHover => this[LedgerColorToken.errorHover];
  Color get errorPressed => this[LedgerColorToken.errorPressed];
  Color get errorContainer => this[LedgerColorToken.errorContainer];
  Color get errorOnContainer => this[LedgerColorToken.errorOnContainer];
  Color get info => this[LedgerColorToken.info];
  Color get infoHover => this[LedgerColorToken.infoHover];
  Color get infoContainer => this[LedgerColorToken.infoContainer];
  Color get infoOnContainer => this[LedgerColorToken.infoOnContainer];
  Color get income => this[LedgerColorToken.income];
  Color get incomeContainer => this[LedgerColorToken.incomeContainer];
  Color get incomeOnContainer => this[LedgerColorToken.incomeOnContainer];
  Color get expense => this[LedgerColorToken.expense];
  Color get expenseContainer => this[LedgerColorToken.expenseContainer];
  Color get expenseOnContainer => this[LedgerColorToken.expenseOnContainer];
  Color get transfer => this[LedgerColorToken.transfer];
  Color get transferContainer => this[LedgerColorToken.transferContainer];
  Color get transferOnContainer => this[LedgerColorToken.transferOnContainer];
  Color get interactionHover => this[LedgerColorToken.interactionHover];
  Color get interactionPressed => this[LedgerColorToken.interactionPressed];
  Color get controlBackground => this[LedgerColorToken.controlBackground];
  Color get controlBackgroundHover =>
      this[LedgerColorToken.controlBackgroundHover];
  Color get controlBackgroundPressed =>
      this[LedgerColorToken.controlBackgroundPressed];
  Color get controlSelected => this[LedgerColorToken.controlSelected];
  Color get controlSelectedContent =>
      this[LedgerColorToken.controlSelectedContent];
  Color get controlDisabledBackground =>
      this[LedgerColorToken.controlDisabledBackground];
  Color get controlDisabledContent =>
      this[LedgerColorToken.controlDisabledContent];
  Color get inputBackground => this[LedgerColorToken.inputBackground];
  Color get inputBackgroundHover => this[LedgerColorToken.inputBackgroundHover];
  Color get inputBorder => this[LedgerColorToken.inputBorder];
  Color get inputBorderHover => this[LedgerColorToken.inputBorderHover];
  Color get inputBorderFocus => this[LedgerColorToken.inputBorderFocus];
  Color get inputPlaceholder => this[LedgerColorToken.inputPlaceholder];
  Color get inputText => this[LedgerColorToken.inputText];
  Color get inputErrorBorder => this[LedgerColorToken.inputErrorBorder];
  Color get cardBackground => this[LedgerColorToken.cardBackground];
  Color get cardBackgroundHover => this[LedgerColorToken.cardBackgroundHover];
  Color get cardBorder => this[LedgerColorToken.cardBorder];
  Color get cardSelected => this[LedgerColorToken.cardSelected];
  Color get navigationBackground => this[LedgerColorToken.navigationBackground];
  Color get navigationItem => this[LedgerColorToken.navigationItem];
  Color get navigationItemHover => this[LedgerColorToken.navigationItemHover];
  Color get navigationItemActive => this[LedgerColorToken.navigationItemActive];
  Color get navigationItemActiveBackground =>
      this[LedgerColorToken.navigationItemActiveBackground];
  Color get selectionBackground => this[LedgerColorToken.selectionBackground];
  Color get selectionContent => this[LedgerColorToken.selectionContent];
  Color get overlay => this[LedgerColorToken.overlay];
  Color get scrim => this[LedgerColorToken.scrim];
  Color get focusRing => this[LedgerColorToken.focusRing];
  Color get chartPrimary => this[LedgerColorToken.chartPrimary];
  Color get chartSecondary => this[LedgerColorToken.chartSecondary];
  Color get chartTertiary => this[LedgerColorToken.chartTertiary];
  Color get chartAccent1 => this[LedgerColorToken.chartAccent1];
  Color get chartAccent2 => this[LedgerColorToken.chartAccent2];
  Color get chartAccent3 => this[LedgerColorToken.chartAccent3];
  Color get chartAccent4 => this[LedgerColorToken.chartAccent4];
  Color get chartAccent5 => this[LedgerColorToken.chartAccent5];
  Color get navigationGlassSurface =>
      this[LedgerColorToken.navigationGlassSurface];
  Color get navigationGlassBorder =>
      this[LedgerColorToken.navigationGlassBorder];

  LedgerColorScheme copyWith({
    Map<LedgerColorToken, Color> colors = const {},
  }) => LedgerColorScheme._(Map.unmodifiable({..._colors, ...colors}));

  LedgerColorScheme lerp(LedgerColorScheme other, double t) =>
      LedgerColorScheme._(
        Map.unmodifiable({
          for (final token in LedgerColorToken.values)
            token: Color.lerp(this[token], other[token], t),
        }),
      );

  // The glass colors are translucent literals in Figma. Keep their authored alpha.
  static final light = LedgerColorScheme._(
    Map.unmodifiable({
      LedgerColorToken.background: LedgerPalette.neutral50,
      LedgerColorToken.backgroundSecondary: LedgerPalette.neutral100,
      LedgerColorToken.backgroundTertiary: LedgerPalette.neutral200,
      LedgerColorToken.surface: LedgerPalette.neutral0,
      LedgerColorToken.surfaceSecondary: LedgerPalette.neutral50,
      LedgerColorToken.surfaceTertiary: LedgerPalette.neutral100,
      LedgerColorToken.surfaceElevated: LedgerPalette.neutral0,
      LedgerColorToken.popupSurface: LedgerPalette.neutral50,
      LedgerColorToken.surfaceSunken: LedgerPalette.neutral100,
      LedgerColorToken.surfaceSelected: LedgerPalette.primary50,
      LedgerColorToken.textPrimary: LedgerPalette.neutral900,
      LedgerColorToken.textSecondary: LedgerPalette.neutral600,
      LedgerColorToken.textMuted: LedgerPalette.neutral500,
      LedgerColorToken.textDisabled: LedgerPalette.neutral400,
      LedgerColorToken.textInverse: LedgerPalette.neutral0,
      LedgerColorToken.textLink: LedgerPalette.secondary700,
      LedgerColorToken.textLinkHover: LedgerPalette.secondary800,
      LedgerColorToken.iconPrimary: LedgerPalette.neutral800,
      LedgerColorToken.iconSecondary: LedgerPalette.neutral500,
      LedgerColorToken.iconMuted: LedgerPalette.neutral400,
      LedgerColorToken.iconDisabled: LedgerPalette.neutral300,
      LedgerColorToken.iconInverse: LedgerPalette.neutral0,
      LedgerColorToken.border: LedgerPalette.neutral200,
      LedgerColorToken.borderStrong: LedgerPalette.neutral300,
      LedgerColorToken.borderSubtle: LedgerPalette.neutral100,
      LedgerColorToken.borderFocus: LedgerPalette.primary700,
      LedgerColorToken.divider: LedgerPalette.neutral200,
      LedgerColorToken.primary: LedgerPalette.primary700,
      LedgerColorToken.primaryHover: Color.lerp(
        LedgerPalette.primary700,
        LedgerPalette.primary800,
        0.4,
      ),
      LedgerColorToken.primaryPressed: LedgerPalette.primary800,
      LedgerColorToken.primaryDisabled: LedgerPalette.neutral300,
      LedgerColorToken.primaryContainer: LedgerPalette.primary100,
      LedgerColorToken.primaryContainerHover: Color.lerp(
        LedgerPalette.primary100,
        LedgerPalette.primary200,
        0.5,
      ),
      LedgerColorToken.primaryOn: LedgerPalette.neutral0,
      LedgerColorToken.primaryOnContainer: LedgerPalette.primary800,
      LedgerColorToken.secondary: LedgerPalette.secondary700,
      LedgerColorToken.secondaryHover: LedgerPalette.secondary800,
      LedgerColorToken.secondaryPressed: LedgerPalette.secondary900,
      LedgerColorToken.secondaryDisabled: LedgerPalette.neutral300,
      LedgerColorToken.secondaryContainer: LedgerPalette.secondary100,
      LedgerColorToken.secondaryContainerHover: LedgerPalette.secondary200,
      LedgerColorToken.secondaryOn: LedgerPalette.neutral0,
      LedgerColorToken.secondaryOnContainer: LedgerPalette.secondary800,
      LedgerColorToken.success: LedgerPalette.success700,
      LedgerColorToken.successHover: LedgerPalette.success900,
      LedgerColorToken.successContainer: LedgerPalette.success100,
      LedgerColorToken.successOnContainer: LedgerPalette.success900,
      LedgerColorToken.warning: LedgerPalette.warning700,
      LedgerColorToken.warningHover: LedgerPalette.warning900,
      LedgerColorToken.warningContainer: LedgerPalette.warning100,
      LedgerColorToken.warningOnContainer: LedgerPalette.warning900,
      LedgerColorToken.error: LedgerPalette.error700,
      LedgerColorToken.errorHover: Color.lerp(
        LedgerPalette.error700,
        LedgerPalette.error900,
        0.3,
      ),
      LedgerColorToken.errorPressed: Color.lerp(
        LedgerPalette.error700,
        LedgerPalette.error900,
        0.65,
      ),
      LedgerColorToken.errorContainer: LedgerPalette.error100,
      LedgerColorToken.errorOnContainer: LedgerPalette.error900,
      LedgerColorToken.info: LedgerPalette.info700,
      LedgerColorToken.infoHover: LedgerPalette.info900,
      LedgerColorToken.infoContainer: LedgerPalette.info100,
      LedgerColorToken.infoOnContainer: LedgerPalette.info900,
      LedgerColorToken.income: LedgerPalette.success700,
      LedgerColorToken.incomeContainer: LedgerPalette.success100,
      LedgerColorToken.incomeOnContainer: LedgerPalette.success900,
      LedgerColorToken.expense: LedgerPalette.financeExpense,
      LedgerColorToken.expenseContainer: LedgerPalette.error100,
      LedgerColorToken.expenseOnContainer: LedgerPalette.error900,
      LedgerColorToken.transfer: LedgerPalette.financeTransfer,
      LedgerColorToken.transferContainer: LedgerPalette.secondary100,
      LedgerColorToken.transferOnContainer: LedgerPalette.secondary900,
      LedgerColorToken.interactionHover: LedgerPalette.neutral950.withValues(
        alpha: 0.055,
      ),
      LedgerColorToken.interactionPressed: LedgerPalette.neutral950.withValues(
        alpha: 0.11,
      ),
      LedgerColorToken.controlBackground: LedgerPalette.neutral100,
      LedgerColorToken.controlBackgroundHover: Color.lerp(
        LedgerPalette.neutral100,
        LedgerPalette.neutral200,
        0.6,
      ),
      LedgerColorToken.controlBackgroundPressed: LedgerPalette.neutral200,
      LedgerColorToken.controlSelected: LedgerPalette.primary100,
      LedgerColorToken.controlSelectedContent: LedgerPalette.primary800,
      LedgerColorToken.controlDisabledBackground: LedgerPalette.neutral100,
      LedgerColorToken.controlDisabledContent: LedgerPalette.neutral400,
      LedgerColorToken.inputBackground: LedgerPalette.neutral0,
      LedgerColorToken.inputBackgroundHover: LedgerPalette.neutral50,
      LedgerColorToken.inputBorder: LedgerPalette.neutral500,
      LedgerColorToken.inputBorderHover: LedgerPalette.neutral600,
      LedgerColorToken.inputBorderFocus: LedgerPalette.primary700,
      LedgerColorToken.inputPlaceholder: LedgerPalette.neutral500,
      LedgerColorToken.inputText: LedgerPalette.neutral900,
      LedgerColorToken.inputErrorBorder: LedgerPalette.error700,
      LedgerColorToken.cardBackground: LedgerPalette.neutral0,
      LedgerColorToken.cardBackgroundHover: LedgerPalette.neutral50,
      LedgerColorToken.cardBorder: LedgerPalette.neutral200,
      LedgerColorToken.cardSelected: LedgerPalette.primary50,
      LedgerColorToken.navigationBackground: LedgerPalette.neutral0,
      LedgerColorToken.navigationItem: LedgerPalette.neutral600,
      LedgerColorToken.navigationItemHover: LedgerPalette.neutral950.withValues(
        alpha: 0.055,
      ),
      LedgerColorToken.navigationItemActive: LedgerPalette.primary700,
      LedgerColorToken.navigationItemActiveBackground: LedgerPalette.primary50,
      LedgerColorToken.selectionBackground: LedgerPalette.primary100,
      LedgerColorToken.selectionContent: LedgerPalette.primary800,
      LedgerColorToken.overlay: LedgerPalette.neutral950,
      LedgerColorToken.scrim: LedgerPalette.neutral950,
      LedgerColorToken.focusRing: LedgerPalette.primary700,
      LedgerColorToken.chartPrimary: LedgerPalette.chart1,
      LedgerColorToken.chartSecondary: LedgerPalette.chart2,
      LedgerColorToken.chartTertiary: LedgerPalette.chart3,
      LedgerColorToken.chartAccent1: LedgerPalette.chart4,
      LedgerColorToken.chartAccent2: LedgerPalette.chart5,
      LedgerColorToken.chartAccent3: LedgerPalette.chart6,
      LedgerColorToken.chartAccent4: LedgerPalette.chart7,
      LedgerColorToken.chartAccent5: LedgerPalette.chart8,
      LedgerColorToken.navigationGlassSurface: LedgerPalette.neutral0
          .withValues(alpha: 0.84),
      LedgerColorToken.navigationGlassBorder: LedgerPalette.neutral300
          .withValues(alpha: 0.45),
    }),
  );

  static final dark = LedgerColorScheme._(
    Map.unmodifiable({
      LedgerColorToken.background: LedgerPalette.neutral950,
      LedgerColorToken.backgroundSecondary: LedgerPalette.neutral900,
      LedgerColorToken.backgroundTertiary: LedgerPalette.neutral800,
      LedgerColorToken.surface: LedgerPalette.neutral900,
      LedgerColorToken.surfaceSecondary: LedgerPalette.neutral800,
      LedgerColorToken.surfaceTertiary: LedgerPalette.neutral700,
      LedgerColorToken.surfaceElevated: LedgerPalette.neutral800,
      LedgerColorToken.popupSurface: LedgerPalette.neutral800,
      LedgerColorToken.surfaceSunken: LedgerPalette.neutral950,
      LedgerColorToken.surfaceSelected: LedgerPalette.primary900,
      LedgerColorToken.textPrimary: LedgerPalette.neutral50,
      LedgerColorToken.textSecondary: LedgerPalette.neutral300,
      LedgerColorToken.textMuted: LedgerPalette.neutral400,
      LedgerColorToken.textDisabled: LedgerPalette.neutral600,
      LedgerColorToken.textInverse: LedgerPalette.neutral950,
      LedgerColorToken.textLink: LedgerPalette.secondary400,
      LedgerColorToken.textLinkHover: LedgerPalette.secondary300,
      LedgerColorToken.iconPrimary: LedgerPalette.neutral100,
      LedgerColorToken.iconSecondary: LedgerPalette.neutral400,
      LedgerColorToken.iconMuted: LedgerPalette.neutral500,
      LedgerColorToken.iconDisabled: LedgerPalette.neutral600,
      LedgerColorToken.iconInverse: LedgerPalette.neutral950,
      LedgerColorToken.border: LedgerPalette.neutral800,
      LedgerColorToken.borderStrong: LedgerPalette.neutral700,
      LedgerColorToken.borderSubtle: LedgerPalette.neutral900,
      LedgerColorToken.borderFocus: LedgerPalette.primary400,
      LedgerColorToken.divider: LedgerPalette.neutral800,
      LedgerColorToken.primary: LedgerPalette.primary400,
      LedgerColorToken.primaryHover: Color.lerp(
        LedgerPalette.primary400,
        LedgerPalette.primary300,
        0.35,
      ),
      LedgerColorToken.primaryPressed: LedgerPalette.primary500,
      LedgerColorToken.primaryDisabled: LedgerPalette.neutral700,
      LedgerColorToken.primaryContainer: LedgerPalette.primary900,
      LedgerColorToken.primaryContainerHover: Color.lerp(
        LedgerPalette.primary900,
        LedgerPalette.primary700,
        0.45,
      ),
      LedgerColorToken.primaryOn: LedgerPalette.neutral950,
      LedgerColorToken.primaryOnContainer: LedgerPalette.primary100,
      LedgerColorToken.secondary: LedgerPalette.secondary400,
      LedgerColorToken.secondaryHover: LedgerPalette.secondary300,
      LedgerColorToken.secondaryPressed: LedgerPalette.secondary500,
      LedgerColorToken.secondaryDisabled: LedgerPalette.neutral700,
      LedgerColorToken.secondaryContainer: LedgerPalette.secondary900,
      LedgerColorToken.secondaryContainerHover: LedgerPalette.secondary800,
      LedgerColorToken.secondaryOn: LedgerPalette.neutral950,
      LedgerColorToken.secondaryOnContainer: LedgerPalette.secondary100,
      LedgerColorToken.success: LedgerPalette.success500,
      LedgerColorToken.successHover: LedgerPalette.success600,
      LedgerColorToken.successContainer: LedgerPalette.success900,
      LedgerColorToken.successOnContainer: LedgerPalette.success100,
      LedgerColorToken.warning: LedgerPalette.warning500,
      LedgerColorToken.warningHover: LedgerPalette.warning600,
      LedgerColorToken.warningContainer: LedgerPalette.warning900,
      LedgerColorToken.warningOnContainer: LedgerPalette.warning100,
      LedgerColorToken.error: LedgerPalette.error400,
      LedgerColorToken.errorHover: Color.lerp(
        LedgerPalette.error400,
        LedgerPalette.error200,
        0.18,
      ),
      LedgerColorToken.errorPressed: Color.lerp(
        LedgerPalette.error500,
        LedgerPalette.error600,
        0.45,
      ),
      LedgerColorToken.errorContainer: LedgerPalette.error900,
      LedgerColorToken.errorOnContainer: LedgerPalette.error100,
      LedgerColorToken.info: LedgerPalette.info500,
      LedgerColorToken.infoHover: LedgerPalette.info600,
      LedgerColorToken.infoContainer: LedgerPalette.info900,
      LedgerColorToken.infoOnContainer: LedgerPalette.info100,
      LedgerColorToken.income: LedgerPalette.success500,
      LedgerColorToken.incomeContainer: LedgerPalette.success900,
      LedgerColorToken.incomeOnContainer: LedgerPalette.success100,
      LedgerColorToken.expense: LedgerPalette.error400,
      LedgerColorToken.expenseContainer: LedgerPalette.error900,
      LedgerColorToken.expenseOnContainer: LedgerPalette.error100,
      LedgerColorToken.transfer: LedgerPalette.secondary400,
      LedgerColorToken.transferContainer: LedgerPalette.secondary900,
      LedgerColorToken.transferOnContainer: LedgerPalette.secondary100,
      LedgerColorToken.interactionHover: LedgerPalette.neutral0.withValues(
        alpha: 0.07,
      ),
      LedgerColorToken.interactionPressed: LedgerPalette.neutral0.withValues(
        alpha: 0.13,
      ),
      LedgerColorToken.controlBackground: LedgerPalette.neutral800,
      LedgerColorToken.controlBackgroundHover: Color.lerp(
        LedgerPalette.neutral800,
        LedgerPalette.neutral700,
        0.6,
      ),
      LedgerColorToken.controlBackgroundPressed: LedgerPalette.neutral700,
      LedgerColorToken.controlSelected: LedgerPalette.primary900,
      LedgerColorToken.controlSelectedContent: LedgerPalette.primary100,
      LedgerColorToken.controlDisabledBackground: LedgerPalette.neutral800,
      LedgerColorToken.controlDisabledContent: LedgerPalette.neutral600,
      LedgerColorToken.inputBackground: LedgerPalette.neutral900,
      LedgerColorToken.inputBackgroundHover: LedgerPalette.neutral800,
      LedgerColorToken.inputBorder: LedgerPalette.neutral500,
      LedgerColorToken.inputBorderHover: LedgerPalette.neutral400,
      LedgerColorToken.inputBorderFocus: LedgerPalette.primary400,
      LedgerColorToken.inputPlaceholder: LedgerPalette.neutral400,
      LedgerColorToken.inputText: LedgerPalette.neutral50,
      LedgerColorToken.inputErrorBorder: LedgerPalette.error500,
      LedgerColorToken.cardBackground: LedgerPalette.neutral900,
      LedgerColorToken.cardBackgroundHover: LedgerPalette.neutral800,
      LedgerColorToken.cardBorder: LedgerPalette.neutral800,
      LedgerColorToken.cardSelected: LedgerPalette.primary900,
      LedgerColorToken.navigationBackground: LedgerPalette.neutral950,
      LedgerColorToken.navigationItem: LedgerPalette.neutral400,
      LedgerColorToken.navigationItemHover: LedgerPalette.neutral0.withValues(
        alpha: 0.07,
      ),
      LedgerColorToken.navigationItemActive: LedgerPalette.primary300,
      LedgerColorToken.navigationItemActiveBackground: LedgerPalette.primary900,
      LedgerColorToken.selectionBackground: LedgerPalette.primary900,
      LedgerColorToken.selectionContent: LedgerPalette.primary100,
      LedgerColorToken.overlay: LedgerPalette.neutral950,
      LedgerColorToken.scrim: LedgerPalette.neutral950,
      LedgerColorToken.focusRing: LedgerPalette.primary400,
      LedgerColorToken.chartPrimary: LedgerPalette.chart1,
      LedgerColorToken.chartSecondary: LedgerPalette.chart2,
      LedgerColorToken.chartTertiary: LedgerPalette.chart3,
      LedgerColorToken.chartAccent1: LedgerPalette.chart4,
      LedgerColorToken.chartAccent2: LedgerPalette.chart5,
      LedgerColorToken.chartAccent3: LedgerPalette.chart6,
      LedgerColorToken.chartAccent4: LedgerPalette.chart7,
      LedgerColorToken.chartAccent5: LedgerPalette.chart8,
      LedgerColorToken.navigationGlassSurface: LedgerPalette.neutral950
          .withValues(alpha: 0.84),
      LedgerColorToken.navigationGlassBorder: LedgerPalette.neutral700
          .withValues(alpha: 0.45),
    }),
  );
}
