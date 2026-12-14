import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/name_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_state.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'complete_account_state.freezed.dart';

/// The fields on Complete your account, in the order they are shown.
enum CompleteAccountField {
  /// The first name.
  firstName,

  /// The last name.
  lastName,

  /// The email, a field only when the provider shared none (FR-017).
  email,

  /// The phone number.
  phone,
}

/// Why an account wasn't created, or the sign-in couldn't be redone, shown
/// above the button.
enum CompleteAccountError {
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

  /// The provider's sheet failed or was refused, so nothing changed.
  providerFailed,
}

/// Where the page goes when the cubit is done with the form.
enum CompleteAccountExit {
  /// The account was created: the page reports `AuthEvent.accountCreated`
  /// with the session, and Account created (A.4) follows.
  created,

  /// The student turned out to have an account already: the page reports
  /// `AuthEvent.signedIn` with the session.
  signedIn,

  /// The email has an account: the pending sign-in is a link one, and the
  /// page opens Link account (A.19), replacing this screen.
  link,

  /// The student chose "Link it instead": the pending sign-in is a link one,
  /// and the page opens Link your existing account (A.23), replacing this
  /// screen.
  linkExisting,

  /// The student backed out: the pending sign-in is dropped and the page
  /// closes.
  left,
}

/// The Complete your account form (A.17, A.18; data-model "State
/// transitions").
///
/// It never holds the provider's token: the pending sign-in is kept in the
/// `PendingSocialSignInStore`, so a Bloc observer can't log it.
@Freezed(toStringOverride: false)
abstract class CompleteAccountState with _$CompleteAccountState {
  /// Creates a [CompleteAccountState].
  ///
  /// [touched] holds the fields whose messages are shown: left once, or all
  /// of them after a submit. [serverFieldErrors] holds the fields the server
  /// rejected, [phoneTaken] a number another account uses.
  ///
  /// [emailLocked] is true when the provider's email is [email]: shown, not
  /// editable. [expired] is true once the server refused the token: the form
  /// is kept and the student continues with the provider again.
  /// [switching] is true while "Use another account" runs.
  ///
  /// The outcome, in memory only: [exit] says where the page goes, with
  /// [session] for [CompleteAccountExit.created] and
  /// [CompleteAccountExit.signedIn].
  const factory CompleteAccountState({
    @Default(SocialProvider.google) SocialProvider provider,
    @Default(NameInput.pure()) NameInput firstName,
    @Default(NameInput.pure()) NameInput lastName,
    @Default(EmailInput.pure()) EmailInput email,
    @Default(false) bool emailLocked,
    @Default(PhoneInput.pure()) PhoneInput phone,
    @Default(defaultSignUpCountry) CountryOption country,
    CountryCatalog? catalog,
    @Default(<CompleteAccountField>{}) Set<CompleteAccountField> touched,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    @Default(<CompleteAccountField>{})
    Set<CompleteAccountField> serverFieldErrors,
    @Default(false) bool phoneTaken,
    @Default(false) bool expired,
    @Default(false) bool switching,
    CompleteAccountError? generalError,
    CompleteAccountExit? exit,
    Session? session,
  }) = _CompleteAccountState;

  const CompleteAccountState._();

  /// Whether every shown field is valid on the device. A locked email came
  /// from the provider and is not checked.
  bool get isFormValid => Formz.validate([
    firstName,
    lastName,
    if (!emailLocked) email,
    phone,
  ]);

  /// Whether a request or a provider sheet is running, so the form is
  /// disabled and nothing else starts (A.16).
  bool get isBusy => status.isInProgress || switching;

  /// The first name's error, once shown.
  NameInputError? get firstNameError =>
      _shown(CompleteAccountField.firstName) ? firstName.error : null;

  /// The last name's error, once shown.
  NameInputError? get lastNameError =>
      _shown(CompleteAccountField.lastName) ? lastName.error : null;

  /// The email's error, once shown; never for a locked email.
  EmailInputError? get emailError =>
      !emailLocked && _shown(CompleteAccountField.email) ? email.error : null;

  /// The phone number's error, once shown.
  PhoneInputError? get phoneError =>
      _shown(CompleteAccountField.phone) ? phone.error : null;

  /// The first field, in screen order, with an error on the device or from
  /// the server, or null. A failed submit moves focus there.
  CompleteAccountField? get firstInvalidField {
    final invalid = {
      if (firstName.isNotValid) CompleteAccountField.firstName,
      if (lastName.isNotValid) CompleteAccountField.lastName,
      if (!emailLocked && email.isNotValid) CompleteAccountField.email,
      if (phone.isNotValid || phoneTaken) CompleteAccountField.phone,
      ...serverFieldErrors,
    };
    for (final field in CompleteAccountField.values) {
      if (invalid.contains(field)) return field;
    }
    return null;
  }

  bool _shown(CompleteAccountField field) => touched.contains(field);

  // Names, the email, the phone and the session are personal data
  // (FR-037).
  @override
  String toString() =>
      'CompleteAccountState(provider: ${provider.id}, status: $status, '
      'phoneTaken: $phoneTaken, expired: $expired, exit: $exit)';
}
