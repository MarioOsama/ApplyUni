import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/phone_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sign_up_state.freezed.dart';

/// The fields on Create account, in the order they are shown.
enum SignUpField {
  /// The first name.
  firstName,

  /// The last name.
  lastName,

  /// The email.
  email,

  /// The phone number.
  phone,

  /// The password.
  password,
}

/// Why an account wasn't created, shown above the button.
enum SignUpError {
  /// The device is offline; nothing was sent.
  offline,

  /// The server took too long.
  timeout,

  /// The server failed or answered something unexpected.
  server,

  /// Anything else.
  unknown,

  /// The server rejected something that isn't one of the fields.
  rejected,
}

/// Egypt, the country a new form starts on before the list has loaded.
const CountryOption defaultSignUpCountry = CountryOption(
  iso: CountryCatalog.defaultIso,
  dialCode: '20',
  nameEn: 'Egypt',
  nameAr: 'مصر',
);

/// The Create account form (data-model §8).
@Freezed(toStringOverride: false)
abstract class SignUpState with _$SignUpState {
  /// Creates a [SignUpState].
  ///
  /// [touched] holds the fields whose messages are shown: left once, or
  /// all of them after a submit (FR-008). [serverFieldErrors] holds the
  /// fields the server rejected; their messages are the app's own, never
  /// the server's English text (CLAUDE.md §6). [catalog] is null until the
  /// country list has loaded.
  ///
  /// The outcome, in memory only: [session] on success, read by the page
  /// for `AuthEvent.accountCreated`; [createdEmail] when the account was
  /// created but its sign-in failed, for `AuthEvent.createdButSignInFailed`.
  /// Both come with [FormzSubmissionStatus.success]: the account exists.
  const factory SignUpState({
    @Default(NameInput.pure()) NameInput firstName,
    @Default(NameInput.pure()) NameInput lastName,
    @Default(EmailInput.pure()) EmailInput email,
    @Default(PhoneInput.pure()) PhoneInput phone,
    @Default(NewPasswordInput.pure()) NewPasswordInput password,
    @Default(<SignUpField>{}) Set<SignUpField> touched,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    @Default(<SignUpField>{}) Set<SignUpField> serverFieldErrors,
    SignUpError? generalError,
    @Default(false) bool emailTaken,
    @Default(defaultSignUpCountry) CountryOption country,
    CountryCatalog? catalog,
    Session? session,
    String? createdEmail,
  }) = _SignUpState;

  const SignUpState._();

  /// Whether every field is valid on the device.
  bool get isFormValid =>
      Formz.validate([firstName, lastName, email, phone, password]);

  /// The first name's error, once shown.
  NameInputError? get firstNameError =>
      _shown(SignUpField.firstName) ? firstName.error : null;

  /// The last name's error, once shown.
  NameInputError? get lastNameError =>
      _shown(SignUpField.lastName) ? lastName.error : null;

  /// The email's error, once shown.
  EmailInputError? get emailError =>
      _shown(SignUpField.email) ? email.error : null;

  /// The phone number's error, once shown.
  PhoneInputError? get phoneError =>
      _shown(SignUpField.phone) ? phone.error : null;

  /// The password's error, once shown.
  NewPasswordInputError? get passwordError =>
      _shown(SignUpField.password) ? password.error : null;

  /// The first field, in screen order, with an error on the device or from
  /// the server, or null. A failed submit moves focus there (FR-008).
  SignUpField? get firstInvalidField {
    final invalid = {
      if (firstName.isNotValid) SignUpField.firstName,
      if (lastName.isNotValid) SignUpField.lastName,
      if (email.isNotValid || emailTaken) SignUpField.email,
      if (phone.isNotValid) SignUpField.phone,
      if (password.isNotValid) SignUpField.password,
      ...serverFieldErrors,
    };
    for (final field in SignUpField.values) {
      if (invalid.contains(field)) return field;
    }
    return null;
  }

  bool _shown(SignUpField field) => touched.contains(field);

  // Names, the email, the phone, the password and the session are personal
  // data or secrets (FR-037).
  @override
  String toString() =>
      'SignUpState(status: $status, generalError: $generalError, '
      'emailTaken: $emailTaken)';
}
