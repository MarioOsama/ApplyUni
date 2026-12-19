import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_fixtures.dart';

void main() {
  const redacted = '[REDACTED]';
  const jwt =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJzdWIiOiIxMjM0NTY3ODkwIn0'
      '.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';

  late Redactor redactor;

  setUp(() => redactor = const Redactor());

  group('spec 003 auth bodies (SC-008)', () {
    // The exact bodies the app sends to Auth/create and Auth/login, and the
    // captured login reply, so a change to the key rules that lets one of
    // them through fails here.
    const signUpBody = <String, Object?>{
      'email': 'layla+003@example.com',
      'userName': 'layla+003@example.com',
      'firstName': 'Layla',
      'lastName': 'Al-Sayed',
      'password': 'Pa55-word',
      'phoneNumber': '+201012345678',
      'userType': 2,
    };
    final arabicSignUpBody = <String, Object?>{
      ...signUpBody,
      'firstName': 'ليلى',
      'lastName': 'السيد',
    };
    const signInBody = <String, Object?>{
      'email': 'layla+003@example.com',
      'password': 'Pa55-word',
      'deviceToken': null,
    };
    const planted = [
      'layla+003@example.com',
      'Layla',
      'Al-Sayed',
      'ليلى',
      'السيد',
      'Pa55-word',
      '+201012345678',
      '201012345678',
    ];

    /// Step 3 of the masked capture: the login 200 reply.
    Map<String, Object?> loginReply() {
      final samples =
          jsonDecode(
                File(
                  'specs/003-auth-session/api-samples-2026-10-26-account.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
      final step = (samples['results']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .singleWhere((result) => result['step'] == 3);
      return step['body']! as Map<String, Object?>;
    }

    void expectClean(Object? redactedValue, List<String> secrets) {
      final json = jsonEncode(redactedValue);
      for (final secret in secrets) {
        expect(json, isNot(contains(secret)), reason: secret);
      }
    }

    test('the sign-up body keeps only userType', () {
      for (final body in [signUpBody, arabicSignUpBody]) {
        final result = redactor.redact(body)! as Map<Object?, Object?>;

        expectClean(result, planted);
        expect(result['userType'], 2);
        expectClean(redactor.redactText(jsonEncode(body)), planted);
      }
    });

    test('the sign-in body hides the email and password', () {
      expectClean(redactor.redact(signInBody), planted);
      expectClean(redactor.redactText(jsonEncode(signInBody)), planted);
    });

    test(
      'the login reply hides the token, user id, names, email and phone',
      () {
        final reply = loginReply();
        final data = reply['data']! as Map<String, Object?>;
        final user = data['user']! as Map<String, Object?>;
        final secrets = [
          data['token']! as String,
          // The token without its masked signature, which is what a JWT
          // pattern would match.
          (data['token']! as String).split('.').take(2).join('.'),
          user['id']! as String,
          user['firstName']! as String,
          user['lastName']! as String,
          user['email']! as String,
          user['phoneNumber']! as String,
        ];
        // Guards the absence checks: each secret is really in the reply.
        for (final secret in secrets) {
          expect(jsonEncode(reply), contains(secret), reason: secret);
        }

        expectClean(redactor.redact(reply), secrets);
        expectClean(redactor.redactText(jsonEncode(reply)), secrets);
      },
    );
  });

  group('spec 004 recovery bodies (SC-008, research R10)', () {
    // The four bodies the app sends to forgot-password, verify-otp,
    // reset-password and change-password, with distinctive sample values.
    const email = 'layla+004@example.com';
    const code = '481516';
    const newPassword = 'N3w-Pa55word';
    const currentPassword = 'Old-Pa55word';
    const planted = [email, code, newPassword, currentPassword];
    const bodies = <String, Map<String, Object?>>{
      'forgot-password': {'email': email},
      'verify-otp': {'email': email, 'otp': code},
      'reset-password': {
        'email': email,
        'otp': code,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      },
      'change-password': {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      },
    };

    void expectClean(Object? redactedValue) {
      final json = jsonEncode(redactedValue);
      for (final secret in planted) {
        expect(json, isNot(contains(secret)), reason: secret);
      }
    }

    for (final MapEntry(key: name, value: body) in bodies.entries) {
      test('the $name body keeps no email, code or password', () {
        final result = redactor.redact(body)! as Map<Object?, Object?>;

        expectClean(result);
        // Every key is still there, so a log still shows the shape.
        expect(result.keys, unorderedEquals(body.keys));
        expect(result.values, everyElement(redacted));
      });

      test('the $name body as text keeps no email, code or password', () {
        expectClean(redactor.redactText(jsonEncode(body)));
      });
    }

    test('every captured reply stays free of the planted values', () {
      for (final name in recoveryFixtureNames) {
        final body = authFixtureBody(name);
        expectClean(redactor.redact(body));
        expectClean(redactor.redactText(jsonEncode(body)));
      }
    });

    test('a reply that echoed the email would have it removed', () {
      // The captured replies never name the email; this guards against a
      // server change that starts to.
      const reply = <String, Object?>{
        'success': true,
        'message': 'A verification code has been sent to $email.',
        'data': true,
      };

      expectClean(redactor.redact(reply));
      expectClean(redactor.redactText(jsonEncode(reply)));
    });
  });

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
        'cookie': 'session=abc',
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

    test('matches countryCode exactly, whatever its case, at any depth', () {
      final input = <String, Object?>{
        'data': <String, Object?>{
          'countryCode': 'EG',
          'statusCode': 200,
          'applications': [
            <String, Object?>{'COUNTRYCODE': 'SA', 'applicationId': 6},
          ],
        },
      };

      final result = redactor.redact(input)! as Map<Object?, Object?>;

      final data = result['data']! as Map<Object?, Object?>;
      expect(data['countryCode'], redacted);
      expect(data['statusCode'], 200);
      final application =
          (data['applications']! as List<Object?>).single!
              as Map<Object?, Object?>;
      expect(application['COUNTRYCODE'], redacted);
      expect(application['applicationId'], 6);
    });

    test('matches message exactly (spec 009, R19), at any depth', () {
      final input = <String, Object?>{
        'message': 'I need help with my visa',
        'data': <String, Object?>{'Message': 'hello', 'messages': 3},
        'items': [
          <String, Object?>{'MESSAGE': 'x', 'messageId': 9},
        ],
        'messages': ['kept'],
        'messageId': 'abc',
      };

      final result = redactor.redact(input)! as Map<Object?, Object?>;

      expect(result['message'], redacted);
      final data = result['data']! as Map<Object?, Object?>;
      expect(data['Message'], redacted);
      expect(data['messages'], 3);
      final item =
          (result['items']! as List<Object?>).single! as Map<Object?, Object?>;
      expect(item['MESSAGE'], redacted);
      expect(item['messageId'], 9);
      expect(result['messages'], ['kept']);
      expect(result['messageId'], 'abc');
    });

    test('hides the value of message in free text, not messageId', () {
      final text = redactor.redactText(
        '{"message":"my passport is late"} messageId=7',
      );

      expect(text, isNot(contains('passport')));
      expect(text, contains('messageId=7'));
    });

    test('hides the value of countryCode in free text and JSON text', () {
      final text = redactor.redactText(
        '{"countryCode":"EG","departmentId":1} and countryCode=SA',
      );
      expect(text, isNot(contains('EG')));
      expect(text, isNot(contains('SA')));
      expect(text, contains('"departmentId":1'));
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

    test('redacts cookie headers whatever their case', () {
      final result =
          redactor.redact(<String, Object?>{
                'Cookie': 'session=abc',
                'set-cookie': ['session=def; HttpOnly'],
                'Accept': 'application/json',
              })!
              as Map<Object?, Object?>;

      expect(result['Cookie'], redacted);
      expect(result['set-cookie'], redacted);
      expect(result['Accept'], 'application/json');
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
        'detail': 'Not found',
      };

      expect(redactor.redact(input), equals(input));
    });

    test('applies text patterns to non-sensitive string values', () {
      final result =
          redactor.redact(<String, Object?>{
                'detail': 'No user with a@b.co',
              })!
              as Map<Object?, Object?>;

      expect(result['detail'], 'No user with $redacted');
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

    test('replaces a GUID, which is how a user id looks', () {
      expect(
        redactor.redactText(
          'user 8BCA3327-2aac-47ba-a227-3e155100d794 signed in',
        ),
        'user ${Redactor.placeholder} signed in',
      );
    });

    test('replaces user id keys whatever the value', () {
      expect(
        redactor.redact(<String, Object?>{'userId': 42, 'user_id': 'u-1'}),
        {'userId': Redactor.placeholder, 'user_id': Redactor.placeholder},
      );
      expect(
        redactor.redactText('userId=42'),
        'userId=${Redactor.placeholder}',
      );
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

    test('replaces the value after a sensitive key, keeping the key', () {
      const cases = {
        'password=Secret1': 'password=$redacted',
        'otp=123456': 'otp=$redacted',
        '{"password": "Secret1"}': '{"password": "$redacted"}',
        "{'otp': '123456', 'step': 2}": "{'otp': '$redacted', 'step': 2}",
        'token: abc': 'token: $redacted',
        'fileName=passport.pdf': 'fileName=$redacted',
        'retry with newPassword = x1 later':
            'retry with newPassword = $redacted later',
        'a=1&phone=0100&b=2': 'a=1&phone=$redacted&b=2',
        'otp=1;mobile=2,code=3}':
            'otp=$redacted;mobile=$redacted,'
            'code=$redacted}',
        'GET /api/x?email=foo&sheetId=1':
            'GET /api/x?email=$redacted&sheetId=1',
        'Cookie: session=abc': 'Cookie: $redacted',
        'code: 4821': 'code: $redacted',
      };

      for (final MapEntry(key: input, value: expected) in cases.entries) {
        expect(redactor.redactText(input), expected, reason: input);
      }
    });

    test('a quoted value is masked whole, spaces included', () {
      expect(
        redactor.redactText('{"fullName":"Test Learner"}'),
        '{"fullName":"$redacted"}',
      );
      expect(
        redactor.redactText("{'fullName': 'Test Al Learner'}"),
        "{'fullName': '$redacted'}",
      );
    });

    test('an escaped quote does not end a quoted value', () {
      const input = r'{"fullName":"Test \"Nick\" Learner","step":2}';
      expect(
        redactor.redactText(input),
        '{"fullName":"$redacted","step":2}',
      );
    });

    test('a multi-word value next to other keys keeps them readable', () {
      expect(
        redactor.redactText(
          '{"programId":"29","fullName":"Test Learner","phone":"+20 100",'
          ' "universityIds":[1,5]}',
        ),
        '{"programId":"29","fullName":"$redacted","phone":"$redacted",'
        ' "universityIds":[1,5]}',
      );
    });

    test('an unterminated quote masks the rest of the text', () {
      expect(
        redactor.redactText('name="Test Learner and more'),
        'name="$redacted',
      );
    });

    test('an unquoted value still ends at whitespace', () {
      expect(
        redactor.redactText('fullName=Test Learner later'),
        'fullName=$redacted Learner later',
      );
      expect(
        redactor.redactText('token: abc def'),
        'token: $redacted def',
      );
    });

    test('a value inside a redacted value is not scanned again', () {
      expect(
        redactor.redactText('password=a:b:c done'),
        'password=$redacted done',
      );
    });

    test('replaces document and image file names', () {
      const cases = {
        'Could not read passport.pdf from disk':
            'Could not read $redacted from disk',
        'Picked Scan.JPG': 'Picked $redacted',
        'photo.jpeg, IMG_1.heic and x.HEIF':
            '$redacted, $redacted and '
            '$redacted',
        'saved to /tmp/uploads/my_cv.docx': 'saved to /tmp/uploads/$redacted',
        'open (letter.doc) now': 'open ($redacted) now',
        'Uploaded photo.png.': 'Uploaded $redacted.',
      };

      for (final MapEntry(key: input, value: expected) in cases.entries) {
        expect(redactor.redactText(input), expected, reason: input);
      }
    });

    test('keeps diagnostics and ordinary text', () {
      const unchanged = [
        'statusCode: 500',
        'errorCode=7',
        'GET /api/Data/files',
        'status=active&sheetId=12',
        'Upload failed: please try again.',
        'ServerException(statusCode: 500)',
        'package:apply_uni_app/main.dart and notes.md',
        'https://api.example.com/api/Universities',
        'the pdf is ready',
      ];

      for (final text in unchanged) {
        expect(redactor.redactText(text), text, reason: text);
      }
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

  group('spec 007 documents (R16)', () {
    Object? fixtureData(String name) {
      final file = File('test/fixtures/api/documents/$name.json');
      final body =
          (jsonDecode(file.readAsStringSync()) as Map<String, Object?>)['body']!
              as Map<String, Object?>;
      return body['data'];
    }

    // The names and ids planted in the fixtures.
    const planted = [
      'transcript-specimen.pdf',
      'passport-specimen.jpg',
      'FAKE-DRIVE-ID-01',
      'FAKE-DRIVE-ID-02',
    ];

    void expectNonePlanted(Object? redactedValue) {
      final text = jsonEncode(redactedValue);
      for (final secret in planted) {
        expect(text, isNot(contains(secret)), reason: secret);
      }
    }

    test('driveId is masked whatever its case', () {
      final result =
          redactor.redact({
                'driveId': 'abc',
                'DriveId': 'abc',
                'driveID': 'abc',
                'driveid': 'abc',
                'status': 3,
              })!
              as Map<Object?, Object?>;

      expect(result['driveId'], redacted);
      expect(result['DriveId'], redacted);
      expect(result['driveID'], redacted);
      expect(result['driveid'], redacted);
      expect(result['status'], 3);
    });

    test('driveId in free text is masked, and a longer key is not', () {
      expect(redactor.redactText('driveId=abc123 ok'), 'driveId=$redacted ok');
      expect(redactor.redactText('"DriveId": "abc"'), '"DriveId": "$redacted"');
      expect(redactor.redactText('driveIdle=abc'), 'driveIdle=abc');
    });

    test('a Documents/mine body keeps no file name and no drive id', () {
      final data = fixtureData('mine_complete_200');

      final result = redactor.redact(data);

      expectNonePlanted(result);
      final documents =
          (result! as Map<Object?, Object?>)['documents']! as List<Object?>;
      final first = documents.first! as Map<Object?, Object?>;
      // `files` holds the names, so the whole list is masked.
      expect(first['files'], redacted);
      // What stays readable is what helps debugging.
      expect(first['type'], 'Attachment');
      expect(first['uploaded'], true);
    });

    test('an upload reply keeps no file name and no drive id', () {
      final result = redactor.redact(fixtureData('upload_passport_200'));

      expectNonePlanted(result);
      expect((result! as Map<Object?, Object?>)['type'], 'Passport');
    });

    test('a driveId inside a file object is masked, the id stays', () {
      final result =
          redactor.redact({
                'id': 18,
                'fileName': 'passport-specimen.jpg',
                'driveId': 'FAKE-DRIVE-ID-01',
              })!
              as Map<Object?, Object?>;

      expect(result['id'], 18);
      expect(result['fileName'], redacted);
      expect(result['driveId'], redacted);
    });

    test('a Content-Disposition header is masked whatever its case', () {
      const value =
          "attachment; filename=Jane Roe; filename*=UTF-8''Jane%20Roe";
      final result =
          redactor.redact({
                'content-disposition': value,
                'Content-Disposition': [value],
                'content-type': 'application/pdf',
              })!
              as Map<Object?, Object?>;

      expect(result['content-disposition'], redacted);
      expect(result['Content-Disposition'], redacted);
      expect(result['content-type'], 'application/pdf');
    });

    test('Content-Disposition in free text keeps no file name, whatever its '
        'ending', () {
      const full =
          'Content-Disposition: attachment; filename=Jane Roe; '
          "filename*=UTF-8''Jane%20Roe";
      for (final text in [
        full,
        'content-disposition=attachment; filename=scan.xyz',
        "filename*=UTF-8''passport%20Jane",
        'filename=Jane Roe passport',
      ]) {
        final result = redactor.redactText(text);
        expect(result, isNot(contains('Jane')), reason: text);
        expect(result, isNot(contains('scan.xyz')), reason: text);
        expect(result, contains(redacted), reason: text);
      }
    });

    test('the same bodies as text keep no file name and no drive id', () {
      for (final name in ['mine_complete_200', 'upload_passport_200']) {
        final text = jsonEncode(fixtureData(name));

        expectNonePlanted(redactor.redactText(text));
      }
    });

    test('file names ending webp and txt are masked in free text', () {
      final text = redactor.redactText(
        'failed on scan.WEBP and notes.txt and photo.heic in /tmp/dir',
      );

      expect(
        text,
        'failed on $redacted and $redacted and $redacted '
        'in /tmp/dir',
      );
    });
  });
}
