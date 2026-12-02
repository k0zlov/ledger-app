import 'dart:ui' show SemanticsRole;

import 'package:ledger/core/theme/ledger_layout.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:material_ui/material_ui.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({required this.builder, super.key});

  final Widget Function(BuildContext context, bool desktop) builder;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Scaffold(
      body: Semantics(
        role: SemanticsRole.main,
        container: true,
        explicitChildNodes: true,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final desktop =
                  constraints.maxWidth >= LedgerLayout.desktopSidebarBreakpoint;
              final horizontal = desktop
                  ? theme.layout.desktopPagePadding
                  : theme.layout.mobilePagePadding;
              final vertical = desktop
                  ? theme.spacing.xLarge
                  : theme.spacing.xXXLarge;
              final content = builder(context, desktop);
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontal,
                  vertical: vertical,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: (constraints.maxWidth - horizontal * 2).clamp(
                      0.0,
                      double.infinity,
                    ),
                    minHeight: desktop
                        ? (constraints.maxHeight - vertical * 2).clamp(
                            0.0,
                            double.infinity,
                          )
                        : 0,
                  ),
                  child: Align(
                    alignment: desktop ? Alignment.center : Alignment.topLeft,
                    child: SizedBox(
                      width: desktop
                          ? theme.layout.authCardWidth
                          : double.infinity,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: desktop
                            ? CrossAxisAlignment.center
                            : CrossAxisAlignment.stretch,
                        spacing: theme.spacing.xLarge,
                        children: [
                          Text(
                            'Ledger',
                            style: theme.typography.headingH3.copyWith(
                              color: desktop
                                  ? theme.colors.textPrimary
                                  : theme.colors.primary,
                            ),
                          ),
                          Stack(
                            children: [
                              if (desktop)
                                Positioned.fill(
                                  child: DecoratedBox(
                                    key: const Key('auth-card'),
                                    decoration: BoxDecoration(
                                      color: theme.colors.cardBackground,
                                      border: Border.all(
                                        color: theme.colors.cardBorder,
                                        width: theme.layout.borderWidth,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        theme.radius.card,
                                      ),
                                      boxShadow:
                                          theme.elevation.overlayPanelShadows,
                                    ),
                                  ),
                                ),
                              Padding(
                                key: const ValueKey('auth-content'),
                                padding: desktop
                                    ? EdgeInsets.all(theme.spacing.xLarge)
                                    : EdgeInsets.zero,
                                child: content,
                              ),
                            ],
                          ),
                          if (desktop)
                            SizedBox(
                              height:
                                  MediaQuery.textScalerOf(context).scale(
                                    theme.typography.headingH3.fontSize!,
                                  ) *
                                  theme.typography.headingH3.height!,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AuthHeading extends StatelessWidget {
  const AuthHeading({
    required this.title,
    required this.description,
    required this.desktop,
    super.key,
  });

  final String title;
  final String description;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.xSmall,
      children: [
        Semantics(
          container: true,
          headingLevel: 1,
          child: Text(
            title,
            style:
                (desktop
                        ? theme.typography.headingH3
                        : theme.typography.headingH1)
                    .copyWith(color: theme.colors.textPrimary),
          ),
        ),
        Text(
          description,
          style: theme.typography.bodySmall.copyWith(
            color: theme.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class AuthNotice extends StatelessWidget {
  const AuthNotice(this.message, {this.error = false, super.key});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final foreground = error
        ? theme.colors.errorOnContainer
        : theme.colors.infoOnContainer;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: error
              ? theme.colors.errorContainer
              : theme.colors.infoContainer,
          borderRadius: BorderRadius.circular(theme.radius.medium),
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.small),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: theme.spacing.xSmall,
            children: [
              Icon(
                error ? LedgerIcons.warning : LedgerIcons.info,
                color: foreground,
                size: theme.layout.iconMedium,
              ),
              Expanded(
                child: Text(
                  message,
                  style: theme.typography.bodySmall.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthFooter extends StatelessWidget {
  const AuthFooter({
    required this.action,
    required this.onPressed,
    required this.desktop,
    this.prompt,
    super.key,
  });

  final String? prompt;
  final String action;
  final VoidCallback? onPressed;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (prompt != null)
          Text(
            prompt!,
            style:
                (desktop
                        ? theme.typography.captionRegular
                        : theme.typography.bodySmall)
                    .copyWith(
                      color: theme.colors.textSecondary,
                    ),
          ),
        LedgerButton(
          label: action,
          onPressed: onPressed,
          size: desktop ? LedgerButtonSize.small : LedgerButtonSize.medium,
          variant: LedgerButtonVariant.tertiary,
        ),
      ],
    );
  }
}
