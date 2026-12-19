import 'package:equatable/equatable.dart';

/// What the application form starts with for the signed-in student: their
/// account's name and phone (spec 006 FR-011, data-model §2.3).
///
/// The app layer builds it from the session when it opens the form; the
/// apply feature doesn't read the auth feature (CLAUDE.md §4). It holds
/// personal data: [toString] names no value (FR-033).
class ApplicantPrefill extends Equatable {
  /// Creates an [ApplicantPrefill].
  const ApplicantPrefill({
    required this.ownerUserId,
    required this.fullName,
    required this.countryIso,
    required this.phoneDigits,
  });

  /// The signed-in student's user id; empty when unknown. A kept draft is
  /// used only when its owner is this same, non-empty id (research R5).
  final String ownerUserId;

  /// "First Last", trimmed.
  final String fullName;

  /// The phone's country, as an ISO code such as `EG`.
  final String countryIso;

  /// The phone number without its country code; empty when the account has
  /// none.
  final String phoneDigits;

  @override
  List<Object?> get props => [ownerUserId, fullName, countryIso, phoneDigits];

  @override
  String toString() => 'ApplicantPrefill(<redacted>)';
}
