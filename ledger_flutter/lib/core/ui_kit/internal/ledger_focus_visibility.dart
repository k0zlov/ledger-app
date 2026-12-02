import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Tracks keyboard traversal separately from focus ownership.
class LedgerFocusVisibility extends StatefulWidget {
  const LedgerFocusVisibility({required this.child, super.key});

  final Widget child;

  static bool of(BuildContext context) =>
      (context
              .dependOnInheritedWidgetOfExactType<_KeyboardFocus>()
              ?.notifier
              ?.value ??
          false) &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  State<LedgerFocusVisibility> createState() => _LedgerFocusVisibilityState();
}

class _LedgerFocusVisibilityState extends State<LedgerFocusVisibility> {
  final ValueNotifier<bool> _keyboard = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(_handleKey);
  }

  KeyEventResult _handleKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        switch (event.logicalKey) {
          LogicalKeyboardKey.tab ||
          LogicalKeyboardKey.arrowUp ||
          LogicalKeyboardKey.arrowDown ||
          LogicalKeyboardKey.arrowLeft ||
          LogicalKeyboardKey.arrowRight => true,
          _ => false,
        }) {
      _keyboard.value = true;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_handleKey);
    _keyboard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _KeyboardFocus(
    notifier: _keyboard,
    child: Listener(
      onPointerDown: (_) => _keyboard.value = false,
      child: widget.child,
    ),
  );
}

class _KeyboardFocus extends InheritedNotifier<ValueNotifier<bool>> {
  const _KeyboardFocus({required super.notifier, required super.child});
}
