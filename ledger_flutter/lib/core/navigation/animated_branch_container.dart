import 'package:flutter/widgets.dart';
import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/theme/ledger_theme.dart';

/// Presents GoRouter's branch Navigators without replacing their stacks.
class AnimatedBranchContainer extends StatefulWidget {
  const AnimatedBranchContainer({
    required this.index,
    required this.branches,
    super.key,
  });

  final int index;
  final List<Widget> branches;

  @override
  State<AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  ({int from, int to, double direction})? _push;
  bool _animate = false;
  TextDirection _direction = TextDirection.ltr;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _direction = Directionality.of(context);
    _animate =
        !LedgerShellLayout.isWide(context) &&
        !MediaQuery.disableAnimationsOf(context);
    if (!_animate && _controller.isAnimating) _controller.value = 1;
  }

  @override
  void didUpdateWidget(covariant AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index || !_animate) return;
    final next = widget.index;
    final push = _push;
    if (_controller.isAnimating && push != null) {
      if (next == push.from) {
        _controller.reverse();
        return;
      }
      if (next == push.to) {
        _controller.forward();
        return;
      }
    }
    final forward = next > oldWidget.index;
    // A third destination starts a new push from the last selected page.
    _push = (
      from: oldWidget.index,
      to: next,
      direction: forward == (_direction == TextDirection.ltr) ? 1 : -1,
    );
    _controller
      ..duration = context.ledgerTheme.motion.branchDuration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.index;
    final theme = context.ledgerTheme;
    final curve = theme.motion.branchCurve;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final push = _animate && _controller.isAnimating ? _push : null;
          final width = constraints.maxWidth;
          // Round the shared displacement once so both clips meet at the seam.
          final travel = push == null
              ? 0.0
              : ((width * curve.transform(_controller.value) * pixelRatio)
                            .round() /
                        pixelRatio)
                    .clamp(0.0, width);
          final outgoing = push == null ? 0.0 : -push.direction * travel;
          final incoming = push == null
              ? 0.0
              : outgoing + push.direction * width;
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                for (final (index, branch) in widget.branches.indexed)
                  Positioned(
                    key: ValueKey(index),
                    left: index == push?.from ? outgoing : incoming,
                    top: 0,
                    width: width,
                    height: constraints.maxHeight,
                    child: Offstage(
                      offstage: push == null
                          ? index != active
                          : index != push.from && index != push.to,
                      child: TickerMode(
                        enabled: index == active,
                        child: ExcludeFocus(
                          excluding: index != active,
                          child: ExcludeSemantics(
                            excluding: index != active,
                            child: IgnorePointer(
                              ignoring: index != active,
                              child: ClipRect(
                                // Backdrop filters inside a moving page must
                                // sample that page's paint, including its
                                // background, inside the translated clip.
                                clipBehavior: push != null
                                    ? Clip.antiAliasWithSaveLayer
                                    : Clip.hardEdge,
                                child: RepaintBoundary(
                                  child: ColoredBox(
                                    color: theme.colors.background,
                                    child: branch,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
