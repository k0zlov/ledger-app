import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ledger/core/theme/ledger_theme.dart';
import 'package:ledger/core/ui_kit/buttons/ledger_button.dart';
import 'package:ledger/core/ui_kit/controls/ledger_controls.dart';
import 'package:ledger/features/auth/view/auth_cubit.dart';
import 'package:ledger/features/auth/view/auth_form.dart';
import 'package:ledger/features/auth/view/auth_form_cubits.dart';
import 'package:ledger/features/auth/view/auth_layout.dart';
import 'package:ledger/features/auth/view/auth_state.dart';
import 'package:ledger/l10n/ledger_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AuthBootstrapScreen extends StatelessWidget {
  const AuthBootstrapScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) => AuthLayout(
      builder: (context, desktop) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: context.ledgerTheme.spacing.xLarge,
        children: [
          if (state case AuthUnavailable(:final failure)) ...[
            AuthHeading(
              title: context.l10n.ledgerIsUnavailable,
              description: context.failureMessage(failure),
              desktop: desktop,
            ),
            LedgerButton(
              label: context.l10n.tryAgain,
              onPressed: () => unawaited(context.read<AuthCubit>().retry()),
            ),
          ] else ...[
            AuthHeading(
              title: switch (state) {
                AuthPreparing() => context.l10n.settingUpLedger,
                AuthSigningOut() => context.l10n.signingOut,
                _ => context.l10n.openingLedger,
              },
              description: context.l10n.pleaseWait,
              desktop: desktop,
            ),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    ),
  );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({
    required this.onSignUp,
    required this.onForgotPassword,
    super.key,
  });

  final VoidCallback onSignUp;
  final VoidCallback onForgotPassword;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _remember = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.select<AuthCubit, AuthState>((cubit) => cubit.state);
    final notice = switch (auth) {
      AuthSignedOut(:final notice) => notice,
      _ => null,
    };
    return BlocBuilder<SignInCubit, AuthFormState>(
      builder: (context, state) => AuthLayout(
        builder: (context, desktop) => AuthForm(
          desktop: desktop,
          heading: AuthHeading(
            title: context.l10n.welcomeBack,
            description: desktop
                ? context.l10n.signInToContinueManagingYourFinances
                : context.l10n.signInToManageYourFinances,
            desktop: desktop,
          ),
          fields: const [AuthField.email, AuthField.password],
          state: state,
          notice: notice == null
              ? null
              : AuthNotice(context.failureMessage(notice)),
          options: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: context.ledgerTheme.spacing.small,
            children: [
              LedgerCheckbox(
                label: context.l10n.rememberMe,
                value: _remember,
                onChanged: state.loading
                    ? null
                    : (value) => setState(() => _remember = value ?? false),
              ),
              LedgerButton(
                label: context.l10n.forgotPassword,
                size: desktop
                    ? LedgerButtonSize.small
                    : LedgerButtonSize.medium,
                variant: LedgerButtonVariant.tertiary,
                onPressed: state.loading ? null : widget.onForgotPassword,
              ),
            ],
          ),
          action: state.errors.containsKey(AuthField.password)
              ? context.l10n.tryAgain
              : context.l10n.signIn,
          onSubmit: (values) => unawaited(
            context.read<SignInCubit>().submit(
              email: values[AuthField.email]!,
              password: values[AuthField.password]!,
              remember: _remember,
            ),
          ),
          footer: AuthFooter(
            desktop: desktop,
            prompt: context.l10n.signUpPrompt,
            action: context.l10n.signUp,
            onPressed: state.loading ? null : widget.onSignUp,
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({required this.onSignIn, super.key});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RegistrationCubit, AuthFormState>(
        builder: (context, state) {
          final cubit = context.read<RegistrationCubit>();
          return AuthLayout(
            builder: (context, desktop) {
              final footer = AuthFooter(
                desktop: desktop,
                prompt: state.step == AuthFormStep.form
                    ? context.l10n.signInPrompt
                    : null,
                action: context.l10n.signIn,
                onPressed: state.loading ? null : onSignIn,
              );
              if (state.step != AuthFormStep.form) {
                return _CodeForm(
                  desktop: desktop,
                  description: context
                      .l10n
                      .enterTheVerificationCodeSentToYourEmailAddress,
                  state: state,
                  onVerify: (code) => unawaited(cubit.verify(code)),
                  onResend: () => unawaited(cubit.resend()),
                  footer: footer,
                  verified: cubit.codeVerified,
                );
              }
              return AuthForm(
                key: const ValueKey(AuthFormStep.form),
                desktop: desktop,
                heading: AuthHeading(
                  title: context.l10n.createYourAccount,
                  description: context.l10n.getStartedWithLedger,
                  desktop: desktop,
                ),
                fields: const [
                  AuthField.name,
                  AuthField.email,
                  AuthField.password,
                  AuthField.confirmation,
                ],
                state: state,
                newPassword: true,
                action: context.l10n.createAccount,
                onSubmit: (values) => unawaited(
                  cubit.submit(
                    name: values[AuthField.name]!,
                    email: values[AuthField.email]!,
                    password: values[AuthField.password]!,
                    confirmation: values[AuthField.confirmation]!,
                  ),
                ),
                footer: footer,
              );
            },
          );
        },
      );
}

class RecoveryScreen extends StatelessWidget {
  const RecoveryScreen({required this.onSignIn, super.key});

  final VoidCallback onSignIn;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<RecoveryCubit, AuthFormState>(
    builder: (context, state) {
      final cubit = context.read<RecoveryCubit>();
      final theme = context.ledgerTheme;
      return AuthLayout(
        builder: (context, desktop) {
          final footer = AuthFooter(
            desktop: desktop,
            action: context.l10n.backToSignIn,
            onPressed: state.loading ? null : onSignIn,
          );
          return switch (state.step) {
            AuthFormStep.form => AuthForm(
              key: const ValueKey(AuthFormStep.form),
              desktop: desktop,
              heading: AuthHeading(
                title: context.l10n.resetYourPassword,
                description: context
                    .l10n
                    .enterYourEmailAddressToRequestAPasswordResetCode,
                desktop: desktop,
              ),
              fields: const [AuthField.email],
              state: state,
              action: context.l10n.sendResetCode,
              onSubmit: (values) =>
                  unawaited(cubit.submitEmail(values[AuthField.email]!)),
              footer: footer,
            ),
            AuthFormStep.code => _CodeForm(
              desktop: desktop,
              description:
                  context.l10n.enterTheVerificationCodeToResetYourPassword,
              state: state,
              onVerify: (code) => unawaited(cubit.verify(code)),
              onResend: () => unawaited(cubit.resend()),
              footer: footer,
              notice: AuthNotice(
                context.l10n.recoveryEmailSent,
              ),
            ),
            AuthFormStep.password => AuthForm(
              key: const ValueKey(AuthFormStep.password),
              desktop: desktop,
              heading: AuthHeading(
                title: context.l10n.chooseANewPassword,
                description: context.l10n.enterAndConfirmYourNewLedgerPassword,
                desktop: desktop,
              ),
              fields: const [AuthField.password, AuthField.confirmation],
              state: state,
              newPassword: true,
              action: context.l10n.resetPassword,
              onSubmit: (values) => unawaited(
                cubit.reset(
                  password: values[AuthField.password]!,
                  confirmation: values[AuthField.confirmation]!,
                ),
              ),
              footer: footer,
            ),
            AuthFormStep.complete => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacing.xLarge,
              children: [
                AuthHeading(
                  title: context.l10n.passwordReset,
                  description: context.l10n.youCanNowSignInWithYourNewPassword,
                  desktop: desktop,
                ),
                LedgerButton(label: context.l10n.signIn, onPressed: onSignIn),
              ],
            ),
          };
        },
      );
    },
  );
}

class _CodeForm extends StatelessWidget {
  const _CodeForm({
    required this.desktop,
    required this.description,
    required this.state,
    required this.onVerify,
    required this.onResend,
    required this.footer,
    this.verified = false,
    this.notice,
  });

  final bool desktop;
  final String description;
  final AuthFormState state;
  final ValueChanged<String> onVerify;
  final VoidCallback onResend;
  final Widget footer;
  final bool verified;
  final Widget? notice;

  @override
  Widget build(BuildContext context) => AuthForm(
    key: ValueKey((AuthFormStep.code, verified)),
    desktop: desktop,
    heading: AuthHeading(
      title: verified
          ? context.l10n.completeRegistration
          : context.l10n.checkYourEmail,
      description: verified
          ? context.l10n.yourEmailHasBeenVerified
          : description,
      desktop: desktop,
    ),
    fields: verified ? const [] : const [AuthField.code],
    state: state,
    action: verified
        ? context.l10n.completeRegistration
        : context.l10n.verifyCode,
    onSubmit: (values) => onVerify(values[AuthField.code] ?? ''),
    notice: state.codeSent
        ? AuthNotice(context.l10n.aNewCodeWasRequested)
        : notice,
    options: AuthFooter(
      desktop: desktop,
      action: context.l10n.resendCode,
      onPressed: state.loading ? null : onResend,
    ),
    footer: footer,
  );
}
