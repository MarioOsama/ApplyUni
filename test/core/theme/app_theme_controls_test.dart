import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// The outlined field border as [OutlineInputBorder.paint] draws it: a
/// stroked rounded rect of [color] and [width], inset by half the width, so
/// its outer edge has the field radius.
///
/// Colours are compared as ARGB: [Paint] stores them as 32-bit floats, so
/// the colour read back is not `==` to the token.
PaintPattern _fieldBorder(Color color, double width) =>
    paints..something((method, arguments) {
      if (method != #drawRRect) return false;
      final rrect = arguments[0] as RRect;
      final paint = arguments[1] as Paint;
      final outerRadius = rrect.tlRadiusX + width / 2;
      return paint.style == PaintingStyle.stroke &&
          paint.color.toARGB32() == color.toARGB32() &&
          paint.strokeWidth == width &&
          rrect.tlRadius == rrect.trRadius &&
          rrect.tlRadius == rrect.blRadius &&
          rrect.tlRadius == rrect.brRadius &&
          (outerRadius - AppRadii.field.x).abs() < 1e-6;
    });

/// [child] on a Material, as a bare control would sit on a page.
Widget _onPage(Widget child) => Material(
  child: Center(child: child),
);

void main() {
  // US1 #6: a plain Material control, with no app wrapper, is already
  // on-brand. Each test reads what the control renders (its effective text
  // style, decoration or paint calls), not the ThemeData fields, and
  // compares against the tokens. Both languages, since the theme is built
  // per locale.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    final lang = locale.languageCode;

    group('plain controls in $lang', () {
      testWidgets('TextButton uses the link colour, Cairo and a pill', (
        tester,
      ) async {
        await tester.pumpApp(
          _onPage(TextButton(onPressed: () {}, child: const Text('Go'))),
          locale: locale,
        );

        final button = find.byType(TextButton);
        final style = tester
            .widget<RichText>(
              find.descendant(of: button, matching: find.byType(RichText)),
            )
            .text
            .style;
        final appText = tester.element(button).appText;

        expect(style?.color, AppColors.raspberryDeep);
        expect(style?.fontFamily, 'Cairo');
        expect(style?.fontSize, appText.buttonText.fontSize);
        expect(style?.fontWeight, appText.buttonText.fontWeight);

        final material = tester.widget<Material>(
          find.descendant(of: button, matching: find.byType(Material)),
        );
        expect(material.shape, AppRadii.pillShape);
        expect(
          tester.getSize(button).height,
          greaterThanOrEqualTo(AppSizes.minTapTarget),
        );
      });

      testWidgets('TextField uses the field tokens, resting and focused', (
        tester,
      ) async {
        // No decoration of its own, so every visual comes from the theme.
        await tester.pumpApp(_onPage(const TextField()), locale: locale);

        final field = find.byType(TextField);
        final decorator = find.byType(InputDecorator);
        final appText = tester.element(field).appText;

        // The typed text: Input style, Ink, Cairo, and a Raspberry caret.
        final editable = tester.widget<EditableText>(
          find.byType(EditableText),
        );
        expect(editable.style.fontFamily, 'Cairo');
        expect(editable.style.fontSize, appText.input.fontSize);
        expect(editable.style.color, AppColors.ink);
        expect(editable.cursorColor, AppColors.raspberry);

        // TextField hands InputDecorator its decoration after applying the
        // theme's defaults, so these are the borders it draws.
        final decoration = tester.widget<InputDecorator>(decorator).decoration;
        expect(
          decoration.enabledBorder,
          OutlineInputBorder(
            borderRadius: AppRadii.fieldBorder,
            borderSide: BorderSide(
              color: AppColors.lineStrong,
              width: AppStrokes.hairline,
            ),
          ),
        );
        expect(
          decoration.focusedBorder,
          OutlineInputBorder(
            borderRadius: AppRadii.fieldBorder,
            borderSide: BorderSide(
              color: AppColors.navy,
              width: AppStrokes.focus,
            ),
          ),
        );

        // Painted at rest: a White fill and the 1 Line Strong r14 border.
        expect(
          tester.renderObject(decorator),
          paints..path(color: AppColors.white),
        );
        expect(
          tester.renderObject(decorator),
          _fieldBorder(AppColors.lineStrong, AppStrokes.hairline),
        );

        // Focused: the border animates to 1.5 navy.
        await tester.showKeyboard(field);
        await tester.pumpAndSettle();

        expect(tester.widget<InputDecorator>(decorator).isFocused, isTrue);
        expect(
          tester.renderObject(decorator),
          _fieldBorder(AppColors.navy, AppStrokes.focus),
        );
      });

      testWidgets('Divider is a 1 Line hairline', (tester) async {
        await tester.pumpApp(_onPage(const Divider()), locale: locale);

        final line = tester.widget<Container>(
          find.descendant(
            of: find.byType(Divider),
            matching: find.byType(Container),
          ),
        );
        final border = (line.decoration as BoxDecoration?)?.border as Border?;

        expect(border?.bottom.color, AppColors.line);
        expect(border?.bottom.width, AppStrokes.hairline);
      });

      testWidgets('LinearProgressIndicator is navy on a Line track', (
        tester,
      ) async {
        // A determinate value, so the app settles.
        await tester.pumpApp(
          _onPage(const LinearProgressIndicator(value: 0.5)),
          locale: locale,
        );

        expect(
          tester.renderObject(find.byType(LinearProgressIndicator)),
          paints
            ..rect(color: AppColors.line)
            ..rect(color: AppColors.navy),
        );
      });
    });
  }
}
