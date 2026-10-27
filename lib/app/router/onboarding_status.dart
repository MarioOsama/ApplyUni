import 'dart:async';

/// Whether Welcome has been seen, held in memory for the router's guard
/// (data-model §9).
///
/// Bootstrap seeds it from the stored flag at launch, and it is set when
/// the student reaches Sign in or Create account, so the guard never reads
/// storage.
class OnboardingStatus {
  /// Creates the status, [seen] or not.
  ///
  /// [save] stores the flag for later launches; bootstrap passes
  /// `MarkOnboardingSeenUseCase`. It runs once, the first time [markSeen]
  /// changes the status, and isn't awaited: the guard reads the memory, so
  /// nothing waits for the write.
  OnboardingStatus({required bool seen, Future<void> Function()? save})
    : _seen = seen,
      _save = save;

  bool _seen;
  final Future<void> Function()? _save;

  /// Whether Welcome has been seen.
  bool get seen => _seen;

  /// Records that Welcome has been seen. It never goes back.
  void markSeen() {
    if (_seen) return;
    _seen = true;
    final save = _save;
    if (save != null) unawaited(save());
  }
}
