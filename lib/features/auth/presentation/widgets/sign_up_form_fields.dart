import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The text controllers, focus nodes and keys of Create account's fields,
/// owned by the page's state so they outlive rebuilds.
class SignUpFieldControls {
  /// The controllers, one per typed field.
  final Map<SignUpField, TextEditingController> text = {
    for (final field in SignUpField.values) field: TextEditingController(),
  };

  /// The focus nodes, one per field.
  final Map<SignUpField, FocusNode> focus = {
    for (final field in SignUpField.values)
      field: FocusNode(debugLabel: field.name),
  };

  /// Keys on the whole fields, labels included, for keeping the focused
  /// one in view (the focus nodes' contexts are only the inputs).
  final Map<SignUpField, GlobalKey> keys = {
    for (final field in SignUpField.values) field: GlobalKey(),
  };

  /// Disposes the controllers and focus nodes.
  void dispose() {
    for (final controller in text.values) {
      controller.dispose();
    }
    for (final node in focus.values) {
      node.dispose();
    }
  }
}

/// Create account's fields, in the design's order (A.3): first and last
/// name side by side, email, phone with its country code, password, and
/// the password's checklist.
///
/// Messages show once a field has been left or after a submit (FR-008);
/// a field the server rejected says so in the app's words. The keyboard's
/// "next" moves through the fields, skipping the country code, and "done"
/// on the password submits.
class SignUpFormFields extends StatelessWidget {
  /// Creates the fields for [state].
  const SignUpFormFields({
    required this.state,
    required this.controls,
    required this.onCountryCode,
    required this.onSignIn,
    required this.onSubmit,
    this.enabled = true,
    super.key,
  });

  /// The form's state.
  final SignUpState state;

  /// The fields' controllers, focus nodes and keys.
  final SignUpFieldControls controls;

  /// Opens the country code sheet; null while the list isn't loaded.
  final VoidCallback? onCountryCode;

  /// Opens Sign in, from the "already has an account" message.
  final VoidCallback onSignIn;

  /// Sends the form.
  final VoidCallback onSubmit;

  /// Whether the fields take input; false while a provider sign-in runs
  /// (A.16).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<SignUpCubit>();
    final focus = controls.focus;
    final passwordFocus = focus[SignUpField.password];
    String? rejected(SignUpField field) =>
        state.serverFieldErrors.contains(field)
        ? l10n.errorFieldRejected
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: AppTextField(
                key: controls.keys[SignUpField.firstName],
                label: l10n.signUpFirstNameLabel,
                controller: controls.text[SignUpField.firstName],
                focusNode: focus[SignUpField.firstName],
                enabled: enabled,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.givenName],
                errorText:
                    _nameMessage(state.firstNameError, l10n) ??
                    rejected(SignUpField.firstName),
                onChanged: cubit.firstNameChanged,
              ),
            ),
            Expanded(
              child: AppTextField(
                key: controls.keys[SignUpField.lastName],
                label: l10n.signUpLastNameLabel,
                controller: controls.text[SignUpField.lastName],
                focusNode: focus[SignUpField.lastName],
                enabled: enabled,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.familyName],
                errorText:
                    _nameMessage(state.lastNameError, l10n) ??
                    rejected(SignUpField.lastName),
                onChanged: cubit.lastNameChanged,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              key: controls.keys[SignUpField.email],
              label: l10n.authEmailLabel,
              hint: l10n.authEmailHint,
              controller: controls.text[SignUpField.email],
              focusNode: focus[SignUpField.email],
              enabled: enabled,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              errorText:
                  _emailMessage(state.emailError, l10n) ??
                  (state.emailTaken ? l10n.signUpEmailTaken : null) ??
                  rejected(SignUpField.email),
              onChanged: cubit.emailChanged,
              // "Next" would land on the country code box, which takes no
              // typing; go on to the number.
              onSubmitted: (_) => focus[SignUpField.phone]?.requestFocus(),
            ),
            if (state.emailTaken)
              AppTextLink(label: l10n.signUpEmailTakenAction, onTap: onSignIn),
          ],
        ),
        AppPhoneField(
          key: controls.keys[SignUpField.phone],
          label: l10n.signUpPhoneLabel,
          hint: l10n.signUpPhoneHint,
          countryCode: state.country.dialCodeLabel,
          onCountryCodeTap: onCountryCode,
          controller: controls.text[SignUpField.phone],
          focusNode: focus[SignUpField.phone],
          enabled: enabled,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          errorText:
              _phoneMessage(state.phoneError, l10n) ??
              rejected(SignUpField.phone),
          onChanged: cubit.phoneChanged,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            AppPasswordField(
              key: controls.keys[SignUpField.password],
              label: l10n.authPasswordLabel,
              controller: controls.text[SignUpField.password],
              focusNode: passwordFocus,
              enabled: enabled,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              errorText:
                  _passwordMessage(state.passwordError, l10n) ??
                  rejected(SignUpField.password),
              onChanged: cubit.passwordChanged,
              onSubmitted: (_) => onSubmit(),
            ),
            // Ticks each of the server's rules as the password is entered;
            // it replaces the design's "At least 6 characters" helper
            // (A.14). Shown only from then on, so the fields above keep
            // room for the button when the keyboard is up.
            ListenableBuilder(
              listenable: Listenable.merge([passwordFocus]),
              builder: (context, _) {
                final entering =
                    (passwordFocus?.hasFocus ?? false) ||
                    state.password.value.isNotEmpty ||
                    state.passwordError != null;
                if (!entering) return const SizedBox.shrink();
                return AppChecklist(
                  items: [
                    for (final rule in PasswordRule.values)
                      AppChecklistItem(
                        label: _ruleLabel(rule, l10n),
                        met: state.password.meets(rule),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  static String? _nameMessage(NameInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        NameInputError.empty => l10n.errorNameEmpty,
        NameInputError.tooLong => l10n.errorNameTooLong,
      };

  static String? _emailMessage(EmailInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        EmailInputError.empty => l10n.errorEmailEmpty,
        EmailInputError.invalid => l10n.errorEmailInvalid,
        EmailInputError.tooLong => l10n.errorEmailTooLong,
      };

  static String? _phoneMessage(PhoneInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        PhoneInputError.empty => l10n.errorPhoneEmpty,
        PhoneInputError.invalid => l10n.errorPhoneInvalid,
        PhoneInputError.tooLong => l10n.errorPhoneTooLong,
      };

  static String? _passwordMessage(
    NewPasswordInputError? error,
    AppLocalizations l10n,
  ) => switch (error) {
    null => null,
    NewPasswordInputError.tooShort => l10n.errorPasswordTooShort,
    NewPasswordInputError.weak => l10n.errorPasswordWeak,
    NewPasswordInputError.tooLong => l10n.errorPasswordTooLong,
  };

  static String _ruleLabel(PasswordRule rule, AppLocalizations l10n) =>
      switch (rule) {
        PasswordRule.length => l10n.passwordRuleLength,
        PasswordRule.upperCase => l10n.passwordRuleUpperCase,
        PasswordRule.lowerCase => l10n.passwordRuleLowerCase,
        PasswordRule.digit => l10n.passwordRuleDigit,
        PasswordRule.symbol => l10n.passwordRuleSymbol,
      };
}
