import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Uses the Scrollable's own controller and keeps its content out of the track.
final class LedgerDesktopScrollBehavior extends MaterialScrollBehavior {
  const LedgerDesktopScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final controller = details.controller;
    if (axisDirectionToAxis(details.direction) != Axis.vertical ||
        controller == null) {
      return child;
    }
    final theme = context.ledgerTheme;
    return Scrollbar(
      controller: controller,
      interactive: true,
      thickness: theme.layout.desktopScrollbarThickness,
      radius: Radius.circular(theme.radius.pill),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          end: theme.layout.desktopScrollbarGutter,
        ),
        child: child,
      ),
    );
  }
}
