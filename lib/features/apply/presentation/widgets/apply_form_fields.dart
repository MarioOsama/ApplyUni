import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_country_field.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The text controllers, focus nodes and keys of the application form's
/// fields, owned by the page's state so they outlive rebuilds.
class ApplyFieldControls {
  /// Creates the controls, the fields filled with [state]'s values.
  ApplyFieldControls(ApplyFormState state)
    : text = {
        ApplyField.fullName: TextEditingController(
          text: state.fullName.value,
        ),
        ApplyField.phone: TextEditingController(
          text: state.phone.value.digits,
        ),
      };

  /// The controllers, one per field.
  final Map<ApplyField, TextEditingController> text;

  /// The focus nodes, one per field.
  final Map<ApplyField, FocusNode> focus = {
    for (final field in ApplyField.values)
      field: FocusNode(debugLabel: field.name),
  };

  /// Keys on the whole fields, labels included, for keeping a field in
  /// view.
  final Map<ApplyField, GlobalKey> keys = {
    for (final field in ApplyField.values) field: GlobalKey(),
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

/// The form's three fields (AP.7): the full name, the phone with its country
/// code, and the student's country. Their messages show once Review has been
/// tapped (AP.8); a field the server rejected says so in the app's words
/// (FR-016).
class ApplyFormFields extends StatelessWidget {
  /// Creates the fields for [state].
  const ApplyFormFields({
    required this.state,
    required this.controls,
    required this.onCountryCode,
    required this.onHomeCountry,
    super.key,
  });

  /// The form's state.
  final ApplyFormState state;

  /// The fields' controllers, focus nodes and keys.
  final ApplyFieldControls controls;

  /// Opens the country code sheet; null while the list isn't loaded.
  final VoidCallback? onCountryCode;

  /// Opens the Country field's sheet.
  final VoidCallback onHomeCountry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ApplyFormCubit>();
    String? rejected(ApplyField field) =>
        state.isRejected(field) ? l10n.errorFieldRejected : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        AppTextField(
          key: controls.keys[ApplyField.fullName],
          label: l10n.applyFullName,
          controller: controls.text[ApplyField.fullName],
          focusNode: controls.focus[ApplyField.fullName],
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          errorText:
              _nameMessage(state.fullNameError, l10n) ??
              rejected(ApplyField.fullName),
          onChanged: cubit.fullNameChanged,
          // "Next" would land on the country code box, which takes no
          // typing; go on to the number.
          onSubmitted: (_) => controls.focus[ApplyField.phone]?.requestFocus(),
        ),
        AppPhoneField(
          key: controls.keys[ApplyField.phone],
          label: l10n.applyPhone,
          countryCode: state.country.dialCodeLabel,
          onCountryCodeTap: onCountryCode,
          controller: controls.text[ApplyField.phone],
          focusNode: controls.focus[ApplyField.phone],
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          errorText:
              _phoneMessage(state.phoneError, l10n) ??
              rejected(ApplyField.phone),
          onChanged: cubit.phoneChanged,
        ),
        ApplyCountryField(
          key: controls.keys[ApplyField.country],
          state: state,
          focusNode: controls.focus[ApplyField.country],
          onTap: onHomeCountry,
        ),
      ],
    );
  }

  static String? _nameMessage(
    FullNameInputError? error,
    AppLocalizations l10n,
  ) => switch (error) {
    null => null,
    FullNameInputError.empty => l10n.applyErrorNameEmpty,
    FullNameInputError.tooLong => l10n.applyErrorNameTooLong,
  };

  static String? _phoneMessage(PhoneInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        PhoneInputError.empty => l10n.applyErrorPhoneEmpty,
        PhoneInputError.invalid => l10n.errorPhoneInvalid,
        PhoneInputError.tooLong => l10n.errorPhoneTooLong,
      };
}
