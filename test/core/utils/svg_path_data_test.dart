import 'dart:ui';

import 'package:apply_uni_app/core/utils/svg_path_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseSvgPathData', () {
    test('absolute lines and a close make a square', () {
      final path = parseSvgPathData('M0 0L10 0L10 10L0 10z');

      expect(path.getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
      expect(path.contains(const Offset(5, 5)), isTrue);
      expect(path.contains(const Offset(15, 5)), isFalse);
    });

    test('relative commands move from the current point', () {
      final path = parseSvgPathData('M10 10l5 0l0 5l-5 0z');

      expect(path.getBounds(), const Rect.fromLTRB(10, 10, 15, 15));
    });

    test('H, h, V and v set one coordinate', () {
      final path = parseSvgPathData('M1 1H5V4h-4v-3z');

      expect(path.getBounds(), const Rect.fromLTRB(1, 1, 5, 4));
    });

    test('extra pairs after a moveto are lines', () {
      final path = parseSvgPathData('M0 0 10 0 10 10z');

      expect(path.getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
      expect(path.contains(const Offset(8, 2)), isTrue);
    });

    test('a cubic curve reaches its end point and bulges to its control '
        'points', () {
      final path = parseSvgPathData('M0 0C0 10 10 10 10 0');

      final bounds = path.getBounds();
      expect(bounds.left, 0);
      expect(bounds.right, 10);
      expect(bounds.bottom, greaterThan(5));
    });

    test('c repeats implicitly, from each new current point', () {
      final path = parseSvgPathData('M0 0c0 5 5 5 5 0 0-5 5-5 5 0');

      final bounds = path.getBounds();
      expect(bounds.left, 0);
      expect(bounds.right, 10);
      expect(bounds.top, lessThan(0));
      expect(bounds.bottom, greaterThan(0));
    });

    test('s mirrors the last control point about the current point', () {
      double length(String data) => parseSvgPathData(
        data,
      ).computeMetrics().fold(0, (a, m) => a + m.length);
      final shorthand = length('M0 0c2 4 6 4 8 0s6-4 8 0');
      // The mirror of (6, 4) about (8, 0) is (10, -4): c2-4 from there.
      final spelledOut = length('M0 0c2 4 6 4 8 0c2-4 6-4 8 0');
      final unmirrored = length('M0 0c2 4 6 4 8 0c0 0 6-4 8 0');

      expect(shorthand, closeTo(spelledOut, 1e-9));
      expect(shorthand, isNot(closeTo(unmirrored, 0.1)));
    });

    test('reads numbers that run together', () {
      // `.5.5` is two numbers, and `1-2` is 1 and -2.
      final path = parseSvgPathData('M0 0l.5.5l1-2');

      expect(
        path.getBounds(),
        const Rect.fromLTRB(0, -1.5, 1.5, 0.5),
      );
    });

    test('a moveto after a close starts a new shape', () {
      final path = parseSvgPathData('M0 0h2v2h-2zM10 10h2v2h-2z');

      expect(path.getBounds(), const Rect.fromLTRB(0, 0, 12, 12));
      expect(path.contains(const Offset(1, 1)), isTrue);
      expect(path.contains(const Offset(5, 5)), isFalse);
      expect(path.contains(const Offset(11, 11)), isTrue);
    });

    test('an arc is refused rather than drawn wrong', () {
      expect(
        () => parseSvgPathData('M0 0A5 5 0 0 1 10 0'),
        throwsFormatException,
      );
    });

    test('a quadratic curve is refused', () {
      expect(() => parseSvgPathData('M0 0Q5 5 10 0'), throwsFormatException);
    });

    test('data that starts with a number is refused', () {
      expect(() => parseSvgPathData('5 5L1 1'), throwsFormatException);
    });

    test('a command with too few numbers is refused', () {
      expect(() => parseSvgPathData('M0 0L5'), throwsFormatException);
    });

    test('empty data is an empty path', () {
      expect(parseSvgPathData('').getBounds(), Rect.zero);
    });
  });
}
