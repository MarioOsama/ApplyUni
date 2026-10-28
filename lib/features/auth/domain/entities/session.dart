import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:equatable/equatable.dart';

/// A signed-in session: the token the API accepts and who it belongs to.
class Session extends Equatable {
  /// Creates a [Session].
  const Session({
    required this.token,
    required this.userId,
    required this.expiresAt,
    required this.student,
  });

  /// The JWT sent as the bearer token. Never logged.
  final String token;

  /// The server's id of the user (a GUID).
  final String userId;

  /// When the token stops being accepted, or `null` when no expiry is known
  /// (FR-021): the session then lasts until the server rejects it.
  final DateTime? expiresAt;

  /// The student the session belongs to.
  final Student student;

  /// Whether the session has expired at [now]. A session with no known
  /// expiry never expires on the device.
  bool isExpiredAt(DateTime now) {
    final expiresAt = this.expiresAt;
    return expiresAt != null && !now.isBefore(expiresAt);
  }

  @override
  List<Object?> get props => [token, userId, expiresAt, student];

  // The token and the student are secrets and personal data (FR-037).
  @override
  String toString() => 'Session(…)';
}
