import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:apply_uni_app/core/widgets/src/field_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/component_harness.dart';

const _suffixKey = Key('suffix');

/// A suffix the size the frame documents: a 48 target.
const Widget _suffix = SizedBox.square(key: _suffixKey, dimension: 48);

final Finder _box = find.descendant(
  of: find.byType(FieldFrame),
  matching: find.byWidgetPredicate(
    (w) => w is Container && w.decoration is BoxDecoration,
  ),
);

TextField _textField(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

void main() {
  testWidgets('defaults: plain text, suggestions on, no suffix', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => const FieldFrame(label: 'Email'));

    final field = _textField(tester);
    expect(field.obscureText, isFalse);
    expect(field.autocorrect, isTrue);
    expect(field.enableSuggestions, isTrue);
    expect(find.byKey(_suffixKey), findsNothing);
  });

  testWidgets('obscureText hides the text; the keyboard options pass on', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Pa55-word');
    addTearDown(controller.dispose);

    await pumpComponent(
      tester,
      (_) => FieldFrame(
        label: 'Password',
        controller: controller,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
      ),
    );

    final field = _textField(tester);
    expect(field.obscureText, isTrue);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isTrue,
    );
  });

  testWidgets('onSubmitted gets the value when the action is pressed', (
    tester,
  ) async {
    String? submitted;
    await pumpComponent(
      tester,
      (_) => FieldFrame(
        label: 'Password',
        textInputAction: TextInputAction.done,
        onSubmitted: (value) => submitted = value,
      ),
    );

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.testTextInput.receiveAction(TextInputAction.done);

    expect(submitted, 'abc');
  });

  testWidgets('the suffix sits at the end, inside the box, in LTR and RTL', (
    tester,
  ) {
    return forEachLayout(
      tester,
      (_) => const FieldFrame(label: 'Password', suffix: _suffix),
      (layout) {
        expectNoOverflow(tester);
        final box = tester.getRect(_box);
        final suffix = tester.getRect(find.byKey(_suffixKey));
        final input = tester.getRect(find.byType(TextField));

        // Inside the box, vertically centred.
        expect(box.contains(suffix.topLeft), isTrue);
        expect(box.contains(suffix.bottomRight), isTrue);
        expect(suffix.center.dy, moreOrLessEquals(box.center.dy));

        // The padding sits inside the border.
        final decoration =
            tester.widget<Container>(_box).decoration! as BoxDecoration;
        final inset =
            fieldSuffixEndInset + decoration.border!.dimensions.horizontal / 2;
        final rtl = layout.locale.languageCode == 'ar';
        if (rtl) {
          expect(suffix.right, lessThanOrEqualTo(input.left));
          expect(
            suffix.left - box.left,
            moreOrLessEquals(inset),
          );
        } else {
          expect(suffix.left, greaterThanOrEqualTo(input.right));
          expect(
            box.right - suffix.right,
            moreOrLessEquals(inset),
          );
        }
      },
    );
  });

  testWidgets('without a suffix the end padding stays s16', (tester) async {
    await pumpComponent(tester, (_) => const FieldFrame(label: 'Email'));

    final container = tester.widget<Container>(_box);
    expect(
      container.padding,
      EdgeInsetsDirectional.only(
        start: AppSpacing.s16,
        end: AppSpacing.s16,
      ),
    );
  });

  testWidgets('a suffix replaces the valid check', (tester) async {
    await pumpComponent(
      tester,
      (_) =>
          const FieldFrame(label: 'Password', isValid: true, suffix: _suffix),
    );

    expect(find.byType(Icon), findsNothing);
    expect(find.byKey(_suffixKey), findsOneWidget);
  });

  test('the suffix inset keeps a row glyph 16 from the border', () {
    // At the design size: 16 - (48 - 20) / 2 = 2. Never negative.
    expect(fieldSuffixEndInset, greaterThanOrEqualTo(0));
  });
}
