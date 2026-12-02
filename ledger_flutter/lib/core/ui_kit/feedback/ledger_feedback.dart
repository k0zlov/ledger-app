import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/internal/ledger_interactive.dart';
import 'package:material_ui/material_ui.dart';

class LedgerEmptyState extends StatelessWidget {
  const LedgerEmptyState({
    required this.title,
    this.description,
    this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return _FeedbackLayout(
      title: title,
      description: description,
      action: action,
      graphic: icon == null
          ? null
          : _FeedbackIcon(
              icon: icon!,
              background: theme.colors.surfaceSecondary,
              foreground: theme.colors.iconSecondary,
            ),
    );
  }
}

class LedgerLoadingState extends StatelessWidget {
  const LedgerLoadingState({this.label, super.key});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return _FeedbackLayout(
      title: label,
      graphic: SizedBox.square(
        dimension: theme.layout.iconLarge,
        child: CircularProgressIndicator(
          color: theme.colors.primary,
          strokeWidth: theme.layout.selectedBorderWidth,
          value: ledgerAnimationDuration(context) == Duration.zero
              ? 0.75
              : null,
          semanticsLabel: label,
        ),
      ),
    );
  }
}

class LedgerErrorState extends StatelessWidget {
  const LedgerErrorState({
    required this.title,
    required this.retryLabel,
    required this.onRetry,
    this.description,
    super.key,
  });

  final String title;
  final String retryLabel;
  final VoidCallback? onRetry;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return _FeedbackLayout(
      title: title,
      description: description,
      graphic: _FeedbackIcon(
        icon: LedgerIcons.warning,
        background: theme.colors.errorContainer,
        foreground: theme.colors.errorOnContainer,
      ),
      action: LedgerButton(label: retryLabel, onPressed: onRetry),
    );
  }
}

class _FeedbackLayout extends StatelessWidget {
  const _FeedbackLayout({
    this.title,
    this.description,
    this.graphic,
    this.action,
  });

  final String? title;
  final String? description;
  final Widget? graphic;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.xLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.medium,
            children: [
              ?graphic,
              if (title case final text?)
                Semantics(
                  header: true,
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: theme.typography.headingH4.copyWith(
                      color: theme.colors.textPrimary,
                    ),
                  ),
                ),
              if (description case final text?)
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: theme.typography.bodySmall.copyWith(
                    color: theme.colors.textSecondary,
                  ),
                ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackIcon extends StatelessWidget {
  const _FeedbackIcon({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Container(
      padding: EdgeInsets.all(theme.spacing.xSmall),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(theme.radius.large),
      ),
      child: Icon(icon, size: theme.layout.iconLarge, color: foreground),
    );
  }
}
