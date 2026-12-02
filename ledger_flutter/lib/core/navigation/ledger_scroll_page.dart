import 'dart:ui' show ImageFilter;

import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps page chrome independent of the scrollable content's geometry.
class LedgerScrollPage extends StatefulWidget {
  const LedgerScrollPage({
    required this.slivers,
    required this.padding,
    this.scrollKey,
    this.controller,
    this.mobileHeader,
    this.onRefresh,
    this.refreshLabel,
    super.key,
  });

  final List<Widget> slivers;
  final EdgeInsets padding;
  final Key? scrollKey;
  final ScrollController? controller;
  final Widget? mobileHeader;
  final Future<void> Function()? onRefresh;
  final String? refreshLabel;

  @override
  State<LedgerScrollPage> createState() => _LedgerScrollPageState();
}

class _LedgerScrollPageState extends State<LedgerScrollPage> {
  bool _pullRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _pullRefreshing = true);
    try {
      await widget.onRefresh!();
    } finally {
      if (mounted) setState(() => _pullRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final header = widget.mobileHeader;
    final refreshLabel = widget.refreshLabel;
    final progress = refreshLabel == null || _pullRefreshing
        ? null
        : LinearProgressIndicator(semanticsLabel: refreshLabel);
    final scroll = CustomScrollView(
      key: widget.scrollKey,
      controller: widget.controller,
      primary: false,
      physics: widget.onRefresh == null
          ? null
          : const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (header != null)
          PinnedHeaderSliver(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: theme.elevation.navigationGlassBlur / 4,
                  sigmaY: theme.elevation.navigationGlassBlur / 4,
                ),
                child: ColoredBox(
                  color: theme.colors.background.withValues(alpha: 0.90),
                  child: Stack(
                    children: [
                      header,
                      if (progress != null)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: IgnorePointer(child: progress),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        SliverPadding(
          key: const ValueKey('ledger-scroll-content'),
          padding: widget.padding.copyWith(
            bottom:
                widget.padding.bottom +
                LedgerShellLayout.bottomContentInset(context),
          ),
          sliver: SliverMainAxisGroup(slivers: widget.slivers),
        ),
      ],
    );
    final content = widget.onRefresh == null
        ? scroll
        : RefreshIndicator.adaptive(
            edgeOffset: header == null ? 0 : theme.layout.buttonLargeHeight,
            onRefresh: _refresh,
            child: scroll,
          );
    return Stack(
      fit: StackFit.expand,
      children: [
        content,
        if (header == null && progress != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(child: progress),
          ),
      ],
    );
  }
}
