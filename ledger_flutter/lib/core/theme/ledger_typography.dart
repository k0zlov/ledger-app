import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

enum LedgerTextToken {
  displayLarge('Display/Large'),
  displaySmall('Display/Small'),
  headingH1('Heading/H1'),
  headingH2('Heading/H2'),
  headingH3('Heading/H3'),
  headingH4('Heading/H4'),
  headingH5('Heading/H5'),
  headingH6('Heading/H6'),
  bodyLarge('Body/Large'),
  bodyLargeMedium('Body/Large Medium'),
  bodyRegular('Body/Regular'),
  bodyMedium('Body/Medium'),
  bodySemibold('Body/Semibold'),
  bodySmall('Body/Small'),
  bodySmallMedium('Body/Small Medium'),
  labelLarge('Label/Large'),
  labelMedium('Label/Medium'),
  labelSmall('Label/Small'),
  captionRegular('Caption/Regular'),
  captionMedium('Caption/Medium'),
  overline('Overline'),
  numberHero('Number/Hero'),
  numberLarge('Number/Large'),
  numberMedium('Number/Medium');

  const LedgerTextToken(this.figmaName);
  final String figmaName;
}

@immutable
final class LedgerTypography {
  const LedgerTypography._(this._styles);

  static const fontFamily = 'Inter';
  static const weightRegular = 'Regular';
  static const weightMedium = 'Medium';
  static const weightSemibold = 'Semi Bold';
  static const weightBold = 'Bold';
  static const double weightNumericRegular = 400;
  static const double weightNumericMedium = 500;
  static const double weightNumericSemibold = 600;
  static const double weightNumericBold = 700;
  static const double size2xs = 11;
  static const double sizeXs = 12;
  static const double sizeSm = 14;
  static const double sizeMd = 16;
  static const double sizeLg = 18;
  static const double sizeXl = 20;
  static const double size2xl = 24;
  static const double size3xl = 28;
  static const double size4xl = 32;
  static const double size5xl = 40;
  static const double size6xl = 48;
  static const double lineHeightXs = 16;
  static const double lineHeightSm = 20;
  static const double lineHeightMd = 24;
  static const double lineHeightLg = 26;
  static const double lineHeightXl = 28;
  static const double lineHeight2xl = 32;
  static const double lineHeight3xl = 36;
  static const double lineHeight4xl = 40;
  static const double lineHeight5xl = 48;
  static const double lineHeight6xl = 56;
  static const double letterSpacingDefault = 0;
  static const double letterSpacingTight = -0.5;
  static const double letterSpacingWide = 0.5;

  final Map<LedgerTextToken, TextStyle> _styles;

  TextStyle operator [](LedgerTextToken token) => _styles[token]!;

  TextStyle get displayLarge => this[LedgerTextToken.displayLarge];
  TextStyle get displaySmall => this[LedgerTextToken.displaySmall];
  TextStyle get headingH1 => this[LedgerTextToken.headingH1];
  TextStyle get headingH2 => this[LedgerTextToken.headingH2];
  TextStyle get headingH3 => this[LedgerTextToken.headingH3];
  TextStyle get headingH4 => this[LedgerTextToken.headingH4];
  TextStyle get headingH5 => this[LedgerTextToken.headingH5];
  TextStyle get headingH6 => this[LedgerTextToken.headingH6];
  TextStyle get bodyLarge => this[LedgerTextToken.bodyLarge];
  TextStyle get bodyLargeMedium => this[LedgerTextToken.bodyLargeMedium];
  TextStyle get bodyRegular => this[LedgerTextToken.bodyRegular];
  TextStyle get bodyMedium => this[LedgerTextToken.bodyMedium];
  TextStyle get bodySemibold => this[LedgerTextToken.bodySemibold];
  TextStyle get bodySmall => this[LedgerTextToken.bodySmall];
  TextStyle get bodySmallMedium => this[LedgerTextToken.bodySmallMedium];
  TextStyle get labelLarge => this[LedgerTextToken.labelLarge];
  TextStyle get labelMedium => this[LedgerTextToken.labelMedium];
  TextStyle get labelSmall => this[LedgerTextToken.labelSmall];
  TextStyle get captionRegular => this[LedgerTextToken.captionRegular];
  TextStyle get captionMedium => this[LedgerTextToken.captionMedium];
  TextStyle get overline => this[LedgerTextToken.overline];
  TextStyle get numberHero => this[LedgerTextToken.numberHero];
  TextStyle get numberLarge => this[LedgerTextToken.numberLarge];
  TextStyle get numberMedium => this[LedgerTextToken.numberMedium];

  LedgerTypography copyWith({
    Map<LedgerTextToken, TextStyle> styles = const {},
  }) => LedgerTypography._(Map.unmodifiable({..._styles, ...styles}));

  LedgerTypography lerp(LedgerTypography other, double t) => LedgerTypography._(
    Map.unmodifiable({
      for (final token in LedgerTextToken.values)
        token: TextStyle.lerp(this[token], other[token], t),
    }),
  );

  static const inter = LedgerTypography._({
    LedgerTextToken.displayLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: size6xl,
      height: lineHeight6xl / size6xl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w700,
      fontVariations: [FontVariation('wght', weightNumericBold)],
    ),
    LedgerTextToken.displaySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: size5xl,
      height: lineHeight5xl / size5xl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w700,
      fontVariations: [FontVariation('wght', weightNumericBold)],
    ),
    LedgerTextToken.headingH1: TextStyle(
      fontFamily: fontFamily,
      fontSize: size4xl,
      height: lineHeight4xl / size4xl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w700,
      fontVariations: [FontVariation('wght', weightNumericBold)],
    ),
    LedgerTextToken.headingH2: TextStyle(
      fontFamily: fontFamily,
      fontSize: size3xl,
      height: lineHeight3xl / size3xl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.headingH3: TextStyle(
      fontFamily: fontFamily,
      fontSize: size2xl,
      height: lineHeight2xl / size2xl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.headingH4: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeXl,
      height: lineHeightXl / sizeXl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.headingH5: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeLg,
      height: lineHeightLg / sizeLg,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.headingH6: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeMd,
      height: lineHeightMd / sizeMd,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.bodyLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeLg,
      height: lineHeightXl / sizeLg,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w400,
      fontVariations: [FontVariation('wght', weightNumericRegular)],
    ),
    LedgerTextToken.bodyLargeMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeLg,
      height: lineHeightXl / sizeLg,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w500,
      fontVariations: [FontVariation('wght', weightNumericMedium)],
    ),
    LedgerTextToken.bodyRegular: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeMd,
      height: lineHeightMd / sizeMd,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w400,
      fontVariations: [FontVariation('wght', weightNumericRegular)],
    ),
    LedgerTextToken.bodyMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeMd,
      height: lineHeightMd / sizeMd,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w500,
      fontVariations: [FontVariation('wght', weightNumericMedium)],
    ),
    LedgerTextToken.bodySemibold: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeMd,
      height: lineHeightMd / sizeMd,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.bodySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeSm,
      height: lineHeightSm / sizeSm,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w400,
      fontVariations: [FontVariation('wght', weightNumericRegular)],
    ),
    LedgerTextToken.bodySmallMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeSm,
      height: lineHeightSm / sizeSm,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w500,
      fontVariations: [FontVariation('wght', weightNumericMedium)],
    ),
    LedgerTextToken.labelLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeMd,
      height: lineHeightMd / sizeMd,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.labelMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeSm,
      height: lineHeightSm / sizeSm,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.labelSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeXs,
      height: lineHeightXs / sizeXs,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.captionRegular: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeXs,
      height: lineHeightXs / sizeXs,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w400,
      fontVariations: [FontVariation('wght', weightNumericRegular)],
    ),
    LedgerTextToken.captionMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeXs,
      height: lineHeightXs / sizeXs,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w500,
      fontVariations: [FontVariation('wght', weightNumericMedium)],
    ),
    LedgerTextToken.overline: TextStyle(
      fontFamily: fontFamily,
      fontSize: size2xs,
      height: lineHeightXs / size2xs,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.numberHero: TextStyle(
      fontFamily: fontFamily,
      fontSize: size5xl,
      height: lineHeight5xl / size5xl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w700,
      fontVariations: [FontVariation('wght', weightNumericBold)],
    ),
    LedgerTextToken.numberLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: size3xl,
      height: lineHeight3xl / size3xl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
    LedgerTextToken.numberMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: sizeXl,
      height: lineHeightXl / sizeXl,
      letterSpacing: letterSpacingDefault,
      fontWeight: FontWeight.w600,
      fontVariations: [FontVariation('wght', weightNumericSemibold)],
    ),
  });
}
