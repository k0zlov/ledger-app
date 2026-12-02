import 'dart:ui' show ImageFilter;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/core/navigation/animated_branch_container.dart';
import 'package:ledger/core/theme/app_theme.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('push frames meet at one opaque seam in both directions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    const viewport = ValueKey('branch-viewport');
    const first = ValueKey('first-surface');
    const second = ValueKey('second-surface');
    const third = ValueKey('third-surface');
    const width = 160.0;
    const red = Color(0xFFFF0000);
    const blue = Color(0xFF0000FF);
    const green = Color(0xFF00FF00);
    final background = LedgerTheme.light.colors.background;
    final branches = [
      const ColoredBox(key: first, color: red),
      Stack(
        key: second,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 24,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: ColoredBox(color: background.withValues(alpha: 0.9)),
              ),
            ),
          ),
          const Positioned(
            left: -32,
            top: 28,
            width: 64,
            height: 20,
            child: ColoredBox(color: blue),
          ),
        ],
      ),
      const ColoredBox(key: third, color: green),
    ];
    Future<void> mount(int index) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Center(
          child: SizedBox(
            width: width,
            height: 80,
            child: RepaintBoundary(
              key: viewport,
              child: AnimatedBranchContainer(index: index, branches: branches),
            ),
          ),
        ),
      ),
    );

    final viewportFinder = find.byKey(viewport);
    final motion = LedgerTheme.light.motion;
    final halfway = motion.branchDuration ~/ 2;
    final halfTravel = (width * motion.branchCurve.transform(0.5)).round();

    double leftOf(ValueKey<String> key) =>
        tester.getTopLeft(find.byKey(key)).dx -
        tester.getTopLeft(viewportFinder).dx;

    int seamBetween(
      ValueKey<String> left,
      ValueKey<String> right,
      num expected,
    ) {
      for (final key in [left, right]) {
        expect(tester.getSize(find.byKey(key)), const Size(width, 80));
      }
      final seam = leftOf(right);
      expect(leftOf(left) + width, closeTo(seam, 0.001));
      expect(seam, expected);
      return seam.round();
    }

    Future<List<Color>> pixels(List<(int, int)> points) async {
      final colors = await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          viewportFinder,
        );
        final image = await boundary.toImage();
        try {
          final data = (await image.toByteData())!;
          return [
            for (final (x, y) in points)
              Color(
                (data.getUint8((y * image.width + x) * 4 + 3) << 24) |
                    (data.getUint32((y * image.width + x) * 4) >> 8),
              ),
          ];
        } finally {
          image.dispose();
        }
      });
      return colors!;
    }

    Future<void> checkFirstSeam(num expected) async {
      final seam = seamBetween(first, second, expected);
      expect(await pixels([(seam - 1, 36), (seam, 36), (seam, 12)]), [
        red,
        blue,
        background,
      ]);
      expect(find.byKey(third), findsNothing);
    }

    await mount(0);
    await mount(1);
    expect(leftOf(first), 0);
    expect(leftOf(second), width);
    await tester.pump(halfway);
    await checkFirstSeam(width - halfTravel);
    await tester.pumpAndSettle();

    await mount(0);
    expect(leftOf(first), -width);
    expect(leftOf(second), 0);
    await tester.pump(halfway);
    await checkFirstSeam(halfTravel);

    // Reversing the same pair keeps the seam at its current position.
    final beforeReverse = leftOf(second);
    await mount(1);
    expect(leftOf(second), beforeReverse);

    // A third destination uses only the previous target and the new one.
    await mount(2);
    await tester.pump(halfway);
    final seam = seamBetween(second, third, width - halfTravel);
    expect(find.byKey(first), findsNothing);
    expect(find.byKey(first, skipOffstage: false), findsOneWidget);
    expect(await pixels([(seam - 1, 36), (seam, 36)]), [background, green]);

    await tester.pumpAndSettle();
    expect(find.byKey(second), findsNothing);
  });
}
