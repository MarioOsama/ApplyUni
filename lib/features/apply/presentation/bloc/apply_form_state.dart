import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'apply_form_state.freezed.dart';

/// The application form's fields, in the order they are shown (AP.7).
enum ApplyField {
  /// The full name.
  fullName,

  /// The phone number with its country code.
  phone,
}

/// The application form (AP.7 / AP.8; spec 006 FR-011, FR-012).
@Freezed(toStringOverride: false)
abstract class ApplyFormState with _$ApplyFormState {
  /// Creates an [ApplyFormState].
  ///
  /// [ownerUserId] is whose draft this is. [country] is the phone's
  /// country: the catalog's entry once [catalog] has loaded, and before
  /// that one built from the parser's dialling code, so a non-Egyptian
  /// account's code never shows as +20 in between. [showErrors] turns the
  /// fields' messages and the banner on after the first Review tap (AP.8).
  /// [serverFieldErrors] are the fields the server rejected (FR-016); an
  /// edit clears its own. [selection] is the last selection seen, kept
  /// when it goes so the page doesn't flash empty while it leaves.
  const factory ApplyFormState({
    required String ownerUserId,
    required FullNameInput fullName,
    required PhoneInput phone,
    required CountryOption country,
    CountryCatalog? catalog,
    Selection? selection,
    @Default(false) bool showErrors,
    @Default(<ApplyField>{}) Set<ApplyField> serverFieldErrors,
  }) = _ApplyFormState;

  const ApplyFormState._();

  /// Whether both fields are valid on the device.
  bool get isFormValid => Formz.validate([fullName, phone]);

  /// The full name's error, once shown.
  FullNameInputError? get fullNameError => showErrors ? fullName.error : null;

  /// The phone number's error, once shown.
  PhoneInputError? get phoneError => showErrors ? phone.error : null;

  /// Whether [field] shows the server's rejection (in the app's words).
  bool isRejected(ApplyField field) =>
      showErrors && serverFieldErrors.contains(field);

  /// The fields to fix, in screen order, once shown: AP.8's banner counts
  /// them.
  List<ApplyField> get fieldsToFix => [
    if (fullNameError != null || isRejected(ApplyField.fullName))
      ApplyField.fullName,
    if (phoneError != null || isRejected(ApplyField.phone)) ApplyField.phone,
  ];

  /// Whether the only thing to fix is an empty phone: AP.8's own banner
  /// body ("Add your phone number").
  bool get onlyPhoneMissing =>
      fieldsToFix.length == 1 &&
      phoneError == PhoneInputError.empty &&
      !isRejected(ApplyField.phone);

  // The name, the phone and the owner are personal data (FR-033).
  @override
  String toString() =>
      'ApplyFormState(showErrors: $showErrors, '
      'fieldsToFix: ${fieldsToFix.map((f) => f.name).toList()})';
}
