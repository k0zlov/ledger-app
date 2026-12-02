import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_menu.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LedgerRecordMenu extends StatelessWidget {
  const LedgerRecordMenu({
    required this.tooltip,
    required this.items,
    this.enabled = true,
    super.key,
  });

  final String tooltip;
  final List<LedgerMenuItem> items;
  final bool enabled;

  @override
  Widget build(BuildContext context) => LedgerDropdownMenu(
    items: items,
    builder: (_, controller, _) => LedgerIconButton(
      icon: LedgerIcons.more,
      tooltip: tooltip,
      size: LedgerButtonSize.small,
      onPressed: enabled
          ? () => controller.isOpen ? controller.close() : controller.open()
          : null,
    ),
  );
}

Future<bool> confirmRecordArchive(
  BuildContext context, {
  required String title,
  required String name,
  required String explanation,
}) async =>
    await LedgerDialog.show<bool>(
      context,
      builder: (dialogContext) => LedgerDialog(
        title: title,
        description: context.l10n.archiveDetails(name, explanation),
        primaryLabel: context.l10n.archive,
        secondaryLabel: context.l10n.cancel,
        onPrimaryPressed: () => Navigator.of(dialogContext).pop(true),
      ),
    ) ??
    false;

Future<void> showRecordActionError(
  BuildContext context, {
  required String title,
  required String description,
}) => LedgerDialog.show<void>(
  context,
  builder: (_) => LedgerDialog(
    title: title,
    description: description,
    secondaryLabel: context.l10n.close,
  ),
);

class LedgerManagementHeading extends StatelessWidget {
  const LedgerManagementHeading({
    required this.title,
    required this.desktop,
    this.action,
    super.key,
  });

  final String title;
  final bool desktop;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return Row(
      spacing: theme.spacing.xSmall,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style:
                  (desktop
                          ? theme.typography.headingH4
                          : theme.typography.headingH6)
                      .copyWith(color: theme.colors.textPrimary),
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}
