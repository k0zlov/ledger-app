import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

@immutable
final class LedgerSpacing {
  const LedgerSpacing({
    this.xXSmall = 4, // Spacing/XXSmall
    this.xSmall = 8, // Spacing/XSmall
    this.small = 12, // Spacing/Small
    this.medium = 16, // Spacing/Medium
    this.xLarge = 24, // Spacing/XLarge
    this.xXLarge = 32, // Spacing/XXLarge
    this.xXXLarge = 40, // Spacing/XXXLarge
    this.xXXXLarge = 48, // Spacing/XXXXLarge
    this.large = 20, // Spacing/Large
  });

  final double xXSmall;
  final double xSmall;
  final double small;
  final double medium;
  final double xLarge;
  final double xXLarge;
  final double xXXLarge;
  final double xXXXLarge;
  final double large;

  LedgerSpacing lerp(LedgerSpacing other, double t) => LedgerSpacing(
    xXSmall: lerpDouble(xXSmall, other.xXSmall, t)!,
    xSmall: lerpDouble(xSmall, other.xSmall, t)!,
    small: lerpDouble(small, other.small, t)!,
    medium: lerpDouble(medium, other.medium, t)!,
    xLarge: lerpDouble(xLarge, other.xLarge, t)!,
    xXLarge: lerpDouble(xXLarge, other.xXLarge, t)!,
    xXXLarge: lerpDouble(xXXLarge, other.xXXLarge, t)!,
    xXXXLarge: lerpDouble(xXXXLarge, other.xXXXLarge, t)!,
    large: lerpDouble(large, other.large, t)!,
  );
}
