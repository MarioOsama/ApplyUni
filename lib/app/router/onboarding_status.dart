/// Whether Welcome has been seen, held in memory for the router's guard
/// (data-model §9).
///
/// Bootstrap seeds it from the stored flag at launch, and it is set when
/// the student reaches Sign in or Create account, so the guard never reads
/// storage.
class OnboardingStatus {
  /// Creates the status, [seen] or not.
  OnboardingStatus({required bool seen}) : _seen = seen;

  bool _seen;

  /// Whether Welcome has been seen.
  bool get seen => _seen;

  /// Records that Welcome has been seen. It never goes back.
  void markSeen() => _seen = true;
}
