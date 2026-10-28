import 'package:equatable/equatable.dart';

/// The input of a reset-code request (spec 004, data-model §1).
class RequestCodeParams extends Equatable {
  /// Creates a [RequestCodeParams].
  const RequestCodeParams({required this.email});

  /// The email, already trimmed and lower-cased.
  final String email;

  @override
  List<Object?> get props => [email];

  // The email is personal data (FR-032).
  @override
  String toString() => 'RequestCodeParams(…)';
}

/// The input of a reset-code check.
class VerifyCodeParams extends Equatable {
  /// Creates a [VerifyCodeParams].
  const VerifyCodeParams({required this.email, required this.code});

  /// The email the code was sent to, trimmed and lower-cased.
  final String email;

  /// The code: 6 Western digits.
  final String code;

  @override
  List<Object?> get props => [email, code];

  // The email and the code are personal data or secrets (FR-032).
  @override
  String toString() => 'VerifyCodeParams(…)';
}

/// The input of a password reset.
///
/// The confirmation isn't a field: the device has already checked that it
/// matches, so [newPassword] is sent for both.
class ResetPasswordParams extends Equatable {
  /// Creates a [ResetPasswordParams].
  const ResetPasswordParams({
    required this.email,
    required this.code,
    required this.newPassword,
  });

  /// The email the code was sent to, trimmed and lower-cased.
  final String email;

  /// The accepted code: 6 Western digits.
  final String code;

  /// The new password exactly as typed, never trimmed.
  final String newPassword;

  @override
  List<Object?> get props => [email, code, newPassword];

  // Every field is personal data or a secret (FR-032).
  @override
  String toString() => 'ResetPasswordParams(…)';
}

/// The input of Change password.
///
/// The confirmation isn't a field, as in [ResetPasswordParams].
class ChangePasswordParams extends Equatable {
  /// Creates a [ChangePasswordParams].
  const ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });

  /// The current password exactly as typed, never trimmed.
  final String currentPassword;

  /// The new password exactly as typed, never trimmed.
  final String newPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword];

  // Both are secrets (FR-032).
  @override
  String toString() => 'ChangePasswordParams(…)';
}
