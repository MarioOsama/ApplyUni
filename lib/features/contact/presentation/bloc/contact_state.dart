import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_message_input.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_name_input.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_state.freezed.dart';

/// The fields on Contact us, in the order they are shown.
enum ContactField {
  /// The name.
  name,

  /// The phone number.
  phone,

  /// The message.
  message,
}

/// Egypt, the country the phone starts on before the list has loaded.
const CountryOption defaultContactCountry = CountryOption(
  iso: CountryCatalog.defaultIso,
  dialCode: '20',
  nameEn: 'Egypt',
  nameAr: 'مصر',
);

/// What CT.5 says back to the sender: the first word of the name they gave
/// and the phone written for reading.
class ContactSent extends Equatable {
  /// Creates the receipt.
  const ContactSent({required this.firstName, required this.phone});

  /// The first word of the name, as typed.
  final String firstName;

  /// The phone written for reading, such as `+20 100 123 4567`.
  final String phone;

  @override
  List<Object?> get props => [firstName, phone];

  // Both are personal data (FR-062).
  @override
  String toString() => 'ContactSent(…)';
}

/// The Contact us form (spec 009 US7: CT.1 to CT.7 and CT.9).
///
/// The cubit lives as long as the route, so a guest's text is still here
/// when sign-in returns to the form (FR-052a).
@Freezed(toStringOverride: false)
abstract class ContactState with _$ContactState {
  /// Creates a [ContactState].
  ///
  /// [touched] holds the fields whose messages are shown: left once, or all
  /// of them after a send. [prefilled] is true while the name or phone came
  /// from the profile, which CT.1 says. [needsAccount] is CT.9: a guest's
  /// send was refused. [sent] is CT.5 once the server took the message.
  const factory ContactState({
    @Default(ContactNameInput.pure()) ContactNameInput name,
    @Default(PhoneInput.pure()) PhoneInput phone,
    @Default(ContactMessageInput.pure()) ContactMessageInput message,
    @Default(defaultContactCountry) CountryOption country,
    CountryCatalog? catalog,
    @Default(<ContactField>{}) Set<ContactField> touched,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    @Default(false) bool prefilled,
    @Default(false) bool needsAccount,
    ContactSent? sent,
  }) = _ContactState;

  const ContactState._();

  /// Whether the three fields hold something, which is all Send waits for
  /// (FR-050). A message of spaces counts: Send then names what is wrong
  /// (CT.3).
  bool get isFilled =>
      name.value.isNotEmpty &&
      phone.value.digits.isNotEmpty &&
      message.value.isNotEmpty;

  /// Whether every field is valid on the device.
  bool get isFormValid => Formz.validate([name, phone, message]);

  /// Whether a send is running, so the form is locked (CT.4).
  bool get isBusy => status.isInProgress;

  /// Whether the last send failed and the text was kept (CT.6).
  bool get failed => status.isFailure;

  /// The name's error, once shown.
  ContactNameInputError? get nameError =>
      touched.contains(ContactField.name) ? name.error : null;

  /// The phone's error, once shown.
  PhoneInputError? get phoneError =>
      touched.contains(ContactField.phone) ? phone.error : null;

  /// The message's error, once shown.
  ContactMessageInputError? get messageError =>
      touched.contains(ContactField.message) ? message.error : null;

  /// The first field, in screen order, that isn't valid, or null. A failed
  /// send moves focus there.
  ContactField? get firstInvalidField {
    if (name.isNotValid) return ContactField.name;
    if (phone.isNotValid) return ContactField.phone;
    if (message.isNotValid) return ContactField.message;
    return null;
  }

  // The name, phone and message are personal data (FR-062).
  @override
  String toString() =>
      'ContactState(status: $status, prefilled: $prefilled, '
      'needsAccount: $needsAccount, sent: ${sent != null})';
}
