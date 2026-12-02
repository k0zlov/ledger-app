import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/internal/ledger_focus_visibility.dart';
import 'package:material_ui/material_ui.dart';

/// Shared interaction for token-styled controls with custom geometry.
class LedgerInteractive extends StatefulWidget {
  const LedgerInteractive({
    required this.builder,
    required this.onPressed,
    this.focusNode,
    this.borderRadius,
    super.key,
  });

  final Widget Function(BuildContext, Set<WidgetState>) builder;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final BorderRadius? borderRadius;

  @override
  State<LedgerInteractive> createState() => _LedgerInteractiveState();
}

class _LedgerInteractiveState extends State<LedgerInteractive> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: widget.onPressed,
      canRequestFocus: widget.onPressed != null,
      focusNode: widget.focusNode,
      borderRadius: widget.borderRadius,
      statesController: _states,
      mouseCursor: widget.onPressed == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      highlightColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      child: ValueListenableBuilder(
        valueListenable: _states,
        builder: (context, states, _) => widget.builder(
          context,
          states.contains(WidgetState.focused) &&
                  !LedgerFocusVisibility.of(context)
              ? ({...states}..remove(WidgetState.focused))
              : states,
        ),
      ),
    ),
  );
}

Duration ledgerAnimationDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : context.ledgerTheme.motion.themeDuration;
