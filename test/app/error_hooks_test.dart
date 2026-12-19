import 'dart:ui';

import 'package:apply_uni_app/app/bootstrap.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';

void main() {
  late MockAppLogger logger;
  late MockErrorReporter reporter;
  late FlutterExceptionHandler? originalOnError;
  late FlutterExceptionHandler originalPresentError;
  late ErrorCallback? originalPlatformOnError;
  late List<FlutterErrorDetails> presented;

  setUpAll(() => registerFallbackValue(ReportLevel.warning));

  // Plain `test`s, not `testWidgets`: the widget-test binding fails a test
  // that leaves FlutterError.onError changed, and these tests change it on
  // purpose.
  setUp(() {
    originalOnError = FlutterError.onError;
    originalPresentError = FlutterError.presentError;
    originalPlatformOnError = PlatformDispatcher.instance.onError;

    // Recorded instead of printed, which keeps the test output clean and
    // shows that debug builds still present the error.
    presented = [];
    FlutterError.presentError = presented.add;

    logger = MockAppLogger();
    reporter = MockErrorReporter();
    when(
      () => reporter.report(
        any(),
        any(),
        level: any(named: 'level'),
        hint: any(named: 'hint'),
      ),
    ).thenAnswer((_) => Future.value());

    installErrorHooks(logger, reporter);
  });

  tearDown(() {
    FlutterError.onError = originalOnError;
    FlutterError.presentError = originalPresentError;
    PlatformDispatcher.instance.onError = originalPlatformOnError;
  });

  ReportLevel verifyReported(Object error, StackTrace stack) {
    final captured = verify(
      () => reporter.report(
        error,
        stack,
        level: captureAny(named: 'level'),
        hint: any(named: 'hint'),
      ),
    ).captured;
    expect(captured, hasLength(1));
    return captured.single as ReportLevel;
  }

  group('installErrorHooks', () {
    test('a Flutter error is logged at error level and reported', () {
      final error = StateError('build failed');
      final stack = StackTrace.current;
      final details = FlutterErrorDetails(exception: error, stack: stack);

      FlutterError.onError!(details);

      verify(
        () => logger.error(
          any(),
          error: error,
          stackTrace: stack,
        ),
      ).called(1);
      expect(verifyReported(error, stack), ReportLevel.error);
      // Tests run in debug mode, where Flutter's console report is kept.
      expect(presented, [details]);
    });

    test('a network image failure is a warning without its URL, never '
        'reported (spec 005 T079)', () {
      final error = NetworkImageLoadException(
        statusCode: 404,
        uri: Uri.parse('https://cdn.example.com/photos/uni-7.jpg'),
      );
      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: StackTrace.current),
      );

      final message =
          verify(() => logger.warning(captureAny())).captured.single as String;
      expect(message, contains('404'));
      expect(message, isNot(contains('example.com')));
      expect(message, isNot(contains('uni-7')));
      verifyNever(() => logger.error(any(), error: any(named: 'error')));
      verifyNever(
        () => reporter.report(
          any(),
          any(),
          level: any(named: 'level'),
          hint: any(named: 'hint'),
        ),
      );
    });

    test('after an image failure, any other Flutter error still reports '
        'once', () {
      FlutterError.onError!(
        FlutterErrorDetails(
          exception: NetworkImageLoadException(
            statusCode: 400,
            uri: Uri.parse('https://cdn.example.com/a.jpg'),
          ),
        ),
      );
      final error = StateError('layout failed');
      final stack = StackTrace.current;
      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: stack),
      );

      expect(verifyReported(error, stack), ReportLevel.error);
    });

    test('a platform error is logged, reported and marked handled', () {
      final error = StateError('unawaited future failed');
      final stack = StackTrace.current;

      final handled = PlatformDispatcher.instance.onError!(error, stack);

      expect(handled, isTrue);
      verify(
        () => logger.error(
          any(),
          error: error,
          stackTrace: stack,
        ),
      ).called(1);
      expect(verifyReported(error, stack), ReportLevel.error);
    });
  });
}
