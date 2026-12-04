/// Where auth gets the phone's push address, the token the backend sends
/// pushes to (spec 008, PR §5).
///
/// Auth owns this contract and the notifications feature implements it, so
/// auth imports nothing from notifications. No method throws. The address is
/// personal data: callers hold it in memory only and never log it.
abstract interface class PushAddressSource {
  /// The address to send with a sign-in, or null when none is ready within
  /// [timeout]; the sign-in then goes without one (R7, "Sign-in").
  ///
  /// When an earlier address may still be registered, it is cancelled first;
  /// if that cancel fails this returns null rather than the old address
  /// (FR-030).
  Future<String?> addressForSignIn({required Duration timeout});

  /// Records that the address was sent with a successful sign-in, so a later
  /// sign-in knows to cancel it first (R7).
  Future<void> markAddressInUse();

  /// The address held in memory, or null; read before sign-out clears the
  /// session (R7, "Sign-out").
  String? currentAddress();

  /// Records that the cancel is owed, then starts cancelling the address; it
  /// never throws and need not be awaited for sign-out to go on (R7,
  /// "Sign-out").
  Future<void> releaseAddress();
}
