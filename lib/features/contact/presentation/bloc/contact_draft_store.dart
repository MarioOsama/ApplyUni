import 'package:equatable/equatable.dart';

/// What a guest typed on Contact us, held while Sign in or Create account is
/// open (spec 009 FR-052a).
class ContactDraft extends Equatable {
  /// Creates a draft.
  const ContactDraft({
    required this.name,
    required this.countryIso,
    required this.phoneDigits,
    required this.message,
  });

  /// The name, as typed.
  final String name;

  /// The ISO code of the phone's country.
  final String countryIso;

  /// The phone number, typed without the country code.
  final String phoneDigits;

  /// The message, as typed.
  final String message;

  @override
  List<Object?> get props => [name, countryIso, phoneDigits, message];

  // Everything in it is personal data (FR-062).
  @override
  String toString() => 'ContactDraft(…)';
}

/// The one draft, in memory only.
///
/// Signing in replaces the router's stack, so the form's own cubit is gone
/// when the student comes back; this keeps the text across that one trip.
/// A draft is taken once, and is dropped after [lifetime], so text a student
/// walked away from never shows up on a later visit. It is never written to
/// disk and never logged (FR-062).
class ContactDraftStore {
  /// Creates the store; [now] is the clock, for tests.
  ContactDraftStore({DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// How long a kept draft stays valid.
  static const Duration lifetime = Duration(minutes: 10);

  final DateTime Function() _now;
  ContactDraft? _draft;
  DateTime? _keptAt;

  /// Keeps [draft], replacing any earlier one.
  void keep(ContactDraft draft) {
    _draft = draft;
    _keptAt = _now();
  }

  /// Returns the kept draft and forgets it, or null when there is none or
  /// it is older than [lifetime].
  ContactDraft? take() {
    final draft = _draft;
    final keptAt = _keptAt;
    clear();
    if (draft == null || keptAt == null) return null;
    return _now().difference(keptAt) > lifetime ? null : draft;
  }

  /// Forgets the kept draft.
  void clear() {
    _draft = null;
    _keptAt = null;
  }
}
