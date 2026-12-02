import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:material_ui/material_ui.dart';

enum LedgerDialogIntent { neutral, success, destructive }

class LedgerDialog extends StatelessWidget {
  const LedgerDialog({
    required this.title,
    this.description,
    this.icon,
    this.content,
    this.intent = LedgerDialogIntent.neutral,
    this.primaryLabel,
    this.onPrimaryPressed,
    this.secondaryLabel,
    this.onSecondaryPressed,
    this.showIcon = true,
    this.showClose = true,
    this.onClose,
    this.maxWidth,
    super.key,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final Widget? content;
  final LedgerDialogIntent intent;
  final String? primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;
  final bool showIcon;
  final bool showClose;
  final VoidCallback? onClose;
  final double? maxWidth;

  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
  }) => showDialog<T>(
    context: context,
    barrierColor: context.ledgerTheme.colors.scrim,
    barrierDismissible: dismissible,
    builder: (context) => PopScope<T>(
      canPop: dismissible,
      child: builder(context),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final colors = theme.colors;
    final (background, foreground, defaultIcon) = switch (intent) {
      LedgerDialogIntent.neutral => (
        colors.infoContainer,
        colors.infoOnContainer,
        LedgerIcons.info,
      ),
      LedgerDialogIntent.success => (
        colors.successContainer,
        colors.successOnContainer,
        LedgerIcons.check,
      ),
      LedgerDialogIntent.destructive => (
        colors.errorContainer,
        colors.errorOnContainer,
        LedgerIcons.delete,
      ),
    };
    final radius = BorderRadius.circular(theme.radius.card);
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.all(theme.spacing.medium),
      constraints: BoxConstraints(
        maxWidth: maxWidth ?? theme.layout.dialogWidth,
      ),
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: radius,
          border: Border.all(
            color: colors.border,
            width: theme.layout.borderWidth,
          ),
          boxShadow: theme.elevation.overlayPanelShadows,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            theme.spacing.xLarge + theme.layout.borderWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: theme.spacing.xLarge,
            children: [
              Row(
                spacing: theme.spacing.small,
                children: [
                  if (showIcon)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(
                          theme.radius.medium,
                        ),
                      ),
                      child: SizedBox.square(
                        dimension: theme.layout.buttonSmallHeight,
                        child: Icon(
                          icon ?? defaultIcon,
                          size: theme.layout.iconMedium,
                          color: foreground,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Semantics(
                      container: true,
                      headingLevel: 1,
                      child: Text(
                        title,
                        style: theme.typography.headingH3.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  if (showClose)
                    LedgerIconButton(
                      icon: LedgerIcons.close,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: onClose ?? () => Navigator.of(context).pop(),
                      size: LedgerButtonSize.small,
                      iconSize: theme.layout.iconLarge,
                    ),
                ],
              ),
              if (description case final text?)
                Text(
                  text,
                  style: theme.typography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ?content,
              if (primaryLabel != null || secondaryLabel != null)
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: theme.spacing.small,
                  runSpacing: theme.spacing.xSmall,
                  children: [
                    if (secondaryLabel case final label?)
                      LedgerButton(
                        label: label,
                        onPressed:
                            onSecondaryPressed ??
                            () => Navigator.of(context).pop(),
                        variant: LedgerButtonVariant.secondary,
                      ),
                    if (primaryLabel case final label?)
                      LedgerButton(
                        label: label,
                        onPressed: onPrimaryPressed,
                        variant: intent == LedgerDialogIntent.destructive
                            ? LedgerButtonVariant.destructive
                            : LedgerButtonVariant.primary,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
