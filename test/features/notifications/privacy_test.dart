import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/logging/sentry_scrubber.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:apply_uni_app/features/notifications/data/models/notification_model.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_state.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_state.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/unread_badge_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../auth/auth_api_harness.dart';
import '../auth/auth_fixtures.dart';

// The privacy audit of spec 008 (FR-033, research R18). Each sentinel is
// distinctive and has the shape of nothing the redactor masks by pattern (no
// run of 8 digits, no `@`, no JWT), so finding one in a line can only mean
// it leaked, and a pass is not the redactor catching it by luck.
const String _title = 'Zq-title-sentinel-Kw';
const String _text = 'Zq-body-sentinel-Kw';
const String _address = 'cSntnlAddr:APA91bQz-sentinel_x7k';
const String _secret = 'Zq-Pass-sentinel-Kw';
const String _mail = 'zq.sentinel.student@example.com';

const List<String> _sentinels = [_title, _text, _address, _secret, _mail];

class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);

  String get text => lines.join('\n');
}

void expectNoSentinel(String text, {String? reason}) {
  for (final sentinel in _sentinels) {
    expect(text, isNot(contains(sentinel)), reason: reason ?? sentinel);
  }
}

void main() {
  group('toString shows no title, text or push address', () {
    const notification = AppNotification(
      id: 7,
      title: _title,
      body: _text,
    );

    final shown = <String, Object>{
      'AppNotification': notification,
      'NotificationsSnapshot': const NotificationsSnapshot(
        items: [notification],
        pendingReads: {7},
        status: NotificationsLoadStatus.failure,
      ),
      'NotificationModel': NotificationModel.parseList([
        {'id': 7, 'title': _title, 'content': _text, 'isRead': false},
      ]).items.single,
      'NotificationListModel': NotificationModel.parseList([
        {'id': 7, 'title': _title, 'content': _text, 'isRead': false},
        {'title': _title, 'content': _text},
      ]),
      'PushMessage': const PushMessage(
        notificationId: 7,
        title: _title,
        body: _text,
      ),
      'PushTapIntent': const PushTapIntent(notificationId: 7),
      'UnreadBadgeState': const UnreadBadgeState(count: 3),
      'NotificationsListState': const NotificationsListState(
        view: NotificationsListView.content,
        newItems: [notification],
        earlierItems: [notification],
        readDuringVisit: {7},
        message: NotificationsMessage.markReadFailed(7),
        notificationsOff: true,
        highlightId: 7,
      ),
      'NotificationsMessage': const NotificationsMessage.markReadOffline(7),
      'PrePromptState.idle': const PrePromptState.idle(),
      'PrePromptState.open': const PrePromptState.open(),
      'PrePromptState.asking': const PrePromptState.asking(),
      'LoginRequestModel': const LoginRequestModel(
        email: _mail,
        password: _secret,
        deviceToken: _address,
      ),
    };

    for (final MapEntry(:key, :value) in shown.entries) {
      test(key, () {
        expectNoSentinel(value.toString());
        // String interpolation and `$runtimeType` paths reach the same text.
        expectNoSentinel('$value');
      });
    }

    test('the state still says what it needs to debug a screen', () {
      final text = const NotificationsListState(
        view: NotificationsListView.content,
        newItems: [notification],
      ).toString();
      expect(text, contains('content'));
      expect(text, contains('new: 1'));
    });
  });

  group('the logging interceptor, on the real data sources', () {
    late _Recorder recorder;
    late AuthApiHarness api;

    setUp(() {
      recorder = _Recorder();
      api = AuthApiHarness(
        logger: AppLogger(
          redactor: const Redactor(),
          output: recorder,
        ),
      );
    });

    tearDown(() => api.dispose());

    test(
      'a list reply is logged as a count, never its titles or texts',
      () async {
        api.adapter.enqueue(
          FakeResponse.json(const {
            'success': true,
            'message': '',
            'data': [
              {'id': 1, 'title': _title, 'content': _text, 'isRead': false},
              {'id': 2, 'title': _title, 'content': _text, 'isRead': true},
            ],
          }),
        );

        final list = await NotificationsRemoteDataSource(api.client).list();

        expect(list.items, hasLength(2), reason: 'the reply was really read');
        expectNoSentinel(recorder.text);
        expect(recorder.text, contains(ApiEndpoints.notificationsList));
        expect(recorder.text, contains('<2 items>'));
      },
    );

    test('a mark-read reply is logged as its status only', () async {
      api.adapter.enqueue(
        FakeResponse.json(const {
          'success': true,
          'message': _text,
          'data': {'title': _title},
        }),
      );

      await NotificationsRemoteDataSource(api.client).markRead(7);

      expectNoSentinel(recorder.text);
      expect(recorder.text, contains(ApiEndpoints.notificationsRead));
      expect(recorder.text, contains('200'));
    });

    test('a login with a deviceToken logs the key, never the address, the '
        'email or the password', () async {
      api.adapter.enqueue(authFakeResponse('login_device_token_200'));

      await AuthRemoteDataSource(api.client).login(
        LoginRequestModel.fromParams(
          const SignInParams(email: _mail, password: _secret),
          deviceToken: _address,
        ),
      );

      // The request really carried the address: the audit is not vacuous.
      expect(
        utf8.decode(api.adapter.requestBodies.single),
        contains(_address),
      );
      expectNoSentinel(recorder.text);
      expect(recorder.text, contains(ApiEndpoints.authLogin));
      expect(recorder.text, contains('[REDACTED]'));
    });

    test('a logout body, the bare push address, is hidden whole', () async {
      api.adapter.enqueue(FakeResponse.json(null));

      await AuthRemoteDataSource(api.client).logout('the.old.token', _address);

      expect(
        utf8.decode(api.adapter.requestBodies.single),
        '"$_address"',
        reason: 'the request really carried the address',
      );
      expectNoSentinel(recorder.text);
      expect(recorder.text, contains('body: <hidden>'));
      // The token is the session's, passed by hand: redacted as a header.
      expect(recorder.text, isNot(contains('the.old.token')));
    });
  });

  group('SentryScrubber', () {
    const scrubber = SentryScrubber(Redactor());

    // Events shaped as the SDK hands them to `beforeSend`.
    SentryEvent event({
      Object? requestData,
      Object? responseData,
      Map<String, dynamic>? breadcrumbData,
      String? exceptionValue,
    }) => SentryEvent(
      eventId: SentryId.fromId('fedcbafedcbafedcbafedcbafedcbafe'),
      timestamp: DateTime.utc(2026),
      exceptions: [
        SentryException(
          type: 'StateError',
          value: exceptionValue ?? 'Bad state',
        ),
      ],
      request: SentryRequest(
        url: 'https://api.example.com/api/Auth/logout',
        method: 'POST',
        data: requestData,
        headers: const {'Authorization': 'Bearer the.old.token'},
      ),
      contexts: Contexts()
        ..response = SentryResponse(statusCode: 200, data: responseData),
      breadcrumbs: [
        Breadcrumb(message: 'notifications', data: breadcrumbData),
      ],
    );

    String scrubbed(SentryEvent input) {
      final output = scrubber.beforeSend(input, Hint());
      expect(output, isNotNull);
      return jsonEncode(output?.toJson());
    }

    test('a list reply and a logout body in the request and response are '
        'dropped', () {
      final text = scrubbed(
        event(
          requestData: '"$_address"',
          responseData: [
            {'id': 1, 'title': _title, 'content': _text},
          ],
        ),
      );

      expectNoSentinel(text);
      expect(text, contains('POST'));
      expect(text, contains('200'));
    });

    test('a login body with a deviceToken is dropped, and the key redacts '
        'wherever it shows up as data', () {
      final text = scrubbed(
        event(
          requestData: {
            'email': _mail,
            'password': _secret,
            'deviceToken': _address,
          },
          breadcrumbData: {
            'deviceToken': _address,
            'request': {'deviceToken': _address, 'email': _mail},
          },
          exceptionValue:
              'Login failed: deviceToken=$_address, '
              'email=$_mail',
        ),
      );

      expectNoSentinel(text);
      expect(text, contains('[REDACTED]'));
    });

    test('a breadcrumb for a request keeps the path and drops what it '
        'carried', () {
      final crumb = scrubber.beforeBreadcrumb(
        Breadcrumb(
          message: 'POST /api/Auth/login',
          data: {
            'url':
                'https://api.example.com/api/Auth/login?deviceToken=$_address',
            'http.query': 'deviceToken=$_address',
            'deviceToken': _address,
          },
        ),
        Hint(),
      );

      final text = jsonEncode(crumb?.toJson());
      expectNoSentinel(text);
      expect(text, contains('/api/Auth/login'));
    });
  });

  group('no print or debugPrint in lib', () {
    // Comments and the `debugPrintStack` helpers are not calls to the two
    // banned functions; the analyzer's `avoid_print` covers `print` too, this
    // also covers `debugPrint`, which the lint does not.
    final call = RegExp(r'(^|[^A-Za-z0-9_.$])(print|debugPrint)\s*\(');

    test('lib holds no call to either', () {
      final offenders = <String>[];
      for (final file in Directory('lib').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final code = lines[i].split('//').first;
          if (call.hasMatch(code)) offenders.add('${file.path}:${i + 1}');
        }
      }
      expect(offenders, isEmpty);
    });
  });
}
