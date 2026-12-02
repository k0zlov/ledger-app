import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

@immutable
final class LedgerLayout {
  const LedgerLayout({
    this.iconSmall = 16, // Size/Icon/Small
    this.iconMedium = 20, // Size/Icon/Medium
    this.iconLarge = 24, // Size/Icon/Large
    this.buttonMediumHeight = 44, // Size/Button/Medium
    this.bottomItemHeight = 58, // Size/BottomItem/Height
    this.bottomBarHeight = 76, // Size/BottomBar/Height
    this.mobilePagePadding = 18, // Layout/Mobile/PagePadding
    this.desktopPagePadding = 36, // Layout/Desktop/PagePadding
    this.buttonSmallHeight = 36, // Size/Button/Small
    this.buttonLargeHeight = 52, // Size/Button/Large
    this.inputSmallHeight = 40, // Size/Input/Small
    this.inputMediumHeight = 48, // Size/Input/Medium
    this.inputLargeHeight = 56, // Size/Input/Large
    this.sidebarWidth = 228,
    this.sidebarItemHorizontalPadding = 10,
    this.sidebarItemVerticalPadding = 6,
    this.desktopScrollbarGutter = 16,
    this.desktopScrollbarThickness = 6,
    this.borderWidth = 1, // Component standard stroke
    this.selectedBorderWidth = 2, // Component selected stroke
    this.chartBarStrokeWidth = 1.5, // Chart/Bar stroke
    // Authored component reference sizes.
    this.inputWidth = 272,
    this.bottomItemWidth = 76,
    this.bottomBarMaxWidth = 354,
    this.progressTrackWidth = 300,
    this.progressTrackHeight = 8,
    this.transactionRowWidth = 440,
    this.authCardWidth = 440,
    this.budgetCardWidth = 288,
    this.dialogWidth = 400,
    this.menuItemWidth = 220,
    this.userProfileWidth = 178,
    this.chartBarWidth = 24,
    this.chartDesktopWidth = 520,
    this.chartMobileWidth = 320,
    this.textAreaMinHeight = 120,
    this.chartPlotHeight = 220,
    this.chartDonutDiameter = 200,
    this.chartDonutRingWidth = 26,
    this.chartGroupedBarWidth = 16,
  });

  final double iconSmall;
  final double iconMedium;
  final double iconLarge;
  final double buttonMediumHeight;
  final double bottomItemHeight;
  final double bottomBarHeight;
  final double mobilePagePadding;
  final double desktopPagePadding;
  final double buttonSmallHeight;
  final double buttonLargeHeight;
  final double inputSmallHeight;
  final double inputMediumHeight;
  final double inputLargeHeight;
  final double sidebarWidth;
  final double sidebarItemHorizontalPadding;
  final double sidebarItemVerticalPadding;
  final double desktopScrollbarGutter;
  final double desktopScrollbarThickness;
  final double borderWidth;
  final double selectedBorderWidth;
  final double chartBarStrokeWidth;
  final double inputWidth;
  final double bottomItemWidth;
  final double bottomBarMaxWidth;
  final double progressTrackWidth;
  final double progressTrackHeight;
  final double transactionRowWidth;
  final double authCardWidth;
  final double budgetCardWidth;
  final double dialogWidth;
  final double menuItemWidth;
  final double userProfileWidth;
  final double chartBarWidth;
  final double chartDesktopWidth;
  final double chartMobileWidth;
  final double textAreaMinHeight;
  final double chartPlotHeight;
  final double chartDonutDiameter;
  final double chartDonutRingWidth;
  final double chartGroupedBarWidth;

  // Figma has no breakpoint. At 840 logical pixels there is room for the
  // wider sidebar and at least 500 pixels for responsive desktop content.
  static const double desktopSidebarBreakpoint = 840;
  static const double compactNavigationWidth = 380;

  LedgerLayout lerp(LedgerLayout other, double t) => LedgerLayout(
    iconSmall: lerpDouble(iconSmall, other.iconSmall, t)!,
    iconMedium: lerpDouble(iconMedium, other.iconMedium, t)!,
    iconLarge: lerpDouble(iconLarge, other.iconLarge, t)!,
    buttonMediumHeight: lerpDouble(
      buttonMediumHeight,
      other.buttonMediumHeight,
      t,
    )!,
    bottomItemHeight: lerpDouble(bottomItemHeight, other.bottomItemHeight, t)!,
    bottomBarHeight: lerpDouble(bottomBarHeight, other.bottomBarHeight, t)!,
    mobilePagePadding: lerpDouble(
      mobilePagePadding,
      other.mobilePagePadding,
      t,
    )!,
    desktopPagePadding: lerpDouble(
      desktopPagePadding,
      other.desktopPagePadding,
      t,
    )!,
    buttonSmallHeight: lerpDouble(
      buttonSmallHeight,
      other.buttonSmallHeight,
      t,
    )!,
    buttonLargeHeight: lerpDouble(
      buttonLargeHeight,
      other.buttonLargeHeight,
      t,
    )!,
    inputSmallHeight: lerpDouble(inputSmallHeight, other.inputSmallHeight, t)!,
    inputMediumHeight: lerpDouble(
      inputMediumHeight,
      other.inputMediumHeight,
      t,
    )!,
    inputLargeHeight: lerpDouble(inputLargeHeight, other.inputLargeHeight, t)!,
    sidebarWidth: lerpDouble(sidebarWidth, other.sidebarWidth, t)!,
    sidebarItemHorizontalPadding: lerpDouble(
      sidebarItemHorizontalPadding,
      other.sidebarItemHorizontalPadding,
      t,
    )!,
    sidebarItemVerticalPadding: lerpDouble(
      sidebarItemVerticalPadding,
      other.sidebarItemVerticalPadding,
      t,
    )!,
    desktopScrollbarGutter: lerpDouble(
      desktopScrollbarGutter,
      other.desktopScrollbarGutter,
      t,
    )!,
    desktopScrollbarThickness: lerpDouble(
      desktopScrollbarThickness,
      other.desktopScrollbarThickness,
      t,
    )!,
    borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
    selectedBorderWidth: lerpDouble(
      selectedBorderWidth,
      other.selectedBorderWidth,
      t,
    )!,
    chartBarStrokeWidth: lerpDouble(
      chartBarStrokeWidth,
      other.chartBarStrokeWidth,
      t,
    )!,
    inputWidth: lerpDouble(inputWidth, other.inputWidth, t)!,
    bottomItemWidth: lerpDouble(bottomItemWidth, other.bottomItemWidth, t)!,
    bottomBarMaxWidth: lerpDouble(
      bottomBarMaxWidth,
      other.bottomBarMaxWidth,
      t,
    )!,
    progressTrackWidth: lerpDouble(
      progressTrackWidth,
      other.progressTrackWidth,
      t,
    )!,
    progressTrackHeight: lerpDouble(
      progressTrackHeight,
      other.progressTrackHeight,
      t,
    )!,
    transactionRowWidth: lerpDouble(
      transactionRowWidth,
      other.transactionRowWidth,
      t,
    )!,
    authCardWidth: lerpDouble(authCardWidth, other.authCardWidth, t)!,
    budgetCardWidth: lerpDouble(budgetCardWidth, other.budgetCardWidth, t)!,
    dialogWidth: lerpDouble(dialogWidth, other.dialogWidth, t)!,
    menuItemWidth: lerpDouble(menuItemWidth, other.menuItemWidth, t)!,
    userProfileWidth: lerpDouble(userProfileWidth, other.userProfileWidth, t)!,
    chartBarWidth: lerpDouble(chartBarWidth, other.chartBarWidth, t)!,
    chartDesktopWidth: lerpDouble(
      chartDesktopWidth,
      other.chartDesktopWidth,
      t,
    )!,
    chartMobileWidth: lerpDouble(chartMobileWidth, other.chartMobileWidth, t)!,
    textAreaMinHeight: lerpDouble(
      textAreaMinHeight,
      other.textAreaMinHeight,
      t,
    )!,
    chartPlotHeight: lerpDouble(chartPlotHeight, other.chartPlotHeight, t)!,
    chartDonutDiameter: lerpDouble(
      chartDonutDiameter,
      other.chartDonutDiameter,
      t,
    )!,
    chartDonutRingWidth: lerpDouble(
      chartDonutRingWidth,
      other.chartDonutRingWidth,
      t,
    )!,
    chartGroupedBarWidth: lerpDouble(
      chartGroupedBarWidth,
      other.chartGroupedBarWidth,
      t,
    )!,
  );
}
