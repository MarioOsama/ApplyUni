import 'package:apply_uni_app/core/utils/written_day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('writtenDay', () {
    test('keeps the written day with a +02:00 offset', () {
      expect(
        writtenDay('2026-11-25T13:09:08.9225517+02:00'),
        DateTime(2026, 11, 25),
      );
    });

    test('a time near midnight, with an offset, keeps its day', () {
      // As UTC this instant is 24 November 22:30; the written day is 25.
      expect(writtenDay('2026-11-25T00:30:00+02:00'), DateTime(2026, 11, 25));
      expect(writtenDay('2026-11-25T23:59:59-05:00'), DateTime(2026, 11, 25));
    });

    test('no offset', () {
      expect(writtenDay('2026-11-25T13:09:08.9225517'), DateTime(2026, 11, 25));
    });

    test('Z', () {
      expect(writtenDay('2026-11-25T23:30:00Z'), DateTime(2026, 11, 25));
    });

    test('date only', () {
      expect(writtenDay('2026-11-25'), DateTime(2026, 11, 25));
    });

    test('is a local midnight', () {
      final day = writtenDay('2026-11-25T13:09:08+02:00');
      expect(day?.isUtc, isFalse);
      expect(day?.hour, 0);
      expect(day?.minute, 0);
    });

    test('null gives null', () {
      expect(writtenDay(null), isNull);
    });

    test('garbage gives null', () {
      expect(writtenDay(''), isNull);
      expect(writtenDay('yesterday'), isNull);
      expect(writtenDay('25/11/2026'), isNull);
      expect(writtenDay('2026-11'), isNull);
      expect(writtenDay('20261125'), isNull);
    });

    test('an impossible date gives null', () {
      expect(writtenDay('2026-02-30'), isNull);
      expect(writtenDay('2026-13-01'), isNull);
      expect(writtenDay('2026-00-10'), isNull);
    });
  });
}
