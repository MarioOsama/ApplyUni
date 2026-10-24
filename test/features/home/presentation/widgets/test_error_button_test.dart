import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/test_error_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late MockErrorReporter reporter;

  setUpAll(() => registerFallbackValue(ReportLevel.warning));

  setUp(() {
    reporter = MockErrorReporter();
    when(
      () => reporter.report(
        any(),
        any(),
        level: any(named: 'level'),
        hint: any(named: 'hint'),
      ),
    ).thenAnswer((_) => Future.value());
  });

  /// Every report made so far, as `(error, stackTrace, level, hint)`.
  List<(Object, StackTrace?, ReportLevel, Map<String, Object?>?)> reports() {
    final captured = verify(
      () => reporter.report(
        captureAny(),
        captureAny(),
        level: captureAny(named: 'level'),
        hint: captureAny(named: 'hint'),
      ),
    ).captured;
    return [
      for (var i = 0; i < captured.length; i += 4)
        (
          captured[i] as Object,
          captured[i + 1] as StackTrace?,
          captured[i + 2] as ReportLevel,
          captured[i + 3] as Map<String, Object?>?,
        ),
    ];
  }

  group('TestErrorButton', () {
    testWidgets('shows the localized label in English and Arabic', (
      tester,
    ) async {
      await tester.pumpApp(TestErrorButton(reporter: reporter));
      expect(find.text('Send test error'), findsOneWidget);

      await tester.pumpApp(
        TestErrorButton(reporter: reporter),
        locale: const Locale('ar'),
      );
      expect(find.text('إرسال خطأ تجريبي'), findsOneWidget);
    });

    testWidgets('is a labelled button of at least 48 x 48', (tester) async {
      final semantics = tester.ensureSemantics();
      // Centred, so the button takes its own size rather than the screen's.
      await tester.pumpApp(Center(child: TestErrorButton(reporter: reporter)));

      final size = tester.getSize(find.byType(TestErrorButton));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(find.byType(TestErrorButton)),
        containsSemantics(
          label: 'Send test error',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('tapping it reports a test error and a simulated failed '
        'request, and nothing else', (tester) async {
      await tester.pumpApp(TestErrorButton(reporter: reporter));

      await tester.tap(find.byType(TestErrorButton));
      await tester.pump();

      final all = reports();
      expect(all, hasLength(2));

      final (error, errorStack, errorLevel, errorHint) = all.first;
      expect(error, isA<StateError>());
      // The reporter is mocked, so the planted values arrive unscrubbed;
      // scrubbing itself is tested in sentry_scrubber_test.
      final message = (error as StateError).message;
      expect(message, contains('eyJhbGciOiJIUzI1NiJ9.'));
      expect(message, contains('test.user@example.com'));
      expect(message, contains('01012345678'));
      expect(message, contains('password=Secret1'));
      expect(message, contains('passport.pdf'));
      expect(errorStack, isNotNull);
      expect(errorLevel, ReportLevel.error);
      expect(errorHint, isNull);

      final (request, requestStack, requestLevel, requestHint) = all.last;
      expect(
        request,
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500),
      );
      expect(requestStack, isNotNull);
      expect(requestLevel, ReportLevel.error);
      expect(requestHint, {
        'method': 'GET',
        'path': '/api/Data/files?sheetId=[REDACTED]',
        'status': 500,
        'exception': 'ServerException',
      });

      verifyNoMoreInteractions(reporter);
    });
  });
}
