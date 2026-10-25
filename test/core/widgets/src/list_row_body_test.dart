import 'package:apply_uni_app/core/widgets/src/list_row_body.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// ListRowBody's rule with exact, made-up geometry: blocks instead of text,
// so every width the rule computes is known in advance. The row tests in
// app_list_row_test.dart check the same rule with the real tokens and
// fonts.

const double _gap = 10;
const double _unit = 10;

const _textsKey = Key('texts');
const _trailingKey = Key('trailing');

/// Stands in for wrapping text: [count] blocks [_unit] square, so its
/// longest "word" is [_unit] and its height grows as its width shrinks.
Widget _words(int count, {Key? key}) => Wrap(
  key: key,
  children: [
    for (var i = 0; i < count; i++) const SizedBox.square(dimension: _unit),
  ],
);

/// Stands in for a two-word price: 50 then 150 wide. Natural 200, longest
/// word 150; below 200 it wraps to 150 wide, two lines.
Widget _price() => const Wrap(
  key: _trailingKey,
  children: [
    SizedBox(width: 5 * _unit, height: _unit),
    SizedBox(width: 15 * _unit, height: _unit),
  ],
);

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  required Widget trailing,
  bool trailingShrinks = false,
  TextDirection direction = TextDirection.ltr,
  int words = 8,
  bool intrinsicHeight = false,
}) {
  Widget body = ListRowBody(
    texts: _words(words, key: _textsKey),
    trailing: trailing,
    gap: _gap,
    trailingShrinks: trailingShrinks,
  );
  if (intrinsicHeight) body = IntrinsicHeight(child: body);
  return tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(width: width, child: body),
      ),
    ),
  );
}

Rect _rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

void main() {
  testWidgets('a trailing that fits takes its natural width; the texts get '
      'the rest', (tester) async {
    await _pump(tester, width: 300, trailing: _price());
    expect(_rect(tester, _trailingKey).width, 200);
    expect(_rect(tester, _textsKey).width, 300 - _gap - 200);
  });

  testWidgets('a badge yields down to the texts longest word', (tester) async {
    // A fixed 250 block that, like the badge, can be squeezed.
    await _pump(
      tester,
      width: 200,
      trailingShrinks: true,
      trailing: const SizedBox(key: _trailingKey, width: 250, height: _unit),
    );
    expect(_rect(tester, _textsKey).width, _unit);
    expect(_rect(tester, _trailingKey).width, 200 - _gap - _unit);
  });

  testWidgets('a price wraps between words but keeps its longest word, even '
      'past the texts floor', (tester) async {
    await _pump(tester, width: 200, trailing: _price());
    // Cap 180 (200 - gap - one unit): the price wraps to 150 wide, and the
    // texts get the rest, more than the cap left them.
    expect(_rect(tester, _trailingKey).width, 150);
    expect(_rect(tester, _textsKey).width, 200 - _gap - 150);

    // 160 leaves 150 - one unit beside the floor: the price keeps 150 and
    // the texts get less than their longest word.
    await _pump(tester, width: 160, trailing: _price());
    expect(_rect(tester, _trailingKey).width, 150);
    expect(_rect(tester, _textsKey).width, 0);

    // Narrower than the price's longest word: capped at the row.
    await _pump(tester, width: 100, trailing: _price());
    expect(_rect(tester, _trailingKey).width, 100 - _gap);
  });

  testWidgets('centres both vertically and mirrors in RTL', (tester) async {
    for (final direction in TextDirection.values) {
      await _pump(
        tester,
        width: 200,
        words: 2,
        direction: direction,
        trailing: _price(),
      );
      final body = tester.getRect(find.byType(ListRowBody));
      final texts = _rect(tester, _textsKey);
      final trailing = _rect(tester, _trailingKey);
      // The price wraps to two lines; the one-line texts centre on it.
      expect(body.height, 2 * _unit);
      expect(texts.center.dy, body.center.dy);
      expect(trailing.center.dy, body.center.dy);
      if (direction == TextDirection.ltr) {
        expect(texts.left, body.left);
        expect(trailing.right, body.right);
      } else {
        expect(texts.right, body.right);
        expect(trailing.left, body.left);
      }
    }
  });

  testWidgets('intrinsic height matches the real layout, using the width '
      'the trailing really took', (tester) async {
    // The price wraps to 150, so the texts get 40 (four per line, two
    // lines) rather than the 10 the cap alone would leave (eight lines).
    await _pump(tester, width: 200, trailing: _price());
    final real = tester.getSize(find.byType(ListRowBody));
    expect(real.height, 2 * _unit);

    await _pump(tester, width: 200, trailing: _price(), intrinsicHeight: true);
    expect(tester.getSize(find.byType(ListRowBody)), real);

    final box = tester.renderObject<RenderBox>(find.byType(ListRowBody));
    expect(box.getMinIntrinsicHeight(200), real.height);
    expect(box.getMaxIntrinsicHeight(200), real.height);
    expect(box.getDryLayout(const BoxConstraints(maxWidth: 200)), real);
  });

  testWidgets('intrinsic widths: texts and trailing side by side', (
    tester,
  ) async {
    await _pump(tester, width: 300, trailing: _price());
    final box = tester.renderObject<RenderBox>(find.byType(ListRowBody));
    expect(box.getMaxIntrinsicWidth(double.infinity), 8 * _unit + _gap + 200);
    expect(box.getMinIntrinsicWidth(double.infinity), _unit + _gap + 150);

    await _pump(
      tester,
      width: 300,
      trailingShrinks: true,
      trailing: _price(),
    );
    final shrinking = tester.renderObject<RenderBox>(
      find.byType(ListRowBody),
    );
    expect(shrinking.getMinIntrinsicWidth(double.infinity), _unit + _gap);
  });

  testWidgets('updates when the gap, direction or shrinking changes', (
    tester,
  ) async {
    await _pump(tester, width: 300, trailing: _price());
    final body = tester.renderObject<RenderListRowBody>(
      find.byType(ListRowBody),
    );
    expect(body.gap, _gap);
    expect(body.trailingShrinks, isFalse);
    expect(body.textDirection, TextDirection.ltr);

    await _pump(
      tester,
      width: 300,
      trailing: _price(),
      trailingShrinks: true,
      direction: TextDirection.rtl,
    );
    expect(body.trailingShrinks, isTrue);
    expect(body.textDirection, TextDirection.rtl);
    expect(
      _rect(tester, _trailingKey).left,
      tester.getRect(find.byType(ListRowBody)).left,
    );
  });
}
