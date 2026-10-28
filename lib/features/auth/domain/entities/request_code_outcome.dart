import 'package:equatable/equatable.dart';

/// What a reset-code request ended with, when it didn't fail
/// (spec 004 research R2).
///
/// The server gives the same reply whether or not the email has an account
/// (FR-003), so none of these says which. Offline, server errors and the
/// like are core `Failure`s instead.
sealed class RequestCodeOutcome extends Equatable {
  const RequestCodeOutcome();

  @override
  List<Object?> get props => const [];
}

/// The server confirmed the request.
final class CodeSent extends RequestCodeOutcome {
  /// Creates a [CodeSent].
  const CodeSent();
}

/// No reply came within the 90 s wait. The server sends the email before
/// it replies, so the code is treated as sent and resend recovers if it
/// never arrives (research R4).
final class CodeSentUnconfirmed extends RequestCodeOutcome {
  /// Creates a [CodeSentUnconfirmed].
  const CodeSentUnconfirmed();
}

/// A code was sent to this email less than a minute ago; a new one can be
/// requested in [seconds] (the server's 60 s limit, FR-009). The earlier
/// code is still valid, so the flow goes on to the code step.
final class ResendTooSoon extends RequestCodeOutcome {
  /// Creates a [ResendTooSoon].
  const ResendTooSoon(this.seconds);

  /// Seconds until a new code can be requested.
  final int seconds;

  @override
  List<Object?> get props => [seconds];
}
