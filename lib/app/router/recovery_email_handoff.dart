/// Hands the email typed on Sign in to the password-reset flow
/// (spec 004 contracts/recovery-routing.md §2).
///
/// A location can't carry it: the email never goes in a path, a query or
/// `extra`, which go_router logs and Sentry keeps as breadcrumbs (FR-029).
/// Sign in [put]s it just before opening the flow, and the flow's builder
/// [take]s it, which empties the slot, so a later visit or a cold link
/// starts empty. It lives in memory only, one per router.
class RecoveryEmailHandoff {
  String? _email;

  /// Holds [email] for the next [take], replacing anything held.
  // A one-shot hand-off read back by take(), not a property.
  // ignore: use_setters_to_change_properties
  void put(String email) => _email = email;

  /// The held email, or `null`; the slot is empty afterwards.
  String? take() {
    final email = _email;
    _email = null;
    return email;
  }

  // The email is personal data (FR-032).
  @override
  String toString() => 'RecoveryEmailHandoff(…)';
}
