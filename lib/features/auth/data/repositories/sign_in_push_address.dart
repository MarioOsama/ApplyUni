import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';

/// The phone's push address for a sign-in, under spec 008's rules (R7): ready
/// within 3 seconds or left out, and marked as in use once the server has
/// accepted a sign-in that carried it.
///
/// Shared by the password and the provider sign-ins. The source is null where
/// there is no push (most of auth's own tests): every sign-in then goes
/// without an address.
class SignInPushAddress {
  /// Creates the helper.
  const SignInPushAddress({
    required PushAddressSource? source,
    required AppLogger logger,
  }) : _source = source,
       _logger = logger;

  final PushAddressSource? _source;
  final AppLogger _logger;

  /// The most a sign-in waits for the push address (SC-006).
  static const Duration wait = Duration(seconds: 3);

  /// The address for a sign-in, or null for none. The source holds the 3 s
  /// deadline; this one is a second guard, so a source that misbehaves still
  /// can't hold a sign-in longer. Never throws.
  Future<String?> forSignIn() async {
    final source = _source;
    if (source == null) return null;
    try {
      final address = await source
          .addressForSignIn(timeout: wait)
          .timeout(wait, onTimeout: () => null);
      return address == null || address.isEmpty ? null : address;
    } on Object catch (e) {
      _logger.warning('Getting the push address failed: ${e.runtimeType}');
      return null;
    }
  }

  /// Records that the address was sent with a sign-in the server accepted.
  /// Never throws.
  Future<void> markInUse() async {
    try {
      await _source?.markAddressInUse();
    } on Object catch (e) {
      _logger.warning('Marking the push address failed: ${e.runtimeType}');
    }
  }
}
