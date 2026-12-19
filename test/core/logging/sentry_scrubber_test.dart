import 'dart:convert';

import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/logging/sentry_scrubber.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  const redacted = '[REDACTED]';
  const jwt =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJzdWIiOiIxMjM0NTY3ODkwIn0'
      '.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';
  const email = 'a@b.com';
  const phone = '01012345678';
  const cookieValue = 'session=cookieSecret42';
  const fcmToken = 'fcmTokenValue';
  const fileName = 'passport.pdf';
  const userEmail = 'student@x.com';
  const userId = 'user-42';
  const ip = '10.0.0.7';
  // Fixed ids keep the test deterministic: random hex could contain a
  // planted digit run by chance.
  const traceId = 'abcdefabcdefabcdefabcdefabcdefab';
  const spanId = 'abcdefabcdefabcd';

  /// Every value that must never reach Sentry. Each one is distinctive, so
  /// finding it in the JSON can only mean it leaked.
  const plantedValues = [
    jwt,
    email,
    'sheetId=123',
    'cookieSecret42',
    'bodySecret',
    'Secret1',
    phone,
    fcmToken,
    fileName,
    userEmail,
    userId,
    ip,
    "Sara's Phone",
  ];

  late SentryScrubber scrubber;

  setUp(() => scrubber = const SentryScrubber(Redactor()));

  /// An event shaped as `beforeSend` receives it: by then the SDK has turned
  /// the throwable into [SentryEvent.exceptions] and flattened any chain.
  SentryEvent buildEvent() {
    return SentryEvent(
      eventId: SentryId.fromId('fedcbafedcbafedcbafedcbafedcbafe'),
      timestamp: DateTime.utc(2026),
      message: SentryMessage(
        'Upload failed for $email',
        template: 'Upload failed for %s, phone %s',
        params: const [email, phone],
      ),
      exceptions: [
        SentryException(
          type: 'StateError',
          value: 'Bad state: token $jwt for $email, phone $phone',
        ),
      ],
      request: SentryRequest(
        url: 'https://api.example.com/api/Data/files?email=$email&sheetId=123',
        method: 'GET',
        queryString: 'email=$email&sheetId=123',
        cookies: cookieValue,
        data: const {'password': 'Secret1', 'note': 'bodySecret'},
        headers: const {
          'Authorization': 'Bearer $jwt',
          'Cookie': cookieValue,
          'Accept': 'application/json',
        },
        env: const {'REMOTE_ADDR': ip},
      ),
      // The SDK still serialises `extra`, so it must be scrubbed and tested.
      // ignore: deprecated_member_use
      extra: const {'fcmToken': fcmToken, 'fileName': fileName, 'step': 'up'},
      contexts:
          Contexts(
              trace: SentryTraceContext(
                traceId: SentryId.fromId(traceId),
                spanId: SpanId.fromId(spanId),
                operation: 'ui.action',
              ),
              device: SentryDevice(name: "Sara's Phone", model: 'Pixel 8'),
              response: SentryResponse(
                statusCode: 500,
                bodySize: 42,
                headers: const {'Set-Cookie': cookieValue},
                data: const {'email': email},
              ),
            )
            ..['upload'] = <String, Object?>{
              'fileName': fileName,
              'fcmToken': fcmToken,
              'sizeBytes': 1024,
            }
            ..['fcmToken'] = fcmToken,
      tags: const {'email': email, 'flavor': 'prod', 'note': 'call $phone'},
      breadcrumbs: [
        Breadcrumb(
          message: 'Signed in as $email',
          category: 'auth',
          data: const {
            'email': email,
            'url': 'https://api.example.com/api/Data/files?sheetId=123',
            'screen': 'login',
          },
        ),
      ],
      user: SentryUser(id: userId, email: userEmail, ipAddress: ip),
    );
  }

  String encode(SentryEvent event) => jsonEncode(event.toJson());

  group('SentryScrubber.beforeSend', () {
    test('the test event really carries every planted value', () {
      // Guards the absence test below: a value missing here would make it
      // pass for the wrong reason.
      final json = encode(buildEvent());

      for (final value in plantedValues) {
        expect(json, contains(value), reason: value);
      }
    });

    test('no planted value survives anywhere in the event', () {
      final result = scrubber.beforeSend(buildEvent(), Hint());

      final json = encode(result!);
      for (final value in plantedValues) {
        expect(json, isNot(contains(value)), reason: value);
      }
      expect(json, contains(redacted));
    });

    test('drops the request body, cookies and env, and redacts the rest', () {
      final request = scrubber.beforeSend(buildEvent(), Hint())!.request!;

      expect(request.data, isNull);
      expect(request.cookies, isNull);
      expect(request.env, isEmpty);
      expect(request.toJson().containsKey('data'), isFalse);
      expect(request.toJson().containsKey('cookies'), isFalse);
      expect(request.headers, {
        'Authorization': redacted,
        'Accept': 'application/json',
      });
      expect(request.method, 'GET');
      final url = Uri.parse(request.url!);
      expect(url.path, '/api/Data/files');
      expect(url.queryParameters, {'email': redacted, 'sheetId': redacted});
      expect(Uri(query: request.queryString).queryParameters, {
        'email': redacted,
        'sheetId': redacted,
      });
    });

    test('redacts the message, exception values, extra and tags', () {
      final event = scrubber.beforeSend(buildEvent(), Hint())!;

      expect(event.message!.formatted, 'Upload failed for $redacted');
      expect(event.message!.params, [redacted, redacted]);
      expect(
        event.exceptions!.single.value,
        'Bad state: token $redacted for $redacted, phone $redacted',
      );
      expect(event.exceptions!.single.type, 'StateError');
      // `extra` is deprecated but still uploaded, so it is checked.
      // ignore: deprecated_member_use
      expect(event.extra, {
        'fcmToken': redacted,
        'fileName': redacted,
        'step': 'up',
      });
      expect(event.tags, {
        'email': redacted,
        'flavor': 'prod',
        'note': 'call $redacted',
      });
    });

    test('redacts custom contexts and keeps the SDK ones', () {
      final contexts = scrubber.beforeSend(buildEvent(), Hint())!.contexts;

      expect(contexts['upload'], {
        'fileName': redacted,
        'fcmToken': redacted,
        'sizeBytes': 1024,
      });
      expect(contexts['fcmToken'], redacted);
      expect(contexts.device!.model, 'Pixel 8');
      expect(contexts.device!.name, isNull);
      expect(contexts.response!.statusCode, 500);
      expect(contexts.response!.bodySize, 42);
      expect(contexts.response!.data, isNull);
      expect(contexts.response!.cookies, isNull);
      expect(contexts.response!.headers, isEmpty);
    });

    test('keeps the trace context so events stay linked to traces', () {
      final trace = scrubber.beforeSend(buildEvent(), Hint())!.contexts.trace!;

      expect(trace.traceId.toString(), traceId);
      expect(trace.spanId.toString(), spanId);
    });

    test('removes the user', () {
      expect(scrubber.beforeSend(buildEvent(), Hint())!.user, isNull);
    });

    test('redacts the breadcrumbs carried by the event', () {
      final crumb = scrubber
          .beforeSend(buildEvent(), Hint())!
          .breadcrumbs!
          .single;

      expect(crumb.message, 'Signed in as $redacted');
      expect(crumb.category, 'auth');
      expect(crumb.data!['email'], redacted);
      expect(crumb.data!['screen'], 'login');
      expect(
        Uri.parse(crumb.data!['url'] as String).queryParameters,
        {'sheetId': redacted},
      );
    });

    test(
      'redacts passwords, OTPs and file names inside free text',
      () {
        final event = SentryEvent(
          eventId: SentryId.fromId('fedcbafedcbafedcbafedcbafedcbafe'),
          timestamp: DateTime.utc(2026),
          exceptions: [
            SentryException(
              type: 'StateError',
              value: 'password=Secret1 otp=123456 file $fileName',
            ),
          ],
        );

        final json = encode(scrubber.beforeSend(event, Hint())!);

        expect(json, isNot(contains('Secret1')));
        expect(json, isNot(contains('123456')));
        expect(json, isNot(contains(fileName)));
      },
    );
  });

  test('spec 006 apply body and mine reply: no country in an event', () {
    // Research R17: `countryCode` is the student's country. The scrubber
    // delegates to the Redactor, so there is no second key list.
    const body = <String, Object?>{
      'fullName': 'Layla Hassan',
      'phone': '+201012345678',
      'countryCode': 'EG',
      'departmentId': 1,
    };
    const mine = <String, Object?>{
      'countryCode': 'JO',
      'applications': [
        {'applicationId': 6},
      ],
    };
    final event = SentryEvent(
      message: SentryMessage('apply failed: ${jsonEncode(body)}'),
      request: SentryRequest(
        url: 'https://api.example.com/api/Application/apply',
        method: 'POST',
        data: body,
      ),
      contexts: Contexts()..['mine'] = mine,
      breadcrumbs: [Breadcrumb(message: 'apply', data: body)],
    );

    final json = jsonEncode(scrubber.beforeSend(event, Hint())?.toJson());

    expect(json, isNot(contains('"EG"')));
    expect(json, isNot(contains('"JO"')));
    expect(json, isNot(contains('Layla')));
    expect(json, contains('"applicationId":6'));
    expect(json, contains('"departmentId":1'));
  });

  test('spec 003 auth bodies in an event leave no personal value', () {
    // SC-008: the sign-up and sign-in bodies, wherever an event could carry
    // them (request data, a custom context, a breadcrumb).
    const signUp = <String, Object?>{
      'email': 'layla+003@example.com',
      'userName': 'layla+003@example.com',
      'firstName': 'Layla',
      'lastName': 'Al-Sayed',
      'password': 'Pa55-word',
      'phoneNumber': '+201012345678',
      'userType': 2,
    };
    const signIn = <String, Object?>{
      'email': 'layla+003@example.com',
      'password': 'Pa55-word',
      'deviceToken': null,
    };
    final event = SentryEvent(
      message: SentryMessage('Auth/create failed: ${jsonEncode(signUp)}'),
      request: SentryRequest(
        url: 'https://api.example.com/api/Auth/create',
        method: 'POST',
        data: signUp,
      ),
      contexts: Contexts()..['auth'] = signIn,
      breadcrumbs: [Breadcrumb(message: 'login', data: signIn)],
    );
    const secrets = [
      'layla+003@example.com',
      'Layla',
      'Al-Sayed',
      'Pa55-word',
      '201012345678',
    ];
    for (final secret in secrets) {
      expect(encode(event), contains(secret), reason: secret);
    }

    final json = encode(scrubber.beforeSend(event, Hint())!);

    for (final secret in secrets) {
      expect(json, isNot(contains(secret)), reason: secret);
    }
  });

  test('spec 004 recovery bodies in an event leave no personal value', () {
    // SC-008: the reset and change-password bodies, wherever an event could
    // carry them (request data, a custom context, a breadcrumb, the message).
    const reset = <String, Object?>{
      'email': 'layla+004@example.com',
      'otp': '481516',
      'newPassword': 'N3w-Pa55word',
      'confirmPassword': 'N3w-Pa55word',
    };
    const change = <String, Object?>{
      'currentPassword': 'Old-Pa55word',
      'newPassword': 'N3w-Pa55word',
      'confirmPassword': 'N3w-Pa55word',
    };
    final event = SentryEvent(
      message: SentryMessage(
        'Auth/reset-password failed: ${jsonEncode(reset)}',
      ),
      request: SentryRequest(
        url: 'https://api.example.com/api/Auth/reset-password',
        method: 'POST',
        data: reset,
      ),
      contexts: Contexts()..['auth'] = change,
      breadcrumbs: [
        Breadcrumb(
          message: 'verify-otp',
          data: const {
            'email': 'layla+004@example.com',
            'otp': '481516',
          },
        ),
      ],
    );
    const secrets = [
      'layla+004@example.com',
      '481516',
      'N3w-Pa55word',
      'Old-Pa55word',
    ];
    for (final secret in secrets) {
      expect(encode(event), contains(secret), reason: secret);
    }

    final json = encode(scrubber.beforeSend(event, Hint())!);

    for (final secret in secrets) {
      expect(json, isNot(contains(secret)), reason: secret);
    }
  });

  test('spec 009 bodies and replies in an event leave no token, password, '
      'name, phone or message', () {
    // T077: the provider and account bodies (`idToken`, which is not a JWT
    // here, so only its key can hide it), the contact form's `message` and
    // the server's own `message` text, wherever an event could carry them.
    const socialLogin = <String, Object?>{
      'idToken': 'plain-id-token-sentinel',
      'deviceToken': 'push-address-sentinel',
    };
    const socialLink = <String, Object?>{
      'idToken': 'plain-id-token-sentinel',
      'password': 'Pa55-link-sentinel',
      'email': 'layla+009@example.com',
    };
    const create = <String, Object?>{
      'email': 'layla+009@example.com',
      'userName': 'layla+009@example.com',
      'firstName': 'Layla',
      'lastName': 'Al-Sayed',
      'phoneNumber': '+201012345678',
      'userType': 2,
      'idToken': 'plain-id-token-sentinel',
    };
    const removeAccount = <String, Object?>{
      'idToken': 'plain-id-token-sentinel',
      'password': 'Pa55-remove-sentinel',
    };
    const contact = <String, Object?>{
      'name': 'Layla Al-Sayed',
      'phone': '+201012345678',
      'message': 'Contact-message-sentinel: I want to know about a Master',
    };
    const reply = <String, Object?>{
      'success': false,
      'message': 'Server-text-sentinel: User with this phone exists',
      'messageId': 7,
      'messages': ['kept'],
    };
    final event = SentryEvent(
      message: SentryMessage('ContactUs failed: ${jsonEncode(contact)}'),
      request: SentryRequest(
        url: 'https://api.example.com/api/ContactUs/PostContactUs',
        method: 'POST',
        data: contact,
      ),
      contexts: Contexts()
        ..['login'] = socialLogin
        ..['link'] = socialLink
        ..['create'] = create
        ..['remove'] = removeAccount
        ..['reply'] = reply,
      breadcrumbs: [
        Breadcrumb(message: 'social-link', data: socialLink),
        Breadcrumb(message: 'contact', data: contact),
        Breadcrumb(message: 'reply', data: reply),
      ],
    );
    const secrets = [
      'plain-id-token-sentinel',
      'push-address-sentinel',
      'Pa55-link-sentinel',
      'Pa55-remove-sentinel',
      'layla+009@example.com',
      'Layla',
      'Al-Sayed',
      '201012345678',
      'Contact-message-sentinel',
      'Server-text-sentinel',
    ];
    for (final secret in secrets) {
      expect(encode(event), contains(secret), reason: secret);
    }

    final json = encode(scrubber.beforeSend(event, Hint())!);

    for (final secret in secrets) {
      expect(json, isNot(contains(secret)), reason: secret);
    }
    // `message` is masked exactly: its neighbours stay readable.
    expect(json, contains('"messageId":7'));
    expect(json, contains('kept'));
    expect(json, contains('"userType":2'));
  });

  test('the exact key `message` and the key `idToken` are masked on their '
      'own', () {
    const redactor = Redactor();

    expect(redactor.redact({'idToken': 'x1'}), {'idToken': redacted});
    expect(redactor.redact({'message': 'x2'}), {'message': redacted});
    expect(redactor.redact({'messageId': 'x3'}), {'messageId': 'x3'});
    expect(redactor.redact({'messages': 'x4'}), {'messages': 'x4'});
  });

  group('install id, device id and location (spec 010 FR-016)', () {
    const installId = 'install-id-sentinel';
    const uniqueId = 'device-unique-sentinel';
    const appHash = 'app-hash-sentinel';

    SentryEvent eventWith({SentryUser? user}) => SentryEvent(
      contexts: Contexts(
        // The install id comes from the native SDKs as the unknown key `id`.
        device: SentryDevice.fromJson(const {
          'id': installId,
          'device_unique_identifier': uniqueId,
          'model': 'Pixel 8',
          'arch': 'arm64',
        }),
        app: SentryApp(name: 'Apply Uni', deviceAppHash: appHash),
      ),
      user: user,
    );

    test('drops contexts.device.id, keeps the other device fields', () {
      final event = scrubber.beforeSend(eventWith(), Hint())!;
      final device = event.contexts.device!;

      expect(device.model, 'Pixel 8');
      expect(device.arch, 'arm64');
      expect(device.toJson().containsKey('id'), isFalse);
      expect(device.deviceUniqueIdentifier, isNull);
      expect(encode(event), isNot(contains(installId)));
      expect(encode(event), isNot(contains(uniqueId)));
    });

    test('drops the app device hash and keeps the app fields', () {
      final event = scrubber.beforeSend(eventWith(), Hint())!;

      expect(event.contexts.app!.name, 'Apply Uni');
      expect(event.contexts.app!.deviceAppHash, isNull);
      expect(encode(event), isNot(contains(appHash)));
    });

    test('drops the user with its id, IP address and geo', () {
      final event = scrubber.beforeSend(
        eventWith(
          user: SentryUser(
            id: installId,
            ipAddress: '203.0.113.9',
            geo: SentryGeo(city: 'Cairo', countryCode: 'EG', region: 'C'),
          ),
        ),
        Hint(),
      )!;
      final json = encode(event);

      expect(event.user, isNull);
      expect(json, isNot(contains('geo')));
      expect(json, isNot(contains('Cairo')));
      expect(json, isNot(contains('203.0.113.9')));
      expect(json, isNot(contains(installId)));
    });

    test('an event with no device or app context still passes', () {
      final event = scrubber.beforeSend(SentryEvent(), Hint());

      expect(event, isNotNull);
    });
  });

  group('SentryScrubber.beforeBreadcrumb', () {
    test('keeps a null breadcrumb null', () {
      expect(scrubber.beforeBreadcrumb(null, Hint()), isNull);
    });

    test('redacts the message and data', () {
      final crumb = scrubber.beforeBreadcrumb(
        Breadcrumb(
          message: 'Reset sent to $email',
          category: 'navigation',
          data: const {'token': 'abc', 'to': '/reset', 'phone': phone},
        ),
        Hint(),
      )!;

      expect(crumb.message, 'Reset sent to $redacted');
      expect(crumb.category, 'navigation');
      expect(crumb.data, {
        'token': redacted,
        'to': '/reset',
        'phone': redacted,
      });
    });
  });

  group('a download Content-Disposition (spec 007 FR-030)', () {
    const disposition =
        "attachment; filename=Jane Roe passport; filename*=UTF-8''Jane%20Roe";

    test('is removed from a breadcrumb, at any depth, and its text is '
        'masked', () {
      final crumb = scrubber.beforeBreadcrumb(
        Breadcrumb(
          message: 'GET file: Content-Disposition: $disposition',
          category: 'http',
          data: const {
            'Content-Disposition': disposition,
            'status_code': 200,
            'headers': {
              'content-disposition': disposition,
              'content-type': 'application/pdf',
            },
          },
        ),
        Hint(),
      )!;

      final json = jsonEncode(crumb.toJson());
      expect(json.toLowerCase(), isNot(contains('content-disposition')));
      expect(json, isNot(contains('Jane')));
      expect(crumb.data!['status_code'], 200);
      expect(crumb.data!['headers'], {'content-type': 'application/pdf'});
    });

    test('is removed from the request and response headers of an event', () {
      final event = SentryEvent(
        request: SentryRequest(
          url: 'https://api.example.com/api/Documents/file/21',
          method: 'GET',
          headers: const {
            'Content-Disposition': disposition,
            'Accept': 'application/pdf',
          },
        ),
        contexts: Contexts(
          response: SentryResponse(
            statusCode: 200,
            headers: const {'content-disposition': disposition},
          ),
        ),
      );

      final result = scrubber.beforeSend(event, Hint())!;

      expect(result.request!.headers, {'Accept': 'application/pdf'});
      final json = jsonEncode(result.toJson());
      expect(json.toLowerCase(), isNot(contains('content-disposition')));
      expect(json, isNot(contains('Jane')));
    });
  });

  group('when redaction fails', () {
    // The SDK sends the original event or breadcrumb when a callback
    // throws, so the scrubber must drop it instead.
    const failing = SentryScrubber(_ThrowingRedactor());

    test('beforeSend drops the event', () {
      expect(failing.beforeSend(buildEvent(), Hint()), isNull);
    });

    test('beforeBreadcrumb drops the breadcrumb', () {
      expect(
        failing.beforeBreadcrumb(Breadcrumb(message: email), Hint()),
        isNull,
      );
    });
  });

  test('its callbacks are assignable to the SDK options', () {
    // Fails to compile if the signatures drift from the SDK typedefs.
    final options = SentryFlutterOptions()
      ..beforeSend = scrubber.beforeSend
      ..beforeBreadcrumb = scrubber.beforeBreadcrumb;

    expect(options.beforeSend, isNotNull);
    expect(options.beforeBreadcrumb, isNotNull);
  });
}

/// A [Redactor] that always fails, to prove the scrubber fails closed.
class _ThrowingRedactor extends Redactor {
  const _ThrowingRedactor();

  @override
  String redactText(String text) => throw StateError('redaction failed');

  @override
  Object? redact(Object? value) => throw StateError('redaction failed');
}
