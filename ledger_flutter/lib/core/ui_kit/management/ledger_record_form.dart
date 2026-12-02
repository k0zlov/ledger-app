import 'package:ledger/core/theme/ledger_layout.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/feedback/ledger_feedback.dart';
import 'package:ledger/core/ui_kit/navigation/ledger_navigation.dart';
import 'package:ledger/core/ui_kit/overlays/ledger_dialog.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

bool recordFormIsDesktop(BuildContext context) =>
    MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal >=
    LedgerLayout.desktopSidebarBreakpoint;

class LedgerRecordForm extends StatelessWidget {
  const LedgerRecordForm({
    required this.title,
    required this.submitLabel,
    required this.submitting,
    required this.onClose,
    required this.onSubmit,
    required this.content,
    super.key,
  });

  final String title;
  final String submitLabel;
  final bool submitting;
  final VoidCallback onClose;
  final VoidCallback? onSubmit;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final cancel = LedgerButton(
      label: context.l10n.cancel,
      variant: LedgerButtonVariant.secondary,
      onPressed: submitting ? null : onClose,
    );
    final submit = LedgerButton(
      label: submitLabel,
      loading: submitting,
      onPressed: onSubmit,
    );
    return PopScope(
      canPop: !submitting,
      child: recordFormIsDesktop(context)
          ? LedgerDialog(
              title: title,
              maxWidth: 480,
              showIcon: false,
              showClose: !submitting,
              onClose: onClose,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: theme.spacing.medium,
                children: [
                  content,
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: theme.spacing.small,
                    runSpacing: theme.spacing.xSmall,
                    children: [cancel, submit],
                  ),
                ],
              ),
            )
          : Scaffold(
              backgroundColor: theme.colors.background,
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: theme.spacing.small),
                    LedgerPageHeader(
                      title: title,
                      compact: true,
                      onBack: submitting ? null : onClose,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.symmetric(
                          horizontal: theme.layout.mobilePagePadding,
                          vertical: theme.spacing.small,
                        ),
                        child: content,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        theme.layout.mobilePagePadding,
                        theme.spacing.xSmall,
                        theme.layout.mobilePagePadding,
                        theme.spacing.medium,
                      ),
                      child: Row(
                        spacing: theme.spacing.xSmall,
                        children: [
                          cancel,
                          Expanded(child: submit),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

Widget recordFormContent({
  required BuildContext context,
  required bool loading,
  required String? loadError,
  required String? submitError,
  required VoidCallback retry,
  required List<Widget> fields,
}) {
  if (loading) return LedgerLoadingState(label: context.l10n.loadingDetails);
  if (loadError != null) {
    return LedgerErrorState(
      title: context.l10n.couldNotOpenThisRecord,
      description: loadError,
      retryLabel: context.l10n.tryAgain,
      onRetry: retry,
    );
  }
  final theme = context.ledgerTheme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: theme.spacing.small,
    children: [
      if (submitError != null)
        Semantics(
          liveRegion: true,
          child: Text(
            submitError,
            style: theme.typography.bodySmall.copyWith(
              color: theme.colors.error,
            ),
          ),
        ),
      ...fields,
    ],
  );
}
