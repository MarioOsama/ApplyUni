import 'package:equatable/equatable.dart';

/// What checking a reset code ended with, when the server answered
/// (spec 004 research R2).
///
/// Transport problems are core `Failure`s instead.
sealed class VerifyCodeOutcome extends Equatable {
  const VerifyCodeOutcome();

  @override
  List<Object?> get props => const [];
}

/// The code is right. Checking doesn't use it up, so the reset sends it
/// again (research R1).
final class CodeAccepted extends VerifyCodeOutcome {
  /// Creates a [CodeAccepted].
  const CodeAccepted();
}

/// The code is wrong, was replaced by a newer one, or the email has no
/// account: the server's reply is the same for all three (FR-007).
final class CodeInvalid extends VerifyCodeOutcome {
  /// Creates a [CodeInvalid].
  const CodeInvalid();
}

/// The code was used, timed out, or died in a lockout (FR-008).
final class CodeExpired extends VerifyCodeOutcome {
  /// Creates a [CodeExpired].
  const CodeExpired();
}

/// Too many wrong codes: this code is dead and a new one is needed
/// (FR-034).
final class CodeAttemptsExceeded extends VerifyCodeOutcome {
  /// Creates a [CodeAttemptsExceeded].
  const CodeAttemptsExceeded();
}
