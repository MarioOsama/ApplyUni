import 'package:equatable/equatable.dart';

/// What Change password ended with, when the server answered
/// (spec 004 research R2, R5).
///
/// A new password the server refuses is a validation `Failure`, a 401 is
/// `Failure.unauthorized`, and transport problems are core `Failure`s.
sealed class ChangePasswordOutcome extends Equatable {
  const ChangePasswordOutcome();

  @override
  List<Object?> get props => const [];
}

/// The password changed. The session stays valid (research R5).
final class PasswordChanged extends ChangePasswordOutcome {
  /// Creates a [PasswordChanged].
  const PasswordChanged();
}

/// The current password is wrong. The server answers 400, not 401, so the
/// session isn't affected (FR-031).
final class WrongCurrentPassword extends ChangePasswordOutcome {
  /// Creates a [WrongCurrentPassword].
  const WrongCurrentPassword();
}
