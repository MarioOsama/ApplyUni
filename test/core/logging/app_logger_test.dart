import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

/// Captures every event the logger emits so tests can assert on it.
class _CapturingOutput extends LogOutput {
  final List<OutputEvent> events = [];

  String get text => events.expand((event) => event.lines).join('\n');

  @override
  void output(OutputEvent event) => events.add(event);
}

void main() {
  late _CapturingOutput output;

  setUp(() => output = _CapturingOutput());

  AppLogger buildLogger({required bool isRelease}) => AppLogger(
    redactor: const Redactor(),
    isRelease: isRelease,
    output: output,
  );

  void logEveryLevel(AppLogger logger) {
    logger
      ..debug('debug message')
      ..info('info message')
      ..warning('warning message')
      ..error('error message');
  }

  group('AppLogger', () {
    test('drops debug and info in release mode', () {
      logEveryLevel(buildLogger(isRelease: true));

      expect(
        output.events.map((event) => event.level),
        [Level.warning, Level.error],
      );
    });

    test('emits every level in debug mode', () {
      logEveryLevel(buildLogger(isRelease: false));

      expect(
        output.events.map((event) => event.level),
        [Level.debug, Level.info, Level.warning, Level.error],
      );
    });

    test('redacts personal data in messages', () {
      buildLogger(isRelease: false)
        ..info('login for sara@mail.example.com')
        ..warning('login for sara@mail.example.com');

      expect(output.text, isNot(contains('sara@mail.example.com')));
      expect(output.text, contains(Redactor.placeholder));
    });

    test('redacts personal data in errors', () {
      buildLogger(isRelease: true).error(
        'request failed',
        error: Exception('no account for sara@mail.example.com'),
        stackTrace: StackTrace.current,
      );

      expect(output.events, hasLength(1));
      expect(output.text, isNot(contains('sara@mail.example.com')));
      expect(output.text, contains('request failed'));
    });
  });
}
