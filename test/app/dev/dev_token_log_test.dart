import 'package:apply_uni_app/app/dev/dev_token_log.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

class _Recorder extends LogOutput {
  final List<OutputEvent> events = [];

  /// Every printed line, with the level prefix SimplePrinter adds.
  List<String> get lines => events.expand((event) => event.lines).toList();

  @override
  void output(OutputEvent event) => events.add(event);
}

/// The piece after the `len=<n> ` header of a printed line.
String _piece(String line) => line.replaceFirst(RegExp(r'^.*? len=\d+ '), '');

// Fake characters only; never a real token.
String _fakeToken(int length) =>
    List.generate(length, (i) => 'abcdefghij'[i % 10]).join();

void main() {
  late _Recorder recorder;
  late DevTokenLog log;

  setUp(() {
    recorder = _Recorder();
    log = DevTokenLog(output: recorder);
  });

  test('a 1180-character token is written as 3 lines', () {
    log.writeToken('DEV_FIREBASE_ID_TOKEN', _fakeToken(1180));

    expect(recorder.lines, hasLength(3));
  });

  test('every printed line is under 1000 characters', () {
    log.writeToken('DEV_FIREBASE_ID_TOKEN', _fakeToken(1180));

    for (final line in recorder.lines) {
      expect(line.length, lessThan(1000));
    }
  });

  test('each line carries the i/n len=1180 header', () {
    log.writeToken('DEV_FIREBASE_ID_TOKEN', _fakeToken(1180));

    final lines = recorder.lines;
    for (var i = 0; i < lines.length; i++) {
      expect(
        lines[i],
        matches('^\\[D\\] +DEV_FIREBASE_ID_TOKEN ${i + 1}/3 len=1180 '),
      );
    }
  });

  test('joining the pieces in order rebuilds the exact token', () {
    final token = _fakeToken(1180);
    log.writeToken('DEV_FIREBASE_ID_TOKEN', token);

    expect(recorder.lines.map(_piece).join(), token);
  });

  test('a 400-character token is written as 1 line', () {
    log.writeToken('DEV_FIREBASE_ID_TOKEN', _fakeToken(400));

    expect(recorder.lines, hasLength(1));
    expect(recorder.lines.single, contains('1/1 len=400 '));
  });

  test('a 401-character token is written as 2 lines', () {
    log.writeToken('DEV_FIREBASE_ID_TOKEN', _fakeToken(401));

    expect(recorder.lines, hasLength(2));
  });

  test('an empty token writes nothing', () {
    log.writeToken('DEV_FIREBASE_ID_TOKEN', '');

    expect(recorder.events, isEmpty);
  });

  test('every event is at debug level', () {
    log.writeToken('DEV_FIREBASE_ID_TOKEN', _fakeToken(1180));

    expect(recorder.events, hasLength(3));
    expect(
      recorder.events.map((event) => event.level),
      everyElement(Level.debug),
    );
  });
}
