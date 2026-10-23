import 'package:dio/dio.dart';

/// Removes personal data and secrets from values before they are logged or
/// sent to crash reporting.
///
/// This is the single redaction source for `AppLogger`, the network logging
/// interceptor and the Sentry scrubber, so the rules live in one place.
class Redactor {
  /// Creates a [Redactor]. It holds no state, so one instance can be shared.
  const Redactor();

  /// The value that replaces anything sensitive.
  static const String placeholder = '[REDACTED]';

  // Substring matching is deliberate: the API names the same data many ways
  // (newPassword, accessToken, mobileNumber, fullName, fileName), and leaking
  // one variant costs more than hiding an innocent key such as `profile`.
  /// Fragments that make a key sensitive when its lower-cased form contains
  /// one of them.
  static const List<String> _sensitiveKeyFragments = [
    'authorization',
    'token',
    'password',
    'otp',
    'email',
    'phone',
    'mobile',
    'name',
    'file',
  ];

  // `code` is matched exactly so statusCode and errorCode stay readable.
  /// Keys that are sensitive only when the lower-cased key equals one.
  static const Set<String> _sensitiveExactKeys = {'code'};

  // JWTs run first so a token is replaced whole; the digit rule alone would
  // mask only the digit runs inside it and leave the rest readable.
  static final RegExp _jwt = RegExp(
    r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]*',
  );
  static final RegExp _email = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  // Separators are not allowed: dates such as 2026-10-23 would otherwise
  // look like an 8-digit phone number.
  static final RegExp _longDigitRun = RegExp(r'\d{8,}');

  /// Returns a copy of [value] that is safe to log.
  ///
  /// Maps (including dio [Headers]) and lists are walked recursively. A
  /// sensitive key's value is replaced by [placeholder] whatever its type.
  /// A key is sensitive when it contains a sensitive fragment (for example
  /// `password` or `token`, case-insensitive) or equals `code`.
  /// Strings go through [redactText]. [FormData] is summarised and never
  /// serialised, because it carries document contents.
  Object? redact(Object? value) {
    return switch (value) {
      null => null,
      FormData() =>
        '<multipart: ${value.fields.length} fields, '
            '${value.files.length} files>',
      Headers() => redact(value.map),
      Map<Object?, Object?>() => _redactMap(value),
      Iterable<Object?>() => value.map(redact).toList(),
      String() => redactText(value),
      Uri() => redactUri(value),
      _ => value,
    };
  }

  /// Replaces JWTs, email addresses and runs of 8 or more digits in [text].
  String redactText(String text) {
    return text
        .replaceAll(_jwt, placeholder)
        .replaceAll(_email, placeholder)
        .replaceAll(_longDigitRun, placeholder);
  }

  /// Returns [uri] with every query value replaced by [placeholder].
  ///
  /// The path is kept because it identifies the endpoint. Note that [Uri]
  /// percent-encodes the brackets of [placeholder] in its string form.
  Uri redactUri(Uri uri) {
    // Uri.replace with an empty map would leave a trailing '?'.
    if (!uri.hasQuery) return uri;
    return uri.replace(
      queryParameters: {
        for (final key in uri.queryParametersAll.keys) key: placeholder,
      },
    );
  }

  Map<Object?, Object?> _redactMap(Map<Object?, Object?> map) {
    return {
      for (final MapEntry(:key, :value) in map.entries)
        key: _isSensitiveKey(key) ? placeholder : redact(value),
    };
  }

  bool _isSensitiveKey(Object? key) {
    final normalized = key.toString().toLowerCase();
    return _sensitiveExactKeys.contains(normalized) ||
        _sensitiveKeyFragments.any(normalized.contains);
  }
}
