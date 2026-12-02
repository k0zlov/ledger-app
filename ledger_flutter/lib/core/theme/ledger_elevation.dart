import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
final class LedgerElevation {
  const LedgerElevation._({
    required this.navigationGlassBlur,
    required this.navigationGlassShadows,
    required this.overlayPanelShadows,
  });

  final double navigationGlassBlur;
  final List<BoxShadow> navigationGlassShadows;
  final List<BoxShadow> overlayPanelShadows;

  static const _panelShadow = [
    BoxShadow(
      color: Color.from(alpha: 0.12, red: 0, green: 0, blue: 0),
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  static const figma = LedgerElevation._(
    navigationGlassBlur: 20,
    navigationGlassShadows: _panelShadow,
    overlayPanelShadows: _panelShadow,
  );

  LedgerElevation lerp(LedgerElevation other, double t) => LedgerElevation._(
    navigationGlassBlur: lerpDouble(
      navigationGlassBlur,
      other.navigationGlassBlur,
      t,
    )!,
    navigationGlassShadows: List.unmodifiable(
      BoxShadow.lerpList(
        navigationGlassShadows,
        other.navigationGlassShadows,
        t,
      )!,
    ),
    overlayPanelShadows: List.unmodifiable(
      BoxShadow.lerpList(overlayPanelShadows, other.overlayPanelShadows, t)!,
    ),
  );
}
