import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_message_input.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_name_input.dart';
import 'package:apply_uni_app/features/contact/presentation/widgets/contact_field_controls.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Contact us's three fields in the design's order (CT.1 to CT.3): name,
/// phone with its country code inside the field, and the message with its
/// counter. A send locks them (CT.4).
///
/// Messages show once a field has been left or after a send.
class ContactFields extends StatelessWidget {
  /// Creates the fields for [state].
  const ContactFields({
    required this.state,
    required this.controls,
    required this.onCountryCode,
    super.key,
  });

  /// The form's state.
  final ContactState state;

  /// The fields' controllers and focus nodes.
  final ContactFieldControls controls;

  /// Opens the country code sheet; null while the list isn't loaded.
  final VoidCallback? onCountryCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ContactCubit>();
    final enabled = !state.isBusy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        AppTextField(
          key: controls.keys[ContactField.name],
          label: l10n.contactNameLabel,
          hint: l10n.applyFullName,
          controller: controls.text[ContactField.name],
          focusNode: controls.focus[ContactField.name],
          enabled: enabled,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          errorText: _name(state.nameError, l10n),
          onChanged: cubit.nameChanged,
        ),
        AppPhoneField(
          key: controls.keys[ContactField.phone],
          label: l10n.signUpPhoneLabel,
          hint: l10n.signUpPhoneHint,
          countryCode: state.country.dialCodeLabel,
          onCountryCodeTap: enabled ? onCountryCode : null,
          controller: controls.text[ContactField.phone],
          focusNode: controls.focus[ContactField.phone],
          enabled: enabled,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          errorText: _phone(state.phoneError, l10n),
          onChanged: cubit.phoneChanged,
        ),
        AppTextField(
          key: controls.keys[ContactField.message],
          label: l10n.contactMessageLabel,
          hint: l10n.contactMessageHint,
          controller: controls.text[ContactField.message],
          focusNode: controls.focus[ContactField.message],
          enabled: enabled,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          maxLines: null,
          maxLength: ContactMessageInput.maxLength,
          errorText: _message(state.messageError, l10n),
          onChanged: cubit.messageChanged,
        ),
      ],
    );
  }

  static String? _name(ContactNameInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        ContactNameInputError.empty => l10n.errorNameEmpty,
        ContactNameInputError.tooLong => l10n.contactErrorNameTooLong,
      };

  static String? _phone(PhoneInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        PhoneInputError.empty ||
        PhoneInputError.invalid => l10n.contactErrorPhoneInvalid,
        PhoneInputError.tooLong => l10n.errorPhoneTooLong,
      };

  static String? _message(
    ContactMessageInputError? error,
    AppLocalizations l10n,
  ) => switch (error) {
    null => null,
    ContactMessageInputError.empty => l10n.contactErrorMessageEmpty,
    ContactMessageInputError.tooLong => l10n.contactErrorMessageTooLong,
  };
}
