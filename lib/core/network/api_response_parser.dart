import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:dio/dio.dart';

/// Turns raw API responses into parsed values or [AppException]s.
///
/// This is the **only** code that knows the server's response shapes
/// (research R3, FR-015):
///
/// - the wrapper `{ "success": bool, "message": String, "data": ... }`;
/// - ASP.NET problem details `{ "errors": { field: [messages] }, "traceId" }`
///   for validation errors.
///
/// Features only ever see the unwrapped `data` (or the raw JSON when they opt
/// out with `unwrap: false`) and typed exceptions.
///
/// Bodies are expected as the `String` that dio's `ResponseType.plain`
/// produces. An already decoded `Map`/`List` or `null` is accepted too, so a
/// change of response type cannot silently break parsing.
class ApiResponseParser {
  /// Creates an [ApiResponseParser]. It holds no state.
  const ApiResponseParser();

  /// Parses a 2xx [response] with [parse].
  ///
  /// With [unwrap] `true`, the body must be the wrapper: `success: true`
  /// passes `data` to [parse], `success: false` throws [ServerException], and
  /// any other body throws [ParseException]. With [unwrap] `false`, the
  /// decoded body is passed to [parse] untouched, wrapper or not (FR-015a):
  /// the caller has opted out of the envelope.
  ///
  /// An empty body decodes to `null`. A body that isn't JSON, or anything
  /// [parse] throws, becomes a [ParseException] carrying the original error.
  ///
  /// Precondition: [response] has a 2xx status. Error statuses go through
  /// [exceptionFromResponse]; this method does not check the status.
  T parseSuccess<T>(
    Response<Object?> response,
    T Function(Object? json) parse, {
    required bool unwrap,
  }) {
    final json = _decode(response.data);
    if (!unwrap) return _runParse(parse, json);

    final wrapper = _asWrapper(json);
    if (wrapper == null) {
      throw ParseException(
        cause: FormatException(
          'Expected the response wrapper, got ${json.runtimeType}',
        ),
      );
    }
    if (wrapper['success'] == false) {
      // PROVISIONAL (FR-015): not captured yet, release blocker.
      // A 2xx with success:false has never been observed; treating it as a
      // server rejection is the safest reading until a real sample exists.
      throw ServerException(
        response.statusCode ?? 200,
        _messageOf(wrapper),
      );
    }
    return _runParse(parse, wrapper['data']);
  }

  /// Maps a non-2xx [response] to the matching [AppException].
  ///
  /// It returns the exception instead of throwing it, and never throws
  /// itself: a body it can't read is treated as no body. No `cause` is
  /// attached, because the response carries the request headers (including
  /// the token) and the body, neither of which may reach logs or Sentry.
  ///
  /// - `null` response or status, 1xx, 2xx and 3xx → [UnknownException].
  /// - 401 → [UnauthorizedException], whatever the body. Deciding whether
  ///   that means "session expired" is the error interceptor's job, since it
  ///   depends on whether the endpoint is public.
  /// - 400/422 with a problem-details `errors` map → [ValidationException].
  /// - other 4xx/5xx → [ServerException] with the wrapper's `message`, or
  ///   `null` when the body isn't a wrapper.
  AppException exceptionFromResponse(Response<Object?>? response) {
    final status = response?.statusCode;
    if (response == null || status == null) return const UnknownException();
    if (status == 401) return const UnauthorizedException();
    if (status < 400 || status > 599) return const UnknownException();

    final json = _tryDecode(response.data);

    if (status == 400 || status == 422) {
      final validation = _asValidation(json);
      if (validation != null) return validation;
    }

    // PROVISIONAL (FR-015): not captured yet, release blocker.
    // 400 wrappers and the bodiless 404 are confirmed; 403 and 5xx bodies
    // have not been seen, so their message is read only from a wrapper.
    final wrapper = _asWrapper(json);
    return ServerException(
      status,
      wrapper == null ? null : _messageOf(wrapper),
    );
  }

  /// Runs the caller's [parse], turning anything it throws into a
  /// [ParseException]. DTO `fromJson` failures surface as `TypeError`s or
  /// `FormatException`s, and neither may escape the API layer.
  T _runParse<T>(T Function(Object? json) parse, Object? json) {
    try {
      return parse(json);
    } on Object catch (e) {
      throw ParseException(cause: e);
    }
  }

  /// Decodes a body, throwing [ParseException] if it isn't JSON.
  ///
  /// jsonDecode's [FormatException] keeps the whole body in `source`, which
  /// may hold personal data, so the cause is rebuilt without it.
  Object? _decode(Object? data) {
    try {
      return _decodeOrThrow(data);
    } on FormatException catch (e) {
      throw ParseException(cause: FormatException(e.message, null, e.offset));
    } on Object catch (e) {
      throw ParseException(cause: e);
    }
  }

  /// Decodes a body, returning `null` if it isn't JSON. Used for error
  /// bodies, which may be HTML from a proxy or anything else.
  Object? _tryDecode(Object? data) {
    try {
      return _decodeOrThrow(data);
    } on Object {
      return null;
    }
  }

  Object? _decodeOrThrow(Object? data) {
    return switch (data) {
      null => null,
      final String text when text.trim().isEmpty => null,
      final String text => jsonDecode(text),
      Map<Object?, Object?>() || List<Object?>() => data,
      _ => throw FormatException('Unexpected body type ${data.runtimeType}'),
    };
  }

  /// The body as a wrapper: a map with a bool `success` key.
  Map<Object?, Object?>? _asWrapper(Object? json) {
    if (json is Map<Object?, Object?> && json['success'] is bool) return json;
    return null;
  }

  /// The wrapper's `message`, if it is a non-empty string.
  ///
  /// The server sends `""` when there is nothing to say; that is reported as
  /// `null` so callers have a single "no message" case.
  String? _messageOf(Map<Object?, Object?> wrapper) {
    final message = wrapper['message'];
    return message is String && message.isNotEmpty ? message : null;
  }

  /// The body as ASP.NET problem details: an `errors` map whose every value
  /// is a list. Field names keep the server's spelling, including `""` and
  /// `model` for a malformed body.
  ValidationException? _asValidation(Object? json) {
    if (json is! Map<Object?, Object?>) return null;
    final errors = json['errors'];
    if (errors is! Map<Object?, Object?>) return null;

    final fieldErrors = <String, List<String>>{};
    for (final MapEntry(:key, :value) in errors.entries) {
      // Anything other than lists means this isn't problem details.
      if (value is! List<Object?>) return null;
      fieldErrors['$key'] = [for (final message in value) '$message'];
    }
    final traceId = json['traceId'];
    return ValidationException(
      fieldErrors,
      traceId is String ? traceId : null,
    );
  }
}
