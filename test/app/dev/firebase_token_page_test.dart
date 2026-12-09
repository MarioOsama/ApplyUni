import 'dart:async';

import 'package:apply_uni_app/app/dev/dev_token_log.dart';
import 'package:apply_uni_app/app/dev/firebase_token_page.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/fake_social_auth_service.dart';
import '../../helpers/pump_app.dart';

// A distinctive token, so finding it on screen or twice in the log can only
// mean a leak.
const String _token = 'sentinel-firebase-id-token-x7k';

/// Notes every log event in the fake service's call log, as `log`, so a test
/// can check the order against `signIn` and `signOut`, and keeps the text.
class _Recorder extends LogOutput {
  _Recorder(this._callLog);

  final List<String> _callLog;
  final List<OutputEvent> events = [];

  String get text => events.expand((event) => event.lines).join('\n');

  /// The token rebuilt from the pieces, in order.
  String get token => events
      .map((event) => event.lines.single)
      .map((line) => line.replaceFirst(RegExp(r'^.*? len=\d+ '), ''))
      .join();

  @override
  void output(OutputEvent event) {
    events.add(event);
    _callLog.add('log');
  }
}

void main() {
  late FakeSocialAuthService service;
  late _Recorder recorder;

  setUp(() {
    service = FakeSocialAuthService();
    recorder = _Recorder(service.callLog);
  });

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) => tester.pumpApp(
    FirebaseTokenPage(
      service: service,
      tokenLog: DevTokenLog(output: recorder),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );

  Finder button(String label) => find.byWidgetPredicate(
    (widget) => widget is AppButton && widget.label == label,
    description: 'AppButton "$label"',
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows a Google and an Apple button when both are available', (
    tester,
  ) async {
    await pump(tester);

    expect(button('Get a Google token'), findsOneWidget);
    expect(button('Get an Apple token'), findsOneWidget);
  });

  testWidgets('shows only Google when the phone has no Apple sign-in', (
    tester,
  ) async {
    service.available = const [SocialProvider.google];
    await pump(tester);

    expect(button('Get a Google token'), findsOneWidget);
    expect(button('Get an Apple token'), findsNothing);
  });

  testWidgets('a signed-in result logs the token at debug level, then '
      'signs out, and the page never shows it', (tester) async {
    service.queueSignedIn(idToken: _token);
    await pump(tester);

    await tapAndSettle(tester, button('Get a Google token'));

    expect(service.signInCalls, [SocialProvider.google]);
    expect(recorder.events, hasLength(1));
    expect(recorder.events.single.level, Level.debug);
    expect(
      recorder.text,
      contains('DEV_FIREBASE_ID_TOKEN 1/1 len=${_token.length} $_token'),
    );
    // The line comes before the sign-out, so the token is out before the
    // Firebase session ends.
    expect(service.callLog, ['signIn:google.com', 'log', 'signOut']);
    expect(service.signOutCalls, 1);
    expect(find.text('Token logged'), findsOneWidget);
    expect(find.textContaining(_token), findsNothing);
  });

  testWidgets('Apple runs the same way', (tester) async {
    service.queueSignedIn(provider: SocialProvider.apple, idToken: _token);
    await pump(tester);

    await tapAndSettle(tester, button('Get an Apple token'));

    expect(service.signInCalls, [SocialProvider.apple]);
    expect(recorder.events, hasLength(1));
    expect(service.callLog, ['signIn:apple.com', 'log', 'signOut']);
    expect(find.text('Token logged'), findsOneWidget);
  });

  testWidgets('cancelling shows "Cancelled" and logs nothing', (tester) async {
    service.queueCancelled();
    await pump(tester);

    await tapAndSettle(tester, button('Get a Google token'));

    expect(find.text('Cancelled'), findsOneWidget);
    expect(recorder.events, isEmpty);
    expect(service.callLog, ['signIn:google.com']);
  });

  testWidgets('a failure shows its reason and logs no token', (tester) async {
    service.queueFailed(SocialFailureReason.unavailable);
    await pump(tester);

    await tapAndSettle(tester, button('Get a Google token'));

    expect(find.text('Failed: unavailable'), findsOneWidget);
    expect(recorder.events, isEmpty);
    expect(recorder.text, isNot(contains('DEV_FIREBASE_ID_TOKEN')));
  });

  testWidgets('both buttons are disabled while a sign-in is running, and '
      'the tapped one shows its spinner', (tester) async {
    final gate = _Gate();
    service
      ..gate = gate.future
      ..queueCancelled();
    await pump(tester);

    await tester.tap(button('Get a Google token'));
    await tester.pump();

    final google = tester.widget<AppButton>(button('Get a Google token'));
    final apple = tester.widget<AppButton>(button('Get an Apple token'));
    expect(google.isLoading, isTrue);
    expect(google.onPressed, isNull);
    expect(apple.isLoading, isFalse);
    expect(apple.onPressed, isNull);

    gate.open();
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppButton>(button('Get an Apple token')).onPressed,
      isNotNull,
    );
  });

  testWidgets('a second run replaces the first status', (tester) async {
    service
      ..queueCancelled()
      ..queueSignedIn(idToken: _token);
    await pump(tester);

    await tapAndSettle(tester, button('Get a Google token'));
    expect(find.text('Cancelled'), findsOneWidget);

    await tapAndSettle(tester, button('Get a Google token'));
    expect(find.text('Cancelled'), findsNothing);
    expect(find.text('Token logged'), findsOneWidget);
    expect(recorder.events, hasLength(1));
  });

  testWidgets('fits a small screen at text scale 1.3, in Arabic too', (
    tester,
  ) async {
    service.queueSignedIn(idToken: _token);
    await pump(
      tester,
      locale: const Locale('ar'),
      size: ComponentLayout.smallSize,
      textScale: 1.3,
    );

    await tapAndSettle(tester, button('Get a Google token'));

    expect(tester.takeException(), isNull);
  });

  // A real Firebase ID token is a JWT, which AppLogger's Redactor masks; the
  // dev-only writer must keep it whole (R20, Maro's "Dev-only raw line").
  testWidgets(
    'a JWT-shaped token reaches the log line whole',
    (tester) async {
      const jwt = 'eyJhbGciOiJSUzI1NiJ9.eyJzdWIiOiJ4In0.c2lnbmF0dXJl';
      service.queueSignedIn(idToken: jwt);
      await pump(tester);

      await tapAndSettle(tester, button('Get a Google token'));

      expect(recorder.token, jwt);
    },
  );
}

class _Gate {
  final _completer = Completer<void>();
  Future<void> get future => _completer.future;
  void open() => _completer.complete();
}
