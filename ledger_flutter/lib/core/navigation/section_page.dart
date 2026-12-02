import 'package:ledger/core/navigation/application_shell.dart';
import 'package:ledger/core/navigation/ledger_scroll_page.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:material_ui/material_ui.dart';

/// Header and scrolling for the temporary section presentations. The shell
/// gives real feature screens a bounded viewport to manage their own content.
class LedgerSectionPage extends StatelessWidget {
  const LedgerSectionPage({
    required this.title,
    this.subtitle,
    this.onBack,
    this.mobileLeading,
    this.body,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? mobileLeading;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    final wide = LedgerShellLayout.isWide(context);
    final theme = context.ledgerTheme;
    final header = LedgerPageHeader(
      title: title,
      subtitle: subtitle,
      onBack: onBack,
      leading: wide ? null : mobileLeading,
      compact: !wide,
    );
    return LedgerScrollPage(
      mobileHeader: wide ? null : header,
      padding: wide
          ? EdgeInsets.only(
              top: theme.spacing.small,
              bottom: theme.spacing.xLarge,
            )
          : EdgeInsets.zero,
      slivers: [
        if (wide) SliverToBoxAdapter(child: header),
        if (body case final content?)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                wide ? 0 : theme.layout.mobilePagePadding,
                theme.spacing.small,
                wide ? 0 : theme.layout.mobilePagePadding,
                theme.spacing.medium,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: content,
              ),
            ),
          ),
      ],
    );
  }
}
