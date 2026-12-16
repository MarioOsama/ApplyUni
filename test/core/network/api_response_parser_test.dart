import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';

/// Builds a dio [Response] the way `ResponseType.plain` delivers it: the body
/// as a JSON string, or an empty string when the capture had no body.
Response<Object?> responseFromFixture(String name) {
  final (status, headers, body) = switch (fixture('core/$name.json')) {
    {
      'status': final int status,
      'headers': final Map<String, Object?> headers,
      'body': final Object? body,
    } =>
      (status, headers, body),
    _ => throw StateError('Malformed fixture $name'),
  };
  return Response<Object?>(
    requestOptions: RequestOptions(path: '/fixture/$name'),
    statusCode: status,
    data: body == null ? '' : jsonEncode(body),
    headers: Headers.fromMap({
      for (final MapEntry(:key, :value) in headers.entries) key: ['$value'],
    }),
  );
}

/// Builds a synthetic response with a raw [data] value.
Response<Object?> rawResponse(int? statusCode, Object? data) {
  return Response<Object?>(
    requestOptions: RequestOptions(path: '/synthetic'),
    statusCode: statusCode,
    data: data,
  );
}

Matcher isServerException(int statusCode, String? message) =>
    isA<ServerException>()
        .having((e) => e.statusCode, 'statusCode', statusCode)
        .having((e) => e.message, 'message', message);

Matcher isValidationException(
  Map<String, List<String>> fieldErrors,
  String? traceId,
) => isA<ValidationException>()
    .having((e) => e.fieldErrors, 'fieldErrors', equals(fieldErrors))
    .having((e) => e.traceId, 'traceId', traceId);

void main() {
  const parser = ApiResponseParser();

  Object? identity(Object? json) => json;

  test('the core fixture folder holds exactly the 14 captured samples', () {
    final names = Directory('$fixturesRoot/core')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.json'))
        .toSet();
    expect(names, {
      'envelope_success_list.json',
      'envelope_success_empty_list.json',
      'rejected_400_no_application.json',
      'validation_problem_missing_query.json',
      'validation_problem_upload.json',
      'unauthorized_401_no_token.json',
      'unauthorized_401_invalid_token.json',
      'prod_unauthorized_401_invalid_token.json',
      'not_found_404_empty.json',
      'not_found_rejected_400_a.json',
      'not_found_rejected_400_b.json',
      'not_found_empty_success_200.json',
      'validation_problem_bad_path_param.json',
      'validation_problem_malformed_body.json',
    });
  });

  group('parseSuccess with captured fixtures', () {
    test('envelope_success_list passes only data to parse', () {
      // parse only succeeds if it receives the one-item `data` list.
      final first = parser.parseSuccess<Map<String, Object?>>(
        responseFromFixture('envelope_success_list'),
        (json) => switch (json) {
          [final Map<String, Object?> item] => item,
          _ => throw StateError('Expected the one-item data list'),
        },
        unwrap: true,
      );
      expect(first['id'], 26);
      expect(first['slug'], 'imu-university');
      expect(first.containsKey('success'), isFalse);
    });

    test('envelope_success_empty_list passes an empty list to parse', () {
      final result = parser.parseSuccess(
        responseFromFixture('envelope_success_empty_list'),
        identity,
        unwrap: true,
      );
      expect(result, isEmpty);
    });

    test('not_found_empty_success_200 is a success with empty data', () {
      final result = parser.parseSuccess(
        responseFromFixture('not_found_empty_success_200'),
        identity,
        unwrap: true,
      );
      expect(result, <Object?>[]);
    });
  });

  group('exceptionFromResponse with captured fixtures', () {
    test('rejected_400_no_application -> ServerException(400, message)', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('rejected_400_no_application'),
        ),
        isServerException(400, 'No application yet.'),
      );
    });

    test('not_found_rejected_400_a -> ServerException(400, message)', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('not_found_rejected_400_a'),
        ),
        isServerException(400, 'Referral not found'),
      );
    });

    test('not_found_rejected_400_b -> ServerException(400, message)', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('not_found_rejected_400_b'),
        ),
        isServerException(400, 'Withdraw not found'),
      );
    });

    test('validation_problem_missing_query -> ValidationException', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('validation_problem_missing_query'),
        ),
        isValidationException(
          {
            'sheetId': ['The sheetId field is required.'],
          },
          '00-<32 hex>-<16 hex>-00',
        ),
      );
    });

    test('validation_problem_upload -> ValidationException', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('validation_problem_upload'),
        ),
        isValidationException(
          {
            'File': ['The File field is required.'],
            'Name': ['The Name field is required.'],
            'SheetId': ['The SheetId field is required.'],
          },
          '00-<32 hex>-<16 hex>-00',
        ),
      );
    });

    test('validation_problem_bad_path_param -> ValidationException', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('validation_problem_bad_path_param'),
        ),
        isValidationException(
          {
            'id': ["The value 'abc' is not valid."],
          },
          '<masked>',
        ),
      );
    });

    test('validation_problem_malformed_body keeps "" and model keys', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('validation_problem_malformed_body'),
        ),
        isValidationException(
          {
            '': [
              "Unexpected end when reading JSON. Path '', line 1, position 1.",
            ],
            'model': ['The model field is required.'],
          },
          '<masked>',
        ),
      );
    });

    test('unauthorized_401_no_token -> UnauthorizedException', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('unauthorized_401_no_token'),
        ),
        isA<UnauthorizedException>(),
      );
    });

    test('unauthorized_401_invalid_token -> UnauthorizedException', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('unauthorized_401_invalid_token'),
        ),
        isA<UnauthorizedException>(),
      );
    });

    test('prod_unauthorized_401_invalid_token -> UnauthorizedException', () {
      final response = responseFromFixture(
        'prod_unauthorized_401_invalid_token',
      );
      // Prod names the reason too (error_description); the mapping is the
      // same as dev's bare invalid_token.
      expect(
        response.headers.value('www-authenticate'),
        'Bearer error="invalid_token", '
        'error_description="The signature key was not found"',
      );
      expect(
        parser.exceptionFromResponse(response),
        isA<UnauthorizedException>(),
      );
    });

    test('not_found_404_empty -> ServerException(404, null)', () {
      expect(
        parser.exceptionFromResponse(
          responseFromFixture('not_found_404_empty'),
        ),
        isServerException(404, null),
      );
    });
  });

  group('parseSuccess synthetic cases', () {
    test('2xx with success:false -> ServerException(status, message)', () {
      // PROVISIONAL: not yet captured.
      expect(
        () => parser.parseSuccess(
          rawResponse(
            200,
            '{"success": false, "message": "Nope", "data": null}',
          ),
          identity,
          unwrap: true,
        ),
        throwsA(isServerException(200, 'Nope')),
      );
    });

    test('2xx with success:false and an empty message -> null message', () {
      // PROVISIONAL: not yet captured.
      expect(
        () => parser.parseSuccess(
          rawResponse(200, '{"success": false, "message": ""}'),
          identity,
          unwrap: true,
        ),
        throwsA(isServerException(200, null)),
      );
    });

    test('2xx without a success key and unwrap:true -> ParseException', () {
      expect(
        () => parser.parseSuccess(
          rawResponse(200, '{"id": 1}'),
          identity,
          unwrap: true,
        ),
        throwsA(isA<ParseException>()),
      );
    });

    test('2xx with a non-bool success and unwrap:true -> ParseException', () {
      expect(
        () => parser.parseSuccess(
          rawResponse(200, '{"success": "true", "data": 1}'),
          identity,
          unwrap: true,
        ),
        throwsA(isA<ParseException>()),
      );
    });

    test('2xx list body and unwrap:true -> ParseException', () {
      expect(
        () => parser.parseSuccess(
          rawResponse(200, '[1, 2]'),
          identity,
          unwrap: true,
        ),
        throwsA(isA<ParseException>()),
      );
    });

    test('2xx without a wrapper and unwrap:false -> raw JSON to parse', () {
      expect(
        parser.parseSuccess(
          rawResponse(200, '{"id": 1, "name": "x"}'),
          identity,
          unwrap: false,
        ),
        {'id': 1, 'name': 'x'},
      );
      expect(
        parser.parseSuccess(
          rawResponse(200, '[1, 2]'),
          identity,
          unwrap: false,
        ),
        [1, 2],
      );
    });

    test('unwrap:false passes a wrapper through untouched', () {
      expect(
        parser.parseSuccess(
          rawResponse(200, '{"success": false, "message": "m"}'),
          identity,
          unwrap: false,
        ),
        {'success': false, 'message': 'm'},
      );
    });

    test('an empty body is JSON null', () {
      expect(
        parser.parseSuccess(rawResponse(204, ''), identity, unwrap: false),
        isNull,
      );
      expect(
        parser.parseSuccess(rawResponse(200, '  \n'), identity, unwrap: false),
        isNull,
      );
      expect(
        parser.parseSuccess(rawResponse(204, null), identity, unwrap: false),
        isNull,
      );
      expect(
        () => parser.parseSuccess(rawResponse(204, ''), identity, unwrap: true),
        throwsA(isA<ParseException>()),
      );
    });

    test('an already decoded body is accepted', () {
      expect(
        parser.parseSuccess(
          rawResponse(200, {'success': true, 'message': '', 'data': 7}),
          identity,
          unwrap: true,
        ),
        7,
      );
      expect(
        parser.parseSuccess(rawResponse(200, [1]), identity, unwrap: false),
        [1],
      );
    });

    test('a non-JSON body -> ParseException', () {
      expect(
        () => parser.parseSuccess(
          rawResponse(200, '<html>oops</html>'),
          identity,
          unwrap: true,
        ),
        throwsA(
          isA<ParseException>().having(
            (e) => e.cause,
            'cause',
            // The body may hold personal data: it must not be kept.
            isA<FormatException>().having((e) => e.source, 'source', isNull),
          ),
        ),
      );
      expect(
        () => parser.parseSuccess(
          rawResponse(200, '<html>oops</html>'),
          identity,
          unwrap: false,
        ),
        throwsA(isA<ParseException>()),
      );
    });

    test('a body of an unexpected Dart type -> ParseException', () {
      expect(
        () =>
            parser.parseSuccess(rawResponse(200, 42), identity, unwrap: false),
        throwsA(isA<ParseException>()),
      );
    });

    test('parse throwing a TypeError -> ParseException with the cause', () {
      expect(
        () => parser.parseSuccess<int>(
          responseFromFixture('envelope_success_list'),
          (json) => (json as int?) ?? 0,
          unwrap: true,
        ),
        throwsA(
          isA<ParseException>().having(
            (e) => e.cause,
            'cause',
            isA<TypeError>(),
          ),
        ),
      );
    });

    test('parse throwing a FormatException -> ParseException', () {
      expect(
        () => parser.parseSuccess<int>(
          responseFromFixture('envelope_success_empty_list'),
          (_) => throw const FormatException('bad'),
          unwrap: true,
        ),
        throwsA(
          isA<ParseException>().having(
            (e) => e.cause,
            'cause',
            isA<FormatException>(),
          ),
        ),
      );
    });

    test('parse throwing anything else -> ParseException', () {
      expect(
        () => parser.parseSuccess<int>(
          rawResponse(200, '{}'),
          (_) => throw StateError('boom'),
          unwrap: false,
        ),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('exceptionFromResponse synthetic cases', () {
    test('a null response -> UnknownException', () {
      expect(parser.exceptionFromResponse(null), isA<UnknownException>());
    });

    test('a null status -> UnknownException', () {
      expect(
        parser.exceptionFromResponse(rawResponse(null, '')),
        isA<UnknownException>(),
      );
    });

    test('403 with an empty body -> ServerException(403, null)', () {
      // PROVISIONAL: 403 bodies not yet captured.
      expect(
        parser.exceptionFromResponse(rawResponse(403, '')),
        isServerException(403, null),
      );
    });

    test('503 with an unknown JSON body -> ServerException(503, null)', () {
      // PROVISIONAL: 5xx bodies not yet captured.
      expect(
        parser.exceptionFromResponse(rawResponse(503, '{"error": "down"}')),
        isServerException(503, null),
      );
    });

    test('503 with a non-JSON body -> ServerException(503, null)', () {
      // PROVISIONAL: 5xx bodies not yet captured.
      expect(
        parser.exceptionFromResponse(
          rawResponse(503, '<html>Service Unavailable</html>'),
        ),
        isServerException(503, null),
      );
    });

    test('500 with a wrapper -> ServerException(500, message)', () {
      // PROVISIONAL: 5xx bodies not yet captured.
      expect(
        parser.exceptionFromResponse(
          rawResponse(500, '{"success": false, "message": "Crashed"}'),
        ),
        isServerException(500, 'Crashed'),
      );
    });

    test('a wrapper with a non-String message -> null message', () {
      expect(
        parser.exceptionFromResponse(
          rawResponse(400, '{"success": false, "message": 12}'),
        ),
        isServerException(400, null),
      );
    });

    test('418 -> ServerException(418, null)', () {
      expect(
        parser.exceptionFromResponse(rawResponse(418, '')),
        isServerException(418, null),
      );
    });

    test('302 -> UnknownException', () {
      expect(
        parser.exceptionFromResponse(rawResponse(302, '')),
        isA<UnknownException>(),
      );
    });

    test('101 -> UnknownException', () {
      expect(
        parser.exceptionFromResponse(rawResponse(101, '')),
        isA<UnknownException>(),
      );
    });

    test('a 2xx passed by mistake -> UnknownException', () {
      expect(
        parser.exceptionFromResponse(rawResponse(200, '')),
        isA<UnknownException>(),
      );
    });

    test('422 with an errors map -> ValidationException', () {
      expect(
        parser.exceptionFromResponse(
          rawResponse(
            422,
            '{"errors": {"Email": ["Invalid", 3]}, "traceId": "t-1"}',
          ),
        ),
        isValidationException(
          {
            'Email': ['Invalid', '3'],
          },
          't-1',
        ),
      );
    });

    test('a non-String traceId -> null traceId', () {
      expect(
        parser.exceptionFromResponse(
          rawResponse(400, '{"errors": {"a": ["b"]}, "traceId": 5}'),
        ),
        isValidationException(
          {
            'a': ['b'],
          },
          null,
        ),
      );
    });

    test('400 whose errors values are not all lists -> ServerException', () {
      expect(
        parser.exceptionFromResponse(
          rawResponse(400, '{"errors": {"a": "b"}}'),
        ),
        isServerException(400, null),
      );
    });

    test('an errors map on another status is not validation', () {
      expect(
        parser.exceptionFromResponse(
          rawResponse(409, '{"errors": {"a": ["b"]}}'),
        ),
        isServerException(409, null),
      );
    });

    test('401 ignores any body', () {
      expect(
        parser.exceptionFromResponse(
          rawResponse(401, '{"success": false, "message": "x"}'),
        ),
        isA<UnauthorizedException>(),
      );
    });

    test('an already decoded error body is accepted', () {
      expect(
        parser.exceptionFromResponse(
          rawResponse(400, {'success': false, 'message': 'm'}),
        ),
        isServerException(400, 'm'),
      );
    });
  });
}
