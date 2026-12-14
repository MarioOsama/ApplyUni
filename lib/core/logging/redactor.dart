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
    // Covers Cookie and Set-Cookie headers, which carry session secrets.
    'cookie',
  ];

  // `code` is matched exactly so statusCode and errorCode stay readable;
  // the user id keys exactly so traceId and sheetId do. `countryCode` is the
  // student's country in the apply body and the `mine` reply: it has no
  // fragment above in it, and `code` alone doesn't cover it. `driveId` is the
  // storage id of an uploaded document (spec 007, research R16); matched
  // exactly because `drive` alone is too broad a fragment. A download's
  // `Content-Disposition` header carries the file's name (spec 007 FR-030): no
  // fragment above is in it.
  /// Keys that are sensitive only when the lower-cased key equals one.
  static const Set<String> _sensitiveExactKeys = {
    'code',
    'userid',
    'user_id',
    'countrycode',
    'driveid',
    'content-disposition',
    // A contact message and the server's own reply text (spec 009, R19):
    // exact, so `messages` and `messageId` stay readable.
    'message',
  };

  // JWTs run first so a token is replaced whole; the digit rule alone would
  // mask only the digit runs inside it and leave the rest readable.
  static final RegExp _jwt = RegExp(
    r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]*',
  );
  // A student's id is a GUID (the login reply's `user.id`, CLAUDE.md §7).
  // Other records use integer ids, which stay readable.
  static final RegExp _guid = RegExp(
    '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}'
    '-[0-9a-fA-F]{12}',
  );
  static final RegExp _email = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  // Separators are not allowed: dates such as 2026-10-23 would otherwise
  // look like an 8-digit phone number.
  static final RegExp _longDigitRun = RegExp(r'\d{8,}');

  // A key, optionally quoted, then `=` or `:` and an optional opening quote:
  // `password=`, `token: `, `"otp": "`. Only the prefix is matched; the value
  // is found by hand so a non-sensitive match (such as `https:`) never
  // swallows a sensitive key that follows it. Group 3 is the opening quote of
  // the value, when there is one.
  static final RegExp _keyValuePrefix = RegExp(
    r'''(["']?)([A-Za-z_][A-Za-z0-9_.-]*)\1\s*[=:]\s*(["']?)''',
  );
  static final RegExp _valueEnd = RegExp(r'''[\s&,;"'}]''');

  // A whole `Content-Disposition` header, however the text spells it: its
  // `filename=` and `filename*=UTF-8''…` parts name the student's file, with
  // any ending.
  static final RegExp _contentDisposition = RegExp(
    r'''(content-disposition["']?\s*[=:]\s*)[^\r\n]*''',
    caseSensitive: false,
  );
  static final RegExp _filenameParameter = RegExp(
    r'(filename\*?\s*=\s*)[^;\r\n]*',
    caseSensitive: false,
  );

  // Path separators, quotes and brackets end the name, so a directory or the
  // text around it stays readable.
  static final RegExp _documentFileName = RegExp(
    r'''[^\s/\\"'&,;=:?()\[\]{}<>]+\.(?:pdf|jpe?g|png|heic|heif|webp|txt|docx?)'''
    '(?![A-Za-z0-9])',
    caseSensitive: false,
  );

  /// Returns a copy of [value] that is safe to log.
  ///
  /// Maps (including dio [Headers]) and lists are walked recursively. A
  /// sensitive key's value is replaced by [placeholder] whatever its type.
  /// A key is sensitive when it contains a sensitive fragment (for example
  /// `password` or `token`, case-insensitive) or equals `code`, `userId`,
  /// `user_id`, `countryCode`, `driveId`, `Content-Disposition` or
  /// `message`.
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

  /// Replaces sensitive data in free text with [placeholder]:
  ///
  /// - JWTs, GUIDs (user ids), email addresses and runs of 8 or more
  ///   digits;
  /// - the value after a sensitive key and `=` or `:` (for example
  ///   `password=x`, `token: x` or `"otp": "x"`), keeping the key. The value
  ///   ends at whitespace, `&`, `,`, `;`, a quote or `}`;
  /// - document and image file names (pdf, jpg, jpeg, png, heic, heif, webp,
  ///   txt, doc, docx, any case), and everything after `Content-Disposition:`
  ///   or `filename=` / `filename*=`, whatever the file's ending.
  ///
  /// Keys follow the same rule as [redact], so `statusCode: 500` and
  /// `errorCode=7` stay readable.
  String redactText(String text) {
    // GUIDs go before the digit rule, which would mask only their digit runs.
    final withoutIds = text
        .replaceAll(_jwt, placeholder)
        .replaceAll(_guid, placeholder)
        .replaceAllMapped(_contentDisposition, (m) => '${m[1]}$placeholder')
        .replaceAllMapped(_filenameParameter, (m) => '${m[1]}$placeholder');
    return _redactKeyValues(withoutIds)
        .replaceAll(_email, placeholder)
        .replaceAll(_documentFileName, placeholder)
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

  String _redactKeyValues(String text) {
    final buffer = StringBuffer();
    var cursor = 0;
    for (final match in _keyValuePrefix.allMatches(text)) {
      // A match inside a value that was already redacted is part of it.
      if (match.start < cursor || !_isSensitiveKey(match[2])) continue;
      final valueStart = match.end;
      final quote = match[3] ?? '';
      final valueEnd = quote.isEmpty
          ? _unquotedValueEnd(text, valueStart)
          : _quotedValueEnd(text, valueStart, quote);
      if (valueEnd == valueStart) continue;
      buffer
        ..write(text.substring(cursor, valueStart))
        ..write(placeholder);
      cursor = valueEnd;
    }
    return (buffer..write(text.substring(cursor))).toString();
  }

  int _unquotedValueEnd(String text, int start) {
    final end = text.indexOf(_valueEnd, start);
    return end == -1 ? text.length : end;
  }

  // A multi-word value such as a full name must not be cut at its first
  // space. An unterminated quote masks the rest of the text: leaking is the
  // worse mistake.
  int _quotedValueEnd(String text, int start, String quote) {
    for (var i = start; i < text.length; i++) {
      final char = text[i];
      if (char == r'\') {
        i++;
      } else if (char == quote) {
        return i;
      }
    }
    return text.length;
  }

  bool _isSensitiveKey(Object? key) {
    final normalized = key.toString().toLowerCase();
    return _sensitiveExactKeys.contains(normalized) ||
        _sensitiveKeyFragments.any(normalized.contains);
  }
}
