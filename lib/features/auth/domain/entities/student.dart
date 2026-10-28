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

  @override
  List<Object?> get props => [firstName, lastName, email];

  // Names and the email are personal data: never in logs (FR-037).
  @override
  String toString() => 'Student(…)';
}
