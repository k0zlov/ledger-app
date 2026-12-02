import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Closes anchored menus across route changes, including retained branches.
class LedgerMenuLifecycle extends StatefulWidget {
  const LedgerMenuLifecycle({
    required this.builder,
    this.controller,
    this.onNavigate,
    super.key,
  });

  final Widget Function(MenuController) builder;
  final MenuController? controller;
  final VoidCallback? onNavigate;

  @override
  State<LedgerMenuLifecycle> createState() => _LedgerMenuLifecycleState();
}

class _LedgerMenuLifecycleState extends State<LedgerMenuLifecycle> {
  final _controller = MenuController();
  GoRouterDelegate? _routes;

  MenuController get _menu => widget.controller ?? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routes = GoRouter.maybeOf(context)?.routerDelegate;
    if (identical(routes, _routes)) return;
    _routes?.removeListener(_dismiss);
    _routes = routes?..addListener(_dismiss);
  }

  void _dismiss() {
    if (!_menu.isOpen) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    } else {
      _close();
    }
  }

  void _close() {
    if (!_menu.isOpen) return;
    (widget.onNavigate ?? _menu.close)();
  }

  @override
  void dispose() {
    _routes?.removeListener(_dismiss);
    // MenuAnchor and RawMenuAnchor release their overlay portals on disposal.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_menu);
}
