import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Expects the "[first] / [second]" count inside [within] to be drawn with
/// [first] to the left of [second], whatever the language.
///
/// It reads the paragraph's glyph boxes, so it catches what a text finder
/// cannot: in an RTL paragraph a plain "1 / 2" is stored in reading order
/// but drawn "2 / 1". The isolate marks of `ltr()` are ignored.
void expectCounterDrawnLeftToRight(
  WidgetTester tester,
  Finder within, {
  required int first,
  required int second,
}) {
  final shown = '$first / $second';
  final paragraph = tester
      .renderObjectList<RenderParagraph>(
        find.descendant(of: within, matching: find.byType(RichText)),
      )
      .firstWhere(
        (p) => withoutIsolates(p.text.toPlainText()) == shown,
        orElse: () => fail('no paragraph reads "$shown" inside $within'),
      );
  final text = paragraph.text.toPlainText();
  double left(int index) => paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: index, extentOffset: index + 1),
      )
      .single
      .left;
  final firstIndex = text.indexOf('$first');
  final secondIndex = text.lastIndexOf('$second');
  expect(
    left(firstIndex),
    lessThan(left(secondIndex)),
    reason: '"$shown" must be drawn with $first at the left of $second',
  );
}

/// Expects the "[first] / [second]" count to be drawn reversed: the check
/// above must fail on it, so the check itself is known to catch the bug.
void expectCounterDrawnRightToLeft(
  WidgetTester tester,
  Finder within, {
  required int first,
  required int second,
}) {
  expect(
    () => expectCounterDrawnLeftToRight(
      tester,
      within,
      first: first,
      second: second,
    ),
    throwsA(isA<TestFailure>()),
  );
}
