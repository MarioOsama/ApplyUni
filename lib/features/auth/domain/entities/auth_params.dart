import 'package:equatable/equatable.dart';

/// The input of a sign-in.
///
/// The device token for push (FR-015) isn't a field yet: spec 009 adds it.
class SignInParams extends Equatable {
  /// Creates a [SignInParams].
  const SignInParams({required this.email, required this.password});

  /// The email, already trimmed and lower-cased.
  final String email;

  /// The password exactly as typed, never trimmed.
  final String password;

  @override
  List<Object?> get props => [email, password];

  // Both are personal data or secrets (FR-037).
  @override
  String toString() => 'SignInParams(…)';
}

/// The input of Create account.
class CreateAccountParams extends Equatable {
  /// Creates a [CreateAccountParams].
  const CreateAccountParams({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneE164,
    required this.password,
  });

  /// The first name, trimmed.
  final String firstName;

  /// The last name, trimmed.
  final String lastName;

  /// The email, already trimmed and lower-cased.
  final String email;

  /// The phone number in E.164 form, such as `+201001234567`.
  final String phoneE164;

  /// The password exactly as typed, never trimmed.
  final String password;

  @override
  List<Object?> get props => [firstName, lastName, email, phoneE164, password];

  // Every field is personal data or a secret (FR-037).
  @override
  String toString() => 'CreateAccountParams(…)';
}
