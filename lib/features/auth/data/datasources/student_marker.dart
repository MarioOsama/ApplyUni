import 'dart:convert';

// FNV-1a 64-bit constants. The offset basis is built from two halves
// because it doesn't fit in a positive 64-bit literal.
const int _fnvOffsetBasis = (0xcbf29ce4 << 32) | 0x84222325;
const int _fnvPrime = 0x100000001b3;
const int _low32 = 0xffffffff;

/// The marker left by an expired session: FNV-1a 64-bit over the UTF-8
/// bytes of the lower-cased [userId], as 16 lower-case hex digits
/// (research R7).
///
/// It is one-way, so the device keeps no user id after an expiry, yet the
/// next sign-in can still tell whether the same student came back.
String studentMarker(String userId) {
  var hash = _fnvOffsetBasis;
  for (final byte in utf8.encode(userId.toLowerCase())) {
    // Dart ints wrap at 64 bits on the VM, which is the arithmetic FNV wants.
    hash = (hash ^ byte) * _fnvPrime;
  }
  // `hash` may be negative; print its two 32-bit halves as unsigned.
  final high = (hash >> 32) & _low32;
  final low = hash & _low32;
  return high.toRadixString(16).padLeft(8, '0') +
      low.toRadixString(16).padLeft(8, '0');
}
