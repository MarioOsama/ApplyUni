import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../../helpers/mocks.dart';

void main() {
  const redacted = Redactor.placeholder;

  late MockHub hub;
  late SentryErrorReporter reporter;
  final error = StateError('boom');
  final stackTrace = StackTrace.current;

  setUpAll(() => registerFallbackValue(Hint()));

  setUp(() {
    hub = MockHub();
    reporter = SentryErrorReporter(hub: hub);
    when(
      () => hub.captureException(
        any<Object?>(),
        stackTrace: any<Object?>(named: 'stackTrace'),
        hint: any(named: 'hint'),
        withScope: any(named: 'withScope'),
      ),
    ).thenAnswer((_) async => const SentryId.empty());
  });

  /// Returns the arguments of the single `captureException` call.
  List<Object?> captured() {
    return verify(
      () => hub.captureException(
        captureAny<Object?>(),
        stackTrace: captureAny<Object?>(named: 'stackTrace'),
        hint: captureAny(named: 'hint'),
        withScope: captureAny(named: 'withScope'),
      ),
    ).captured;
  }

  /// Runs the captured `withScope` callback on a real [Scope].
  Future<Scope> applyScope(Object? callback) async {
    final scope = Scope(SentryOptions());
    await (callback! as ScopeCallback)(scope);
    return scope;
  }

  test('passes the error and stack trace through', () async {
    await reporter.report(error, stackTrace);

    final args = captured();
    expect(args[0], same(error));
    expect(args[1], same(stackTrace));
  });

  test('maps ReportLevel.warning to SentryLevel.warning', () async {
    await reporter.report(error, stackTrace, level: ReportLevel.warning);

    final scope = await applyScope(captured()[3]);
    expect(scope.level, SentryLevel.warning);
  });

  test('maps ReportLevel.error to SentryLevel.error', () async {
    await reporter.report(error, stackTrace);

    final scope = await applyScope(captured()[3]);
    expect(scope.level, SentryLevel.error);
  });

  group('hint', () {
    const hint = <String, Object?>{
      'method': 'GET',
      'path': '/api/Data/files?sheetId=$redacted',
      'status': 500,
      'token': 'abc',
      'message': 'failed for a@b.com',
    };
    const expected = <String, Object?>{
      'method': 'GET',
      'path': '/api/Data/files?sheetId=$redacted',
      'status': 500,
      'token': redacted,
      'message': 'failed for $redacted',
    };

    test('is redacted before it reaches the SDK hint', () async {
      await reporter.report(error, stackTrace, hint: hint);

      final sdkHint = captured()[2]! as Hint;
      for (final MapEntry(:key, :value) in expected.entries) {
        expect(sdkHint.get(key), value, reason: key);
      }
    });

    test('is attached to the event as a redacted context', () async {
      // The SDK hint is only seen by beforeSend and event processors; a
      // context is what actually reaches Sentry.
      await reporter.report(error, stackTrace, hint: hint);

      final scope = await applyScope(captured()[3]);
      expect(scope.contexts[SentryErrorReporter.contextKey], expected);
    });

    test('is omitted when there is none', () async {
      await reporter.report(error, stackTrace);

      final args = captured();
      expect(args[2], isNull);
      final scope = await applyScope(args[3]);
      expect(
        scope.contexts.containsKey(SentryErrorReporter.contextKey),
        isFalse,
      );
    });
  });

  test('never throws when the hub fails', () async {
    when(
      () => hub.captureException(
        any<Object?>(),
        stackTrace: any<Object?>(named: 'stackTrace'),
        hint: any(named: 'hint'),
        withScope: any(named: 'withScope'),
      ),
    ).thenThrow(Exception('transport down'));

    await expectLater(reporter.report(error, stackTrace), completes);
  });

  test('defaults to the global hub, a no-op while Sentry is off', () async {
    await expectLater(SentryErrorReporter().report(error, null), completes);
  });
}
