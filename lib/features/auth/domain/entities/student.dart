import 'package:equatable/equatable.dart';

/// The signed-in student's identity details (spec 003, "Signed-in student").
///
/// The values come from the sign-in reply. Names are trimmed and the email
/// is lower-cased when read; the length rules of the Create account form
/// apply only to what the app sends.
class Student extends Equatable {
  /// Creates a [Student].
  const Student({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.userId = '',
    this.hasPassword = true,
  });

  /// A student whose stored details could not be read: the screens then show
  /// what they can (data-model §6).
  static const Student empty = Student(firstName: '', lastName: '', email: '');

  /// The student's first name, trimmed.
  final String firstName;

  /// The student's last name, trimmed.
  final String lastName;

  /// The student's email, trimmed and lower-cased.
  final String email;

  /// The account's phone number as registered, trimmed, or `null` when the
  /// reply had none or the session was stored before spec 006. An account
  /// the app created reads back as `+` and the country code (spec 006,
  /// research R1); it pre-fills the application form.
  final String? phoneNumber;

  /// The session's user id: who this student is, without personal data.
  /// Empty when unknown. Spec 006 uses it to tell whose form draft is kept
  /// (data-model §2.3); an empty id never matches another.
  final String userId;

  /// Whether the account has a password it can sign in with. An account
  /// made only through Google or Apple has none (spec 009, research R3).
  ///
  /// Defaults to `true`: a reply or a stored session without the field
  /// (everything before spec 009) is an account with a password.
  final bool hasPassword;

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    email,
    phoneNumber,
    userId,
    hasPassword,
  ];

  // Names, the email and the phone are personal data: never in logs
  // (FR-037).
  @override
  String toString() => 'Student(…)';
}
