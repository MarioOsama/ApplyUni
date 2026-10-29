import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// A new password and its confirmation (A.8, A.15): the password with
/// spec 003's rule checklist under it, then the confirmation with
/// "Passwords match" once both agree (US3 scenarios 1 and 2).
///
/// Both fields offer the platform's new-password autofill; the caller puts
/// them in an `AutofillGroup`. "Next" on the first moves to the second,
/// and "done" on the second calls [onSubmit].
class NewPasswordFields extends StatelessWidget {
  /// Creates the two fields.
  const NewPasswordFields({
    required this.password,
    required this.passwordsMatch,
    required this.passwordController,
    required this.confirmationController,
    required this.passwordFocus,
    required this.confirmationFocus,
    required this.onPasswordChanged,
    required this.onConfirmationChanged,
    required this.onSubmit,
    this.confirmationLabel,
    this.passwordError,
    this.confirmationError,
    this.passwordKey,
    this.confirmationKey,
    super.key,
  });

  /// The new password, for the checklist.
  final NewPasswordInput password;

  /// Whether the confirmation is typed and equals the password.
  final bool passwordsMatch;

  /// The new password's text.
  final TextEditingController passwordController;

  /// The confirmation's text.
  final TextEditingController confirmationController;

  /// The new password's focus.
  final FocusNode passwordFocus;

  /// The confirmation's focus.
  final FocusNode confirmationFocus;

  /// Called with the new password as typed.
  final ValueChanged<String> onPasswordChanged;

  /// Called with the confirmation as typed.
  final ValueChanged<String> onConfirmationChanged;

  /// Sends the form, from the keyboard's "done".
  final VoidCallback onSubmit;

  /// The confirmation's label: "Confirm password" (A.8) by default, or
  /// "Confirm new password" (A.15).
  final String? confirmationLabel;

  /// The message under the new password, or null.
  final String? passwordError;

  /// The message under the confirmation, or null.
  final String? confirmationError;

  /// The whole new-password field, label included, for scrolling it into
  /// view.
  final Key? passwordKey;

  /// The whole confirmation field, label included.
  final Key? confirmationKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            AppPasswordField(
              key: passwordKey,
              label: l10n.newPasswordLabel,
              controller: passwordController,
              focusNode: passwordFocus,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              errorText: passwordError,
              onChanged: onPasswordChanged,
              onSubmitted: (_) => confirmationFocus.requestFocus(),
            ),
            // Shown from the moment the password is entered, as on Create
            // account, so the fields keep room above the keyboard before.
            ListenableBuilder(
              listenable: passwordFocus,
              builder: (context, _) {
                final entering =
                    passwordFocus.hasFocus ||
                    password.value.isNotEmpty ||
                    passwordError != null;
                if (!entering) return const SizedBox.shrink();
                return AppChecklist(
                  items: [
                    for (final rule in PasswordRule.values)
                      AppChecklistItem(
                        label: ruleLabel(rule, l10n),
                        met: password.meets(rule),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            AppPasswordField(
              key: confirmationKey,
              label: confirmationLabel ?? l10n.confirmPasswordLabel,
              controller: confirmationController,
              focusNode: confirmationFocus,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              errorText: confirmationError,
              onChanged: onConfirmationChanged,
              onSubmitted: (_) => onSubmit(),
            ),
            // The frame's green line; one ticked point, read as such.
            if (passwordsMatch)
              AppChecklist(
                items: [
                  AppChecklistItem(label: l10n.passwordsMatch, met: true),
                ],
              ),
          ],
        ),
      ],
    );
  }

  /// The message for a new password's [error], or null.
  static String? passwordMessage(
    NewPasswordInputError? error,
    AppLocalizations l10n,
  ) => switch (error) {
    null => null,
    NewPasswordInputError.tooShort => l10n.errorPasswordTooShort,
    NewPasswordInputError.weak => l10n.errorPasswordWeak,
    NewPasswordInputError.tooLong => l10n.errorPasswordTooLong,
  };

  /// The message for a confirmation's [error], or null.
  static String? confirmationMessage(
    ConfirmedPasswordInputError? error,
    AppLocalizations l10n,
  ) => switch (error) {
    null => null,
    ConfirmedPasswordInputError.empty => l10n.errorConfirmEmpty,
    ConfirmedPasswordInputError.mismatch => l10n.errorPasswordsDontMatch,
  };

  /// The checklist's text for [rule].
  static String ruleLabel(PasswordRule rule, AppLocalizations l10n) =>
      switch (rule) {
        PasswordRule.length => l10n.passwordRuleLength,
        PasswordRule.upperCase => l10n.passwordRuleUpperCase,
        PasswordRule.lowerCase => l10n.passwordRuleLowerCase,
        PasswordRule.digit => l10n.passwordRuleDigit,
        PasswordRule.symbol => l10n.passwordRuleSymbol,
      };
}
