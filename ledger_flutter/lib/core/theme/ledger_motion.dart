import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

@immutable
final class LedgerMotion {
  const LedgerMotion({
    this.themeDuration = const Duration(milliseconds: 200),
    this.themeCurve = Curves.easeInOut,
    this.branchDuration = const Duration(milliseconds: 250),
    this.branchCurve = Curves.easeInOutCubic,
    this.profileMenuOpen = const Duration(milliseconds: 150),
    this.profileMenuClose = const Duration(milliseconds: 110),
  });

  // Developer-defined until the design includes shared motion tokens.
  final Duration themeDuration;
  final Curve themeCurve;
  final Duration branchDuration;
  final Curve branchCurve;
  final Duration profileMenuOpen;
  final Duration profileMenuClose;

  LedgerMotion lerp(LedgerMotion other, double t) => LedgerMotion(
    themeDuration: _lerpDuration(themeDuration, other.themeDuration, t),
    themeCurve: t < 0.5 ? themeCurve : other.themeCurve,
    branchDuration: _lerpDuration(branchDuration, other.branchDuration, t),
    branchCurve: t < 0.5 ? branchCurve : other.branchCurve,
    profileMenuOpen: _lerpDuration(profileMenuOpen, other.profileMenuOpen, t),
    profileMenuClose: _lerpDuration(
      profileMenuClose,
      other.profileMenuClose,
      t,
    ),
  );

  static Duration _lerpDuration(Duration a, Duration b, double t) => Duration(
    microseconds: lerpDouble(a.inMicroseconds, b.inMicroseconds, t)!.round(),
  );
}
