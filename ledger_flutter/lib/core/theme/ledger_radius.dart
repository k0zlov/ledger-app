import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

@immutable
final class LedgerRadius {
  const LedgerRadius({
    this.small = 4, // Radius/Small
    this.medium = 8, // Radius/Medium
    this.large = 12, // Radius/Large
    this.xL = 16, // Radius/XL
    this.card = 18, // Radius/Card
    this.pill = 999, // Radius/Pill
  });

  final double small;
  final double medium;
  final double large;
  final double xL;
  final double card;
  final double pill;

  LedgerRadius lerp(LedgerRadius other, double t) => LedgerRadius(
    small: lerpDouble(small, other.small, t)!,
    medium: lerpDouble(medium, other.medium, t)!,
    large: lerpDouble(large, other.large, t)!,
    xL: lerpDouble(xL, other.xL, t)!,
    card: lerpDouble(card, other.card, t)!,
    pill: lerpDouble(pill, other.pill, t)!,
  );
}
