import 'package:equatable/equatable.dart';

/// What the student typed in the apply form, kept beside the selection so
/// leaving the form doesn't lose it (spec 006, data-model §2.3).
///
/// It holds personal data: [toString] names no value (FR-033).
class ApplicationDraft extends Equatable {
  /// Creates an [ApplicationDraft].
  const ApplicationDraft({
    required this.ownerUserId,
    required this.fullName,
    required this.phoneDigits,
    this.countryIso = defaultCountryIso,
    this.homeCountryIso,
  });

  /// The phone country the form starts on: Egypt, +20 (Maro, 2026-11-10).
  static const String defaultCountryIso = 'EG';

  /// The signed-in student it was filled for. Another student gets a fresh
  /// pre-fill instead (research R5).
  final String ownerUserId;

  /// The full name, as typed.
  final String fullName;

  /// The phone's country, as an ISO code such as `EG`. Kept instead of the
  /// dial code, which several countries share (`+1`, `+7`, `+44`), so the
  /// number is checked against the country the student picked.
  final String countryIso;

  /// The phone number without its dial code, as typed.
  final String phoneDigits;

  /// The student's own country (the form's Country field), alpha-2 in
  /// capitals. `null` follows the phone's country; a value was picked by the
  /// student (spec 006, data-model §2.3).
  final String? homeCountryIso;

  /// The country the application is for: the picked one, else the phone's.
  String get effectiveCountryIso => homeCountryIso ?? countryIso;

  @override
  List<Object?> get props => [
    ownerUserId,
    fullName,
    countryIso,
    phoneDigits,
    homeCountryIso,
  ];

  @override
  String toString() => 'ApplicationDraft(<redacted>)';
}
