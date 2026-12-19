/// Reads claims from a JWT's payload without checking its signature
/// (research R4).
///
/// The app trusts the server's reply, not the token: these are only the
/// fallback when the reply lacks a value. Every function returns `null` for
/// a token it can't read and never throws.
library;

import 'dart:convert';

/// The claim that holds the user id (the same value as `data.user.id`).
const String nameIdentifierClaim =
    'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier';

/// The token's `exp` claim, in seconds since the epoch.
int? readExpSeconds(String token) {
  final exp = _payload(token)?['exp'];
  return switch (exp) {
    final int seconds => seconds,
    final double seconds when seconds.isFinite => seconds.truncate(),
    _ => null,
  };
}

/// The token's `exp` claim as a UTC time, or `null` when it is missing or
/// outside the range a [DateTime] can hold.
DateTime? readExpiry(String token) {
  final seconds = readExpSeconds(token);
  if (seconds == null || seconds.abs() > _maxDateTimeSeconds) return null;
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}

// DateTime holds up to 8.64e15 ms either side of the epoch.
const int _maxDateTimeSeconds = 8640000000000;

/// The token's user id claim ([nameIdentifierClaim]).
String? readUserId(String token) {
  final id = _payload(token)?[nameIdentifierClaim];
  return id is String && id.isNotEmpty ? id : null;
}

/// The decoded payload, or `null` when [token] isn't three segments with a
/// base64url JSON object in the middle.
Map<String, Object?>? _payload(String token) {
  final segments = token.split('.');
  if (segments.length != 3) return null;
  try {
    final bytes = base64Url.decode(base64Url.normalize(segments[1]));
    final json = jsonDecode(utf8.decode(bytes));
    return json is Map<String, Object?> ? json : null;
  } on FormatException {
    return null;
  }
}
