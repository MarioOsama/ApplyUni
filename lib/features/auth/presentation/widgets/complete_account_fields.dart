import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The text controllers, focus nodes and keys of Complete your account's
/// fields, owned by the page's state so they outlive rebuilds.
class CompleteAccountFieldControls {
  /// The controllers, one per typed field.
  final Map<CompleteAccountField, TextEditingController> text = {
    for (final field in CompleteAccountField.values)
      field: TextEditingController(),
  };

  /// The focus nodes, one per field.
  final Map<CompleteAccountField, FocusNode> focus = {
    for (final field in CompleteAccountField.values)
      field: FocusNode(debugLabel: field.name),
  };

  /// Keys on the whole fields, labels included, for keeping the focused one
  /// in view.
  final Map<CompleteAccountField, GlobalKey> keys = {
    for (final field in CompleteAccountField.values) field: GlobalKey(),
  };

  /// Sets each controller to the value the state holds, where they differ:
  /// the form was filled again from another provider account. A controller
  /// that already matches is left alone, so typing keeps its caret.
  void sync(CompleteAccountState state) {
    void set(CompleteAccountField field, String value) {
      final controller = text[field];
      if (controller != null && controller.text != value) {
        controller.text = value;
      }
    }

    set(CompleteAccountField.firstName, state.firstName.value);
    set(CompleteAccountField.lastName, state.lastName.value);
    set(CompleteAccountField.email, state.email.value);
    set(CompleteAccountField.phone, state.phone.value.digits);
  }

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

/// Complete your account's fields in the design's order (A.17, A.18): first
/// and last name side by side, the email, then the phone with its country
/// code.
///
/// The email is locked with a note saying where it comes from when the
/// provider shared it (an Apple relay address is shown as it is, with its own
/// note), and an ordinary required field when it didn't (FR-017). Messages
/// show once a field has been left or after a submit; a number another
/// account uses says so, with "Link it instead" under it.
class CompleteAccountFields extends StatelessWidget {
  /// Creates the fields for [state].
  const CompleteAccountFields({
    required this.state,
    required this.controls,
    required this.onCountryCode,
    required this.onLinkInstead,
    super.key,
  });

  /// The form's state.
  final CompleteAccountState state;

  /// The fields' controllers, focus nodes and keys.
  final CompleteAccountFieldControls controls;

  /// Opens the country code sheet; null while the list isn't loaded.
  final VoidCallback? onCountryCode;

  /// "Link it instead", under the phone message.
  final VoidCallback onLinkInstead;

  /// An Apple private relay address, which is shown as it is with a note
  /// saying what it is (A.18).
  static bool isRelayAddress(String email) =>
      email.trim().toLowerCase().endsWith('@privaterelay.appleid.com');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<CompleteAccountCubit>();
    final focus = controls.focus;
    final enabled = !state.isBusy;
    String? rejected(CompleteAccountField field) =>
        state.serverFieldErrors.contains(field)
        ? l10n.errorFieldRejected
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: AppTextField(
                key: controls.keys[CompleteAccountField.firstName],
                label: l10n.signUpFirstNameLabel,
                controller: controls.text[CompleteAccountField.firstName],
                focusNode: focus[CompleteAccountField.firstName],
                enabled: enabled,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.givenName],
                errorText:
                    _nameMessage(state.firstNameError, l10n) ??
                    rejected(CompleteAccountField.firstName),
                onChanged: cubit.firstNameChanged,
              ),
            ),
            Expanded(
              child: AppTextField(
                key: controls.keys[CompleteAccountField.lastName],
                label: l10n.signUpLastNameLabel,
                controller: controls.text[CompleteAccountField.lastName],
                focusNode: focus[CompleteAccountField.lastName],
                enabled: enabled,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.familyName],
                errorText:
                    _nameMessage(state.lastNameError, l10n) ??
                    rejected(CompleteAccountField.lastName),
                onChanged: cubit.lastNameChanged,
              ),
            ),
          ],
        ),
        _email(l10n, cubit, enabled, rejected),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppPhoneField(
              key: controls.keys[CompleteAccountField.phone],
              label: l10n.signUpPhoneLabel,
              hint: l10n.signUpPhoneHint,
              countryCode: state.country.dialCodeLabel,
              onCountryCodeTap: enabled ? onCountryCode : null,
              controller: controls.text[CompleteAccountField.phone],
              focusNode: focus[CompleteAccountField.phone],
              enabled: enabled,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              errorText:
                  _phoneMessage(state.phoneError, l10n) ??
                  (state.phoneTaken ? l10n.completeAccountPhoneTaken : null) ??
                  rejected(CompleteAccountField.phone),
              onChanged: cubit.phoneChanged,
            ),
            if (state.phoneTaken)
              AppTextLink(
                label: l10n.completeAccountLinkInstead,
                onTap: enabled ? onLinkInstead : null,
              ),
          ],
        ),
      ],
    );
  }

  Widget _email(
    AppLocalizations l10n,
    CompleteAccountCubit cubit,
    bool enabled,
    String? Function(CompleteAccountField) rejected,
  ) {
    final email = state.email.value;
    if (state.emailLocked) {
      return AppTextField(
        key: controls.keys[CompleteAccountField.email],
        label: l10n.authEmailLabel,
        controller: controls.text[CompleteAccountField.email],
        focusNode: controls.focus[CompleteAccountField.email],
        enabled: enabled,
        locked: true,
        keyboardType: TextInputType.emailAddress,
        helperText:
            state.provider == SocialProvider.apple && isRelayAddress(email)
            ? l10n.completeAccountRelayNote
            : l10n.completeAccountEmailNote(state.provider.brandName),
      );
    }
    return AppTextField(
      key: controls.keys[CompleteAccountField.email],
      label: l10n.authEmailLabel,
      hint: l10n.authEmailHint,
      controller: controls.text[CompleteAccountField.email],
      focusNode: controls.focus[CompleteAccountField.email],
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      errorText:
          _emailMessage(state.emailError, l10n) ??
          rejected(CompleteAccountField.email),
      onChanged: cubit.emailChanged,
      onSubmitted: (_) =>
          controls.focus[CompleteAccountField.phone]?.requestFocus(),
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
}
