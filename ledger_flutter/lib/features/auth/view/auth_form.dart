import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/icons/ledger_icons.dart';
import 'package:ledger/core/ui_kit/inputs/ledger_fields.dart';
import 'package:ledger/features/auth/view/auth_form_cubits.dart';
import 'package:ledger/features/auth/view/auth_layout.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({
    required this.desktop,
    required this.heading,
    required this.fields,
    required this.state,
    required this.action,
    required this.onSubmit,
    required this.footer,
    this.notice,
    this.options,
    this.newPassword = false,
    super.key,
  });

  final bool desktop;
  final AuthHeading heading;
  final List<AuthField> fields;
  final AuthFormState state;
  final String action;
  final ValueChanged<Map<AuthField, String>> onSubmit;
  final Widget footer;
  final Widget? notice;
  final Widget? options;
  final bool newPassword;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _controllers = <AuthField, TextEditingController>{};
  final _focus = <AuthField, FocusNode>{};
  final _visible = <AuthField>{};

  @override
  void initState() {
    super.initState();
    for (final field in widget.fields) {
      _controllers[field] = TextEditingController();
      _focus[field] = FocusNode();
    }
  }

  @override
  void didUpdateWidget(covariant AuthForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final errors = widget.state.errors;
    if (errors.isNotEmpty && !identical(errors, oldWidget.state.errors)) {
      for (final field in widget.fields) {
        if (errors.containsKey(field)) {
          _focus[field]?.requestFocus();
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (widget.state.loading) return;
    FocusScope.of(context).unfocus();
    widget.onSubmit(
      _controllers.map((field, controller) => MapEntry(field, controller.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.xLarge,
        children: [
          widget.heading,
          if (widget.notice case final Widget notice) notice,
          if (widget.state.failure case final failure?)
            AuthNotice(context.failureMessage(failure), error: true),
          if (widget.fields.isNotEmpty || widget.options != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: widget.desktop
                  ? theme.spacing.xLarge
                  : theme.spacing.small,
              children: [
                if (widget.fields.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: widget.desktop
                        ? theme.spacing.medium
                        : theme.spacing.small,
                    children: List.generate(widget.fields.length, _buildField),
                  ),
                ?widget.options,
              ],
            ),
          LedgerButton(
            label: widget.action,
            onPressed: widget.state.loading ? null : _submit,
            loading: widget.state.loading,
          ),
          widget.footer,
        ],
      ),
    );
  }

  Widget _buildField(int index) {
    final field = widget.fields[index];
    final secret =
        field == AuthField.password || field == AuthField.confirmation;
    final hidden = secret && !_visible.contains(field);
    final theme = context.ledgerTheme;
    final last = index == widget.fields.length - 1;
    final (label, placeholder, keyboard, autofill) = switch (field) {
      AuthField.name => (
        context.l10n.fullName,
        context.l10n.enterYourFullName,
        TextInputType.name,
        AutofillHints.name,
      ),
      AuthField.email => (
        context.l10n.emailAddress,
        context.l10n.enterYourEmailAddress,
        TextInputType.emailAddress,
        AutofillHints.email,
      ),
      AuthField.password => (
        widget.newPassword && !widget.fields.contains(AuthField.name)
            ? context.l10n.newPassword
            : context.l10n.password,
        context.l10n.enterYourPasswordHint,
        TextInputType.visiblePassword,
        widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
      ),
      AuthField.confirmation => (
        context.l10n.confirmPassword,
        context.l10n.confirmYourPassword,
        TextInputType.visiblePassword,
        AutofillHints.newPassword,
      ),
      AuthField.code => (
        context.l10n.verificationCode,
        context.l10n.enterYourVerificationCode,
        TextInputType.text,
        AutofillHints.oneTimeCode,
      ),
    };
    return LedgerTextField(
      controller: _controllers[field],
      focusNode: _focus[field],
      label: label,
      isRequired: true,
      placeholder: placeholder,
      errorText: context.validationMessage(widget.state.errors[field]),
      helperText: widget.newPassword && field == AuthField.password
          ? context.l10n.useAtLeast8Characters
          : null,
      size: widget.desktop ? LedgerInputSize.small : LedgerInputSize.medium,
      enabled: !widget.state.loading,
      keyboardType: keyboard,
      autofillHints: [autofill],
      obscureText: hidden,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onEditingComplete: last
          ? _submit
          : () => _focus[widget.fields[index + 1]]!.requestFocus(),
      trailing: secret
          ? IconButton(
              tooltip: hidden
                  ? context.l10n.showPassword
                  : context.l10n.hidePassword,
              onPressed: widget.state.loading
                  ? null
                  : () => setState(() {
                      if (hidden) {
                        _visible.add(field);
                      } else {
                        _visible.remove(field);
                      }
                    }),
              style: IconButton.styleFrom(
                foregroundColor: theme.colors.textSecondary,
                iconSize: theme.layout.iconMedium,
                padding: EdgeInsets.zero,
                minimumSize: Size.square(theme.layout.iconLarge),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(
                hidden ? LedgerIcons.visibility : LedgerIcons.visibilityOff,
              ),
            )
          : null,
    );
  }
}
