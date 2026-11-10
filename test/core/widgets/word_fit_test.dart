import 'package:apply_uni_app/core/widgets/src/word_fit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _fontSize = 20.0;
const _style = TextStyle(fontSize: _fontSize);

Future<RenderBox> _pump(WidgetTester tester, String text, double width) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: width,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: WordFit(
                    key: const Key('fit'),
                    child: Text(text, style: _style, maxLines: 2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  return tester.renderObject<RenderBox>(find.byKey(const Key('fit')));
}

void main() {
  testWidgets('text that fits is laid out and drawn as it is', (tester) async {
    final fit = await _pump(tester, 'ab cd', 400);
    final paragraph = tester.renderObject<RenderParagraph>(find.byType(Text));
    expect(tester.takeException(), isNull);
    expect(fit.size.height, paragraph.size.height);
    expect(tester.getRect(find.byType(Text)).width, paragraph.size.width);
  });

  testWidgets('a word wider than the width is scaled down, whole', (
    tester,
  ) async {
    const word = 'Programmesprogrammes';
    final fit = await _pump(tester, word, 60);
    expect(tester.takeException(), isNull);
    final paragraph = tester.renderObject<RenderParagraph>(find.byType(Text));
    final scale = 60 / paragraph.getMinIntrinsicWidth(double.infinity);
    expect(scale, lessThan(1));
    // One line: laid out at the word's width, not split.
    expect(paragraph.size.height, lessThan(_fontSize * 2));
    expect(fit.size.width, moreOrLessEquals(60, epsilon: 0.01));
    expect(
      fit.size.height,
      moreOrLessEquals(paragraph.size.height * scale, epsilon: 0.01),
    );
    expect(
      tester.getRect(find.byType(Text)).width,
      moreOrLessEquals(60, epsilon: 0.01),
    );
  });

  testWidgets('dry layout and intrinsic height match the real layout', (
    tester,
  ) async {
    final fit = await _pump(tester, 'Programmesprogrammes', 60);
    final constraints = BoxConstraints.loose(const Size(60, 500));
    expect(fit.getDryLayout(constraints).width, fit.size.width);
    expect(
      fit.getMaxIntrinsicHeight(60),
      moreOrLessEquals(fit.size.height, epsilon: 0.01),
    );
    expect(
      fit.getMinIntrinsicHeight(60),
      moreOrLessEquals(fit.size.height, epsilon: 0.01),
    );
    expect(
      fit.getDryLayout(BoxConstraints.loose(const Size(400, 500))).width,
      greaterThan(60),
    );
  });
}
