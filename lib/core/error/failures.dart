import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// An expected error, returned by repositories as the left side of an
/// `Either`.
///
/// The UI maps each variant to a localized message. Server text inside a
/// variant is never shown raw.
@freezed
sealed class Failure with _$Failure {
  /// The device is offline or the connection dropped.
  const factory Failure.network() = NetworkFailure;

  /// A connect, receive or upload timeout expired.
  const factory Failure.timeout() = TimeoutFailure;

  /// The server answered 401: the session has expired.
  const factory Failure.unauthorized() = UnauthorizedFailure;

  /// The server rejected the request.
  ///
  /// [message] lets features recognise known cases; it is never shown raw.
  const factory Failure.server({
    required int statusCode,
    String? message,
  }) = ServerFailure;

  /// The server rejected some fields.
  ///
  /// [fieldErrors] holds the server's (English-only) messages keyed by the
  /// server's field names; [traceId] is for diagnostics only.
  const factory Failure.validation({
    required Map<String, List<String>> fieldErrors,
    String? traceId,
  }) = ValidationFailure;

  /// Local storage could not be read or written.
  const factory Failure.cache() = CacheFailure;

  /// Anything unclassified, including unparseable responses.
  const factory Failure.unknown() = UnknownFailure;
}

/// Field lookups on a [ValidationFailure].
extension ValidationFailureFields on ValidationFailure {
  /// The server messages for [field], or an empty list.
  ///
  /// The lookup ignores case because the server's casing (`SheetId`) differs
  /// from the app's (`sheetId`).
  List<String> messagesFor(String field) {
    final wanted = field.toLowerCase();
    for (final entry in fieldErrors.entries) {
      if (entry.key.toLowerCase() == wanted) return entry.value;
    }
    return const [];
  }

  /// Whether every key in [fieldErrors] is one of [knownFields].
  ///
  /// Keys such as `""`, `model` or `id` are not form fields, so the UI must
  /// fall back to a generic validation message when this is false. The
  /// comparison ignores case, like [messagesFor].
  bool hasFieldErrorsOnly(Set<String> knownFields) {
    final known = knownFields.map((f) => f.toLowerCase()).toSet();
    return fieldErrors.keys.every((key) => known.contains(key.toLowerCase()));
  }
}
