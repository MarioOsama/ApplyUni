import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/app_password_field.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

final Finder _field = find.byType(AppPasswordField);
final Finder _eye = find.descendant(
  of: _field,
  matching: find.byType(InteractiveSurface),
);

Finder _icon(IconData icon) => find.descendant(
  of: _field,
  matching: find.byWidgetPredicate((w) => w is Icon && w.icon == icon),
);

TextField _textField(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

/// The product of every Opacity above [finder]: what it is drawn at.
double _opacityOf(WidgetTester tester, Finder finder) => tester
    .widgetList<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)),
    )
    .fold(1, (product, opacity) => product * opacity.opacity);

void main() {
  testWidgets('starts hidden; the eye shows and hides the password', (
    tester,
  ) async {
    final controller = TextEditingController(text: ' Pa55 word ');
    addTearDown(controller.dispose);
    await pumpComponent(
      tester,
      (_) => AppPasswordField(label: 'Password', controller: controller),
    );

    expect(_textField(tester).obscureText, isTrue);
    expect(_icon(AppIcons.eye), findsOneWidget);

    await tester.tap(_eye);
    await tester.pump();
    expect(_textField(tester).obscureText, isFalse);
    expect(_icon(AppIcons.eyeOff), findsOneWidget);

    await tester.tap(_eye);
    await tester.pump();
    expect(_textField(tester).obscureText, isTrue);
    // Never trimmed: the value is exactly what was typed.
    expect(controller.text, ' Pa55 word ');
  });

  testWidgets('no autocorrect, no suggestions, LTR input, value as typed', (
    tester,
  ) async {
    final changes = <String>[];
    String? submitted;
    await pumpComponent(
      tester,
      (_) => AppPasswordField(
        label: 'Password',
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.password],
        onChanged: changes.add,
        onSubmitted: (value) => submitted = value,
      ),
      locale: const Locale('ar'),
    );

    final field = _textField(tester);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    expect(field.textDirection, TextDirection.ltr);
    expect(field.autofillHints, [AutofillHints.password]);

    await tester.enterText(find.byType(TextField), '  x1 ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(changes.last, '  x1 ');
    expect(submitted, '  x1 ');
  });

  testWidgets('CTS: no overflow, 48 eye target, localized eye labels', (
    tester,
  ) {
    return forEachLayout(
      tester,
      (_) => const AppPasswordField(
        label: 'Password',
        helperText: 'At least 6 characters',
      ),
      (layout) async {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, _eye);
        expectLocalizedLabel(
          tester,
          _eye,
          en: AppLocalizationsEn().authShowPassword,
          ar: AppLocalizationsAr().authShowPassword,
        );

        await tester.tap(_eye);
        await tester.pump();
        expectLocalizedLabel(
          tester,
          _eye,
          en: AppLocalizationsEn().authHidePassword,
          ar: AppLocalizationsAr().authHidePassword,
        );

        // The eye is on the end side: right in LTR, left in RTL.
        final box = tester.getRect(_field);
        final eye = tester.getCenter(_eye);
        final rtl = layout.locale.languageCode == 'ar';
        expect(eye.dx < box.center.dx, rtl);
      },
    );
  });

  testWidgets('long error text wraps without overflow at 360 x 640 x 1.3', (
    tester,
  ) {
    return forEachLayout(
      tester,
      (_) => const AppPasswordField(
        label: 'A very long password label that keeps going past the edge',
        errorText:
            'Use at least 6 characters, mixing letters and numbers, so the '
            'password is hard to guess and easy for you to remember.',
      ),
      (_) => expectNoOverflow(tester),
    );
  });

  testWidgets('an error shows its message and marks the field invalid', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => const AppPasswordField(
        label: 'Password',
        helperText: 'At least 6 characters',
        errorText: 'Use at least 6 characters.',
      ),
    );

    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsNothing);
    final node = tester.getSemantics(
      find.descendant(
        of: _field,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Password',
        ),
      ),
    );
    expect(
      node.getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    semantics.dispose();
  });

  testWidgets('disabled: faded once, eye silent and not tappable', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => const AppPasswordField(label: 'Password', enabled: false),
    );

    expect(_eye, findsNothing);
    expect(_textField(tester).enabled, isFalse);
    expect(
      _opacityOf(tester, _icon(AppIcons.eye)),
      AppStateTokens.disabledOpacity,
    );

    await tester.tap(_icon(AppIcons.eye), warnIfMissed: false);
    await tester.pump();
    expect(_textField(tester).obscureText, isTrue);
  });
}
