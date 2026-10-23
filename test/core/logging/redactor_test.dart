import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const redacted = '[REDACTED]';
  const jwt =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJzdWIiOiIxMjM0NTY3ODkwIn0'
      '.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';

  late Redactor redactor;

  setUp(() => redactor = const Redactor());

  group('Redactor.redact (keys)', () {
    test('redacts every sensitive key, whatever the value type', () {
      final input = <String, Object?>{
        'authorization': 'Bearer abc',
        'token': 'abc',
        'password': 'secret',
        'passwordConfirmation': 'secret',
        'otp': '123456',
        'code': '1234',
        'email': 'a@b.co',
        'phone': '0100',
        'phoneNumber': '0100',
        'mobile': '0100',
        'devicetoken': 'fcm',
        'fcmtoken': 'fcm',
        'name': 'Sara',
        'filename': 'passport.pdf',
        'file': <String, Object?>{'bytes': 'x'},
      };

      final result = redactor.redact(input)! as Map<Object?, Object?>;

      expect(result.keys, unorderedEquals(input.keys));
      for (final value in result.values) {
        expect(value, redacted);
      }
    });

    test('matches keys case-insensitively', () {
      final result =
          redactor.redact(<String, Object?>{
                'Authorization': 'Bearer abc',
                'PASSWORD': 'secret',
                'Phone_Number': '0100',
                'deviceToken': 'fcm',
                'FcmToken': 'fcm',
                'FileName': 'cv.pdf',
                'File': 'bytes',
                'Name': 'Sara',
                'Email': 'a@b.co',
                'OTP': '1',
                'Code': '1',
                'Mobile': '1',
                'Token': '1',
              })!
              as Map<Object?, Object?>;

      for (final value in result.values) {
        expect(value, redacted);
      }
    });

    test('redacts keys that contain a sensitive fragment', () {
      const keys = [
        'newPassword',
        'confirmPassword',
        'currentPassword',
        'accessToken',
        'refreshToken',
        'mobileNumber',
        'fullName',
        'firstName',
        'username',
        'fileName',
        'deviceToken',
      ];

      final result =
          redactor.redact(<String, Object?>{for (final key in keys) key: 'x'})!
              as Map<Object?, Object?>;

      for (final key in keys) {
        expect(result[key], redacted, reason: key);
      }
    });

    test('matches code exactly, so status and error codes stay', () {
      final input = <String, Object?>{
        'code': '4821',
        'statusCode': 400,
        'errorCode': 'E_NOT_FOUND',
        'traceId': 'abc-123',
        'status': 'active',
        'sheetId': '12',
      };

      final result = redactor.redact(input)! as Map<Object?, Object?>;

      expect(result['code'], redacted);
      expect(result['statusCode'], 400);
      expect(result['errorCode'], 'E_NOT_FOUND');
      expect(result['traceId'], 'abc-123');
      expect(result['status'], 'active');
      expect(result['sheetId'], '12');
    });

    test('redacts inside nested maps and lists', () {
      final result =
          redactor.redact(<String, Object?>{
                'user': <String, Object?>{
                  'email': 'a@b.co',
                  'status': 'active',
                  'documents': [
                    <String, Object?>{'fileName': 'cv.pdf', 'id': 7},
                  ],
                },
              })!
              as Map<Object?, Object?>;

      final user = result['user']! as Map<Object?, Object?>;
      final documents = user['documents']! as List<Object?>;
      final document = documents.single! as Map<Object?, Object?>;

      expect(user['email'], redacted);
      expect(user['status'], 'active');
      expect(document['fileName'], redacted);
      expect(document['id'], 7);
    });

    test('redacts headers in the shape dio uses', () {
      final result =
          redactor.redact(<String, List<String>>{
                'Authorization': ['Bearer $jwt'],
                'content-type': ['application/json'],
              })!
              as Map<Object?, Object?>;

      expect(result['Authorization'], redacted);
      expect(result['content-type'], ['application/json']);
    });

    test('redacts a dio Headers object', () {
      final headers = Headers.fromMap({
        'authorization': ['Bearer abc'],
        'x-trace': ['t-1'],
      });

      final result = redactor.redact(headers)! as Map<Object?, Object?>;

      expect(result['authorization'], redacted);
      expect(result['x-trace'], ['t-1']);
    });

    test('redacts query parameter maps', () {
      final result =
          redactor.redact(<String, String>{
                'email': 'a@b.co',
                'sheetId': '12',
              })!
              as Map<Object?, Object?>;

      expect(result['email'], redacted);
      expect(result['sheetId'], '12');
    });

    test('keeps non-sensitive keys', () {
      final input = <String, Object?>{
        'status': 404,
        'traceId': 'abc-123',
        'success': false,
        'message': 'Not found',
      };

      expect(redactor.redact(input), equals(input));
    });

    test('applies text patterns to non-sensitive string values', () {
      final result =
          redactor.redact(<String, Object?>{
                'message': 'No user with a@b.co',
              })!
              as Map<Object?, Object?>;

      expect(result['message'], 'No user with $redacted');
    });

    test('passes null, numbers and booleans through', () {
      expect(redactor.redact(null), isNull);
      expect(redactor.redact(42), 42);
      expect(redactor.redact(true), isTrue);
    });
  });

  group('Redactor.redact (FormData)', () {
    FormData buildFormData() => FormData.fromMap({
      'Name': 'passport',
      'SheetId': '3',
      'File': MultipartFile.fromString('content', filename: 'passport.pdf'),
    });

    test('summarises FormData instead of serialising it', () {
      expect(
        redactor.redact(buildFormData()),
        '<multipart: 2 fields, 1 files>',
      );
    });

    test('summarises FormData nested in a map', () {
      final result =
          redactor.redact(<String, Object?>{'data': buildFormData()})!
              as Map<Object?, Object?>;

      expect(result['data'], '<multipart: 2 fields, 1 files>');
    });
  });

  group('Redactor.redactText', () {
    test('replaces a JWT', () {
      final text = redactor.redactText('Bearer $jwt');

      expect(text, 'Bearer $redacted');
    });

    test('replaces an email address', () {
      expect(
        redactor.redactText('login failed for sara.k+1@mail.example.com'),
        'login failed for $redacted',
      );
    });

    test('replaces a run of 8 or more digits', () {
      expect(
        redactor.redactText('call 01001234567 now'),
        'call $redacted now',
      );
      expect(redactor.redactText('id 12345678'), 'id $redacted');
    });

    test('keeps shorter digit runs and ordinary text', () {
      expect(
        redactor.redactText('HTTP 404 after 1234567 ms'),
        'HTTP 404 after 1234567 ms',
      );
    });
  });

  group('Redactor.redactUri', () {
    test('redacts every query value and keeps the path', () {
      final uri = Uri.parse(
        'https://api.example.com/api/Data/files?sheetId=12&email=a@b.co',
      );

      final result = redactor.redactUri(uri);

      expect(result.path, '/api/Data/files');
      expect(result.host, 'api.example.com');
      expect(result.queryParameters, {
        'sheetId': redacted,
        'email': redacted,
      });
    });

    test('returns a uri without a query unchanged', () {
      final uri = Uri.parse('https://api.example.com/api/Universities');

      expect(redactor.redactUri(uri), uri);
    });
  });
}
