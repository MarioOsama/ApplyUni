import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/app_text_field.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:apply_uni_app/core/widgets/src/field_counter.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Sample text per language: the export's own copy, and copy far longer
/// than any screen for the overflow checks.
typedef _Sample = ({
  String label,
  String value,
  String hint,
  String helper,
  String error,
});

const _short = <String, _Sample>{
  'en': (
    label: 'Full name',
    value: 'Layla Al-Sayed',
    hint: 'As on your passport',
    helper: 'Use the name on your passport.',
    error: 'Enter a phone number so the university can reach you.',
  ),
  'ar': (
    label: 'الاسم الكامل',
    value: 'ليلى السيد',
    hint: 'كما في جواز سفرك',
    helper: 'استخدم الاسم المكتوب في جواز سفرك.',
    error: 'أدخل رقم هاتف حتى تتمكن الجامعة من التواصل معك.',
  ),
};

const _long = <String, _Sample>{
  'en': (
    label:
        'Full legal name exactly as printed on the passport you will travel '
        'with, including every middle name',
    value:
        'Layla Mariam Khadija Al-Sayed Abdelrahman Mohamed Ibrahim Hassan '
        'Mostafa',
    hint: 'As on your passport',
    helper:
        'Use the name exactly as it appears on your passport, including '
        'every middle name, because universities check it against your '
        'documents.',
    error:
        'Enter a phone number so the university can reach you about your '
        'application, interviews, offers and visa appointments, including '
        'the country code.',
  ),
  'ar': (
    label:
        'الاسم القانوني الكامل كما هو مطبوع في جواز السفر الذي ستسافر به، '
        'بما في ذلك كل الأسماء الوسطى',
    value: 'ليلى مريم خديجة السيد عبد الرحمن محمد إبراهيم حسن مصطفى',
    hint: 'كما في جواز سفرك',
    helper:
        'استخدم الاسم كما يظهر تمامًا في جواز سفرك، بما في ذلك كل الأسماء '
        'الوسطى، لأن الجامعات تطابقه مع مستنداتك.',
    error:
        'أدخل رقم هاتف حتى تتمكن الجامعة من التواصل معك بشأن طلبك والمقابلات '
        'والعروض ومواعيد التأشيرة، مع رمز الدولة.',
  ),
};

_Sample _sample(BuildContext context, [Map<String, _Sample> set = _short]) =>
    set[Localizations.localeOf(context).languageCode]!;

bool _isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

final Finder _field = find.byType(AppTextField);
final Finder _input = find.byType(EditableText);

/// The field box: the only decorated Container in the field.
final Finder _box = find.descendant(
  of: _field,
  matching: find.byWidgetPredicate(
    (w) => w is Container && w.decoration is BoxDecoration,
  ),
);

BoxDecoration _boxDecoration(WidgetTester tester) =>
    tester.widget<Container>(_box).decoration! as BoxDecoration;

Finder _textOf(String text) =>
    find.descendant(of: _field, matching: find.text(text));

Finder _icon(IconData icon) => find.descendant(
  of: _field,
  matching: find.byWidgetPredicate((w) => w is Icon && w.icon == icon),
);

/// The product of every Opacity above [finder]: what it is drawn at.
double _opacityOf(WidgetTester tester, Finder finder) => tester
    .widgetList<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)),
    )
    .fold(1, (product, opacity) => product * opacity.opacity);

/// The semantics node of the editable field.
SemanticsData _fieldNode(WidgetTester tester) =>
    tester.getSemantics(_input).getSemanticsData();

void _expectBorder(WidgetTester tester, Color color, double width) {
  final border = _boxDecoration(tester).border! as Border;
  for (final side in [border.top, border.bottom, border.left, border.right]) {
    expect(side.color, color);
    expect(side.width, width);
  }
}

void main() {
  testWidgets('default: label, box, input and caret tokens, label gap and '
      'padding mirror, in every layout', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppTextField(
        label: _sample(context).label,
        controller: TextEditingController(text: _sample(context).value),
      ),
      (layout) {
        expectNoOverflow(tester);
        final context = tester.element(_field);
        final colors = context.appColors;
        final text = context.appText;
        final sample = _sample(context);

        final label = tester.widget<Text>(_textOf(sample.label));
        expect(
          label.style,
          text.caption.copyWith(
            fontWeight: AppFontWeights.semiBold,
            color: colors.textSecondaryOnTint,
          ),
        );

        final decoration = _boxDecoration(tester);
        expect(decoration.color, AppColors.white);
        expect(decoration.borderRadius, AppRadii.fieldBorder);
        _expectBorder(tester, AppColors.lineStrong, AppStrokes.hairline);
        // The design's 52, floored at the 48 tap target on small phones.
        expect(
          tester.widget<Container>(_box).constraints?.minHeight,
          math.max(AppSizes.fieldHeight, AppSizes.minTapTarget),
        );
        expectMinTapTarget(tester, _box);
        final boxRect = tester.getRect(_box);
        expect(
          boxRect.height,
          greaterThanOrEqualTo(AppSizes.fieldHeight - precisionErrorTolerance),
        );
        if (layout.textScale == 1) {
          expect(boxRect.height, moreOrLessEquals(AppSizes.fieldHeight));
        }

        expect(
          tester.widget<TextField>(find.byType(TextField)).style,
          text.input.copyWith(color: colors.textPrimary),
        );
        expect(
          tester.widget<EditableText>(_input).cursorColor,
          AppColors.raspberry,
        );

        // Label above the box, s4 apart, on the start edge.
        final labelRect = tester.getRect(_textOf(sample.label));
        expect(boxRect.top - labelRect.bottom, moreOrLessEquals(AppSpacing.s4));
        if (_isRtl(layout)) {
          expect(labelRect.right, moreOrLessEquals(boxRect.right));
        } else {
          expect(labelRect.left, moreOrLessEquals(boxRect.left));
        }

        // The value starts s16 inside the hairline, on the start edge.
        final inputRect = tester.getRect(_input);
        final startInset = _isRtl(layout)
            ? boxRect.right - inputRect.right
            : inputRect.left - boxRect.left;
        expect(
          startInset,
          moreOrLessEquals(AppSpacing.s16 + AppStrokes.hairline),
        );

        expect(_icon(AppIcons.check), findsNothing);
        expect(_icon(AppIcons.circleAlert), findsNothing);
      },
    );
  });

  testWidgets('the inner input is bare, so the theme adds no second outline '
      'and no floating label', (tester) async {
    await pumpComponent(tester, (context) => const AppTextField(label: 'Name'));
    final decoration = tester.widget<TextField>(find.byType(TextField));
    final inner = decoration.decoration!;
    for (final border in [
      inner.border,
      inner.enabledBorder,
      inner.focusedBorder,
      inner.disabledBorder,
      inner.errorBorder,
      inner.focusedErrorBorder,
    ]) {
      expect(border, InputBorder.none);
    }
    expect(inner.filled, isFalse);
    expect(inner.labelText, isNull);
    expect(inner.helperText, isNull);
    expect(inner.errorText, isNull);
    expect(find.byType(OutlineInputBorder), findsNothing);
  });

  testWidgets('placeholder shows in Slate while empty', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppTextField(
        label: _sample(context).label,
        hint: _sample(context).hint,
      ),
      (layout) {
        final context = tester.element(_field);
        final hint = tester.widget<Text>(_textOf(_sample(context).hint));
        expect(
          hint.style?.color,
          context.appColors.textSecondary,
        );
        expect(hint.style?.fontSize, context.appText.input.fontSize);
        expect(hint.style?.fontWeight, context.appText.input.fontWeight);
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  testWidgets('placeholder on the blush error fill is Slate Dark (R6)', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => const AppTextField(
        label: 'Name',
        hint: 'As on your passport',
        errorText: 'Required',
      ),
    );
    final context = tester.element(_field);
    expect(
      tester.widget<Text>(_textOf('As on your passport')).style?.color,
      context.appColors.textSecondaryOnTint,
    );
  });

  testWidgets('tapping the box of a focused field shows the keyboard again', (
    tester,
  ) async {
    await pumpComponent(tester, (context) => const AppTextField(label: 'Name'));
    final boxRect = tester.getRect(_box);
    final padding = boxRect.topLeft + Offset(AppSpacing.s4, AppSpacing.s4);
    await tester.tapAt(padding);
    await tester.pump();
    expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isTrue);

    // As if the keyboard was dismissed with focus kept (Android back).
    tester.testTextInput.log.clear();
    await tester.tapAt(padding);
    await tester.pump();
    expect(
      tester.testTextInput.log.map((call) => call.method),
      contains('TextInput.show'),
    );
  });

  testWidgets('real focus: tapping the box, padding included, draws the navy '
      'focus border; the label stays', (tester) async {
    for (final locale in ComponentLayout.locales) {
      await pumpComponent(
        tester,
        (context) => AppTextField(label: _sample(context).label),
        locale: locale,
      );
      _expectBorder(tester, AppColors.lineStrong, AppStrokes.hairline);

      // A tap in the start padding, outside the one-line input.
      final boxRect = tester.getRect(_box);
      final inset = AppSpacing.s4;
      await tester.tapAt(
        locale.languageCode == 'ar'
            ? boxRect.topRight + Offset(-inset, inset)
            : boxRect.topLeft + Offset(inset, inset),
      );
      await tester.pump();

      expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isTrue);
      _expectBorder(tester, AppColors.navy, AppStrokes.focus);
      final context = tester.element(_field);
      expect(_textOf(_sample(context).label), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('forced focus draws the focus border without taking focus; a '
      'disabled field ignores it', (tester) async {
    for (final enabled in [true, false]) {
      await pumpComponent(
        tester,
        (context) => ForcedInteractionState(
          states: const {WidgetState.focused},
          child: AppTextField(label: 'Name', enabled: enabled),
        ),
      );
      expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isFalse);
      if (enabled) {
        _expectBorder(tester, AppColors.navy, AppStrokes.focus);
      } else {
        _expectBorder(tester, AppColors.lineStrong, AppStrokes.hairline);
      }
    }
  });

  testWidgets('a caller focus node drives the border, and swapping it moves '
      'the listener', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final node = ValueNotifier(first);
    addTearDown(node.dispose);

    await pumpComponent(
      tester,
      (context) => ValueListenableBuilder(
        valueListenable: node,
        builder: (_, focusNode, _) =>
            AppTextField(label: 'Name', focusNode: focusNode),
      ),
    );
    first.requestFocus();
    await tester.pumpAndSettle();
    _expectBorder(tester, AppColors.navy, AppStrokes.focus);

    node.value = second;
    await tester.pumpAndSettle();
    // The old node no longer drives the border.
    first.unfocus();
    await tester.pumpAndSettle();
    _expectBorder(tester, AppColors.lineStrong, AppStrokes.hairline);

    second.requestFocus();
    await tester.pumpAndSettle();
    _expectBorder(tester, AppColors.navy, AppStrokes.focus);
  });

  testWidgets('error: raspberry border on blush, bold raspberryDeep label, '
      'alert message; it replaces helper and valid', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppTextField(
        label: _sample(context).label,
        helperText: _sample(context).helper,
        errorText: _sample(context).error,
        isValid: true,
      ),
      (layout) {
        expectNoOverflow(tester);
        final context = tester.element(_field);
        final colors = context.appColors;
        final text = context.appText;
        final sample = _sample(context);

        expect(_boxDecoration(tester).color, colors.errorSurface);
        expect(colors.errorSurface, AppColors.blush);
        _expectBorder(tester, colors.errorBorder, AppStrokes.error);
        expect(colors.errorBorder, AppColors.raspberry);

        expect(
          tester.widget<Text>(_textOf(sample.label)).style,
          text.caption.copyWith(
            fontWeight: AppFontWeights.bold,
            color: AppColors.raspberryDeep,
          ),
        );
        expect(
          tester.widget<Text>(_textOf(sample.error)).style,
          text.message.copyWith(color: AppColors.raspberryDeep),
        );
        final icon = tester.widget<Icon>(_icon(AppIcons.circleAlert));
        expect(icon.size, AppIconSizes.inlineTiny);
        expect(icon.color, AppColors.raspberryDeep);

        // Error replaces helper; valid hides on error.
        expect(_textOf(sample.helper), findsNothing);
        expect(_icon(AppIcons.check), findsNothing);

        // s4 under the box; the icon leads the message, s6 before the text.
        final boxRect = tester.getRect(_box);
        final iconRect = tester.getRect(_icon(AppIcons.circleAlert));
        final messageRect = tester.getRect(_textOf(sample.error));
        final rowTop = iconRect.top < messageRect.top
            ? iconRect.top
            : messageRect.top;
        expect(rowTop - boxRect.bottom, moreOrLessEquals(AppSpacing.s4));
        if (_isRtl(layout)) {
          expect(iconRect.right, moreOrLessEquals(boxRect.right));
          expect(
            iconRect.left - messageRect.right,
            moreOrLessEquals(AppSpacing.s6),
          );
        } else {
          expect(iconRect.left, moreOrLessEquals(boxRect.left));
          expect(
            messageRect.left - iconRect.right,
            moreOrLessEquals(AppSpacing.s6),
          );
        }
      },
    );
  });

  testWidgets('focus does not override the error look', (tester) async {
    await pumpComponent(
      tester,
      (context) => const ForcedInteractionState(
        states: {WidgetState.focused},
        child: AppTextField(label: 'Name', errorText: 'Required'),
      ),
    );
    _expectBorder(tester, AppColors.raspberry, AppStrokes.error);
  });

  testWidgets('valid: a success check at the end, announced as "Valid"', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => AppTextField(
        label: _sample(context).label,
        controller: TextEditingController(text: _sample(context).value),
        isValid: true,
      ),
      (layout) {
        expectNoOverflow(tester);
        final icon = tester.widget<Icon>(_icon(AppIcons.check));
        expect(icon.size, AppIconSizes.inline);
        expect(icon.color, AppColors.success);
        _expectBorder(tester, AppColors.lineStrong, AppStrokes.hairline);

        final boxRect = tester.getRect(_box);
        final iconRect = tester.getRect(_icon(AppIcons.check));
        final inputRect = tester.getRect(_input);
        final endInset = AppSpacing.s16 + AppStrokes.hairline;
        if (_isRtl(layout)) {
          expect(iconRect.left - boxRect.left, moreOrLessEquals(endInset));
          expect(iconRect.right, lessThan(inputRect.left));
        } else {
          expect(boxRect.right - iconRect.right, moreOrLessEquals(endInset));
          expect(iconRect.left, greaterThan(inputRect.right));
        }

        expectLocalizedLabel(
          tester,
          _input,
          en: '${_short['en']!.label}\n${AppLocalizationsEn().validLabel}',
          ar: '${_short['ar']!.label}\n${AppLocalizationsAr().validLabel}',
        );
        expect(
          _fieldNode(tester).validationResult,
          SemanticsValidationResult.valid,
        );
      },
    );
  });

  testWidgets('helper (derived): caption in Slate Dark, s4 under the box', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => AppTextField(
        label: _sample(context).label,
        helperText: _sample(context).helper,
      ),
      (layout) {
        final context = tester.element(_field);
        final sample = _sample(context);
        final helper = _textOf(sample.helper);
        expect(
          tester.widget<Text>(helper).style,
          context.appText.caption.copyWith(
            color: context.appColors.textSecondaryOnTint,
          ),
        );
        expect(
          tester.getRect(helper).top - tester.getRect(_box).bottom,
          moreOrLessEquals(AppSpacing.s4),
        );
      },
    );
  });

  testWidgets('disabled (derived): faded once, not focusable, announced as '
      'disabled', (tester) async {
    for (final locale in ComponentLayout.locales) {
      await pumpComponent(
        tester,
        (context) => AppTextField(
          label: _sample(context).label,
          helperText: _sample(context).helper,
          enabled: false,
        ),
        locale: locale,
      );
      final context = tester.element(_field);
      final sample = _sample(context);
      for (final part in [
        _box,
        _textOf(sample.label),
        _textOf(sample.helper),
      ]) {
        expect(_opacityOf(tester, part), AppStateTokens.disabledOpacity);
      }

      await tester.tap(_box, warnIfMissed: false);
      await tester.pump();
      expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isFalse);
      _expectBorder(tester, AppColors.lineStrong, AppStrokes.hairline);

      final node = _fieldNode(tester);
      expect(node.flagsCollection.hasEnabledState, isTrue);
      expect(node.flagsCollection.isEnabled, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('an enabled field is not faded', (tester) async {
    await pumpComponent(tester, (context) => const AppTextField(label: 'Name'));
    expect(_opacityOf(tester, _box), 1);
  });

  testWidgets("semantics: the label is the field's own, read once; the error "
      'is its own live node and marks the field invalid', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppTextField(
        label: _sample(context).label,
        controller: TextEditingController(text: _sample(context).value),
        errorText: _sample(context).error,
      ),
      (layout) {
        final sample = _sample(tester.element(_field));
        final field = _fieldNode(tester);
        expect(field.flagsCollection.isTextField, isTrue);
        expect(field.label, sample.label);
        expect(field.validationResult, SemanticsValidationResult.invalid);
        // The visible label is excluded, so the label is announced once.
        expect(find.bySemanticsLabel(sample.label), findsOneWidget);

        final error = tester.getSemantics(_textOf(sample.error));
        expect(error.label, sample.error);
        expect(error.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  testWidgets('no overflow with long label, value, helper and error', (
    tester,
  ) async {
    for (final withError in [false, true]) {
      await forEachLayout(
        tester,
        (context) => AppTextField(
          label: _sample(context, _long).label,
          controller: TextEditingController(
            text: _sample(context, _long).value,
          ),
          helperText: _sample(context, _long).helper,
          errorText: withError ? _sample(context, _long).error : null,
          isValid: !withError,
        ),
        (layout) => expectNoOverflow(tester),
      );
    }
  });

  testWidgets('typing reaches the controller and onChanged', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    await pumpComponent(
      tester,
      (context) => AppTextField(
        label: 'Name',
        controller: controller,
        onChanged: changes.add,
        keyboardType: TextInputType.name,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],
      ),
    );
    await tester.enterText(_input, 'Layla');
    expect(controller.text, 'Layla');
    expect(changes, ['Layla']);
    final editable = tester.widget<EditableText>(_input);
    expect(editable.keyboardType, TextInputType.name);
    expect(editable.textInputAction, TextInputAction.next);
    expect(editable.autofillHints, [AutofillHints.name]);
  });

  group('input direction follows the keyboard', () {
    final ltrKeyboards = [
      TextInputType.emailAddress,
      TextInputType.url,
      TextInputType.visiblePassword,
    ];
    final ambientKeyboards = [
      TextInputType.text,
      TextInputType.name,
      TextInputType.number,
    ];

    testWidgets('email, url and password type left to right in en and ar', (
      tester,
    ) async {
      for (final type in ltrKeyboards) {
        await forEachLayout(
          tester,
          (context) => AppTextField(
            label: _sample(context).label,
            hint: 'name@example.com',
            keyboardType: type,
          ),
          (layout) {
            final editable = tester.widget<EditableText>(_input);
            expect(editable.textDirection, TextDirection.ltr);
            // The input sits on the field's start side, so the hint does too.
            expect(
              editable.textAlign,
              _isRtl(layout) ? TextAlign.right : TextAlign.start,
            );
            final boxRect = tester.getRect(_box);
            final hintRect = tester.getRect(_textOf('name@example.com'));
            if (_isRtl(layout)) {
              expect(hintRect.right, lessThanOrEqualTo(boxRect.right));
              expect(
                boxRect.right - hintRect.right,
                lessThan(boxRect.width / 4),
              );
            } else {
              expect(hintRect.left - boxRect.left, lessThan(boxRect.width / 4));
            }
            // The label keeps the app's direction.
            final labelRect = tester.getRect(
              _textOf(_sample(tester.element(_field)).label),
            );
            if (_isRtl(layout)) {
              expect(labelRect.right, moreOrLessEquals(boxRect.right));
            } else {
              expect(labelRect.left, moreOrLessEquals(boxRect.left));
            }
            expectNoOverflow(tester);
          },
        );
      }
    });

    testWidgets('text, name and number follow the ambient direction', (
      tester,
    ) async {
      for (final type in [...ambientKeyboards, null]) {
        await forEachLayout(
          tester,
          (context) => AppTextField(label: 'Name', keyboardType: type),
          (layout) {
            final editable = tester.widget<EditableText>(_input);
            expect(editable.textDirection, isNull);
            expect(editable.textAlign, TextAlign.start);
            expect(
              Directionality.of(tester.element(_input)),
              _isRtl(layout) ? TextDirection.rtl : TextDirection.ltr,
            );
          },
          layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
        );
      }
    });

    testWidgets('in ar, typing maro@ keeps the @ after maro', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpComponent(
        tester,
        (context) => AppTextField(
          label: 'البريد',
          controller: controller,
          keyboardType: TextInputType.emailAddress,
        ),
        locale: const Locale('ar'),
      );
      await tester.enterText(_input, 'maro@');
      await tester.pump();
      expect(controller.text, 'maro@');
      final editable = tester.widget<EditableText>(_input);
      expect(editable.textDirection, TextDirection.ltr);

      // In an LTR paragraph the "@" (last) lies to the right of "maro".
      final painter = TextPainter(
        text: TextSpan(text: controller.text, style: editable.style),
        textDirection: editable.textDirection,
      )..layout();
      addTearDown(painter.dispose);
      final at = painter.getOffsetForCaret(
        const TextPosition(offset: 4),
        Rect.zero,
      );
      final end = painter.getOffsetForCaret(
        const TextPosition(offset: 5),
        Rect.zero,
      );
      expect(end.dx, greaterThan(at.dx));
      expect(at.dx, greaterThan(0));
    });
  });

  group('multi-line (spec 009, CT.1)', () {
    final counter = find.byType(FieldCounter);

    // A message long enough to wrap on a 360 wide phone at 1.3.
    const longMessage =
        'Hi, I would like help choosing between two computer science '
        'programmes in Kuala Lumpur, and I need to know the fees, the '
        'intakes and what documents each university asks for.';

    testWidgets('the box is at least the text-area height, starts its text '
        'at the top and the counter reads count/max, in every layout', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Hi, I need help.');
      addTearDown(controller.dispose);
      await forEachLayout(
        tester,
        (context) => AppTextField(
          label: 'Message',
          controller: controller,
          maxLines: 5,
          maxLength: 500,
        ),
        (layout) {
          expect(
            tester.getSize(_box).height,
            greaterThanOrEqualTo(textAreaMinHeight),
          );
          final editable = tester.widget<EditableText>(_input);
          expect(editable.maxLines, 5);
          expect(editable.style.height, isNotNull);
          expect(find.text('16/500'), findsOneWidget);
          expect(counter, findsOneWidget);
          expectNoOverflow(tester);
        },
      );
    });

    testWidgets('the counter sits on the start side, left to right, with '
        'Western digits, in en and ar', (tester) async {
      final controller = TextEditingController(text: 'مرحبا');
      addTearDown(controller.dispose);
      await forEachLayout(
        tester,
        (context) => AppTextField(
          label: 'Message',
          controller: controller,
          maxLines: 4,
          maxLength: 500,
        ),
        (layout) {
          final text = tester.widget<Text>(find.text('5/500'));
          expect(text.data, matches(RegExp(r'^[0-9]+/[0-9]+$')));
          final directionality = tester.widget<Directionality>(
            find
                .ancestor(
                  of: find.text('5/500'),
                  matching: find.byType(Directionality),
                )
                .first,
          );
          expect(directionality.textDirection, TextDirection.ltr);

          final box = tester.getRect(_box);
          final count = tester.getRect(find.text('5/500'));
          if (_isRtl(layout)) {
            expect(count.right, closeTo(box.right, 0.5));
          } else {
            expect(count.left, closeTo(box.left, 0.5));
          }
        },
        layouts: [
          for (final layout in ComponentLayout.all)
            if (layout.size.width == 360) layout,
          for (final layout in ComponentLayout.all)
            if (layout.size.width == 402) layout,
        ],
      );
    });

    testWidgets('the counter follows typing, and maxLength is enforced', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpComponent(
        tester,
        (context) => AppTextField(
          label: 'Message',
          controller: controller,
          maxLines: 4,
          maxLength: 10,
        ),
      );
      expect(find.text('0/10'), findsOneWidget);

      await tester.enterText(_input, 'abcd');
      await tester.pump();
      expect(find.text('4/10'), findsOneWidget);

      await tester.enterText(_input, 'abcdefghijklmnop');
      await tester.pump();
      expect(controller.text, 'abcdefghij');
      expect(find.text('10/10'), findsOneWidget);
    });

    testWidgets('without a controller the counter still counts', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) =>
            const AppTextField(label: 'Message', maxLines: 4, maxLength: 20),
      );

      await tester.enterText(_input, 'hello');
      await tester.pump();

      expect(find.text('5/20'), findsOneWidget);
    });

    testWidgets('a long message wraps inside the box at 1.3 in both '
        'languages and the box grows', (tester) async {
      final controller = TextEditingController(text: longMessage * 2);
      addTearDown(controller.dispose);
      await forEachLayout(
        tester,
        (context) => AppTextField(
          label: 'Message',
          controller: controller,
          maxLines: null,
          maxLength: 500,
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(
            tester.getSize(_box).height,
            greaterThan(textAreaMinHeight),
          );
          expect(
            tester.getSize(_box).width,
            lessThanOrEqualTo(layout.size.width),
          );
        },
      );
    });

    testWidgets('an error takes the counter line; the limit still holds', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) => const AppTextField(
          label: 'Message',
          maxLines: 4,
          maxLength: 500,
          errorText: 'Write a message',
        ),
      );

      expect(counter, findsNothing);
      expect(find.text('Write a message'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).maxLength, 500);
    });

    testWidgets('the placeholder shows at the top while empty', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) => const AppTextField(
          label: 'Message',
          hint: 'How can we help?',
          maxLines: 4,
          maxLength: 500,
        ),
      );

      final hint = tester.getRect(_textOf('How can we help?'));
      final box = tester.getRect(_box);
      expect(hint.top - box.top, lessThan(textAreaMinHeight / 3));
    });

    testWidgets('the field exposes its label and the whole box is a tap '
        'target', (tester) async {
      await pumpComponent(
        tester,
        (context) =>
            const AppTextField(label: 'Message', maxLines: 4, maxLength: 500),
      );

      expect(_fieldNode(tester).label, contains('Message'));
      expect(
        tester.getSize(_box).height,
        greaterThanOrEqualTo(AppSizes.minTapTarget),
      );
    });

    testWidgets('a single-line field never shows a counter, even with '
        'maxLength', (tester) async {
      await pumpComponent(
        tester,
        (context) => const AppTextField(label: 'Name', maxLength: 100),
      );

      expect(counter, findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).maxLength, 100);
    });
  });

  group('locked (spec 009, A.17)', () {
    testWidgets('a Ghost box with secondary text and a lock, not faded, in '
        'en and ar at 360 x 640 @1.3', (tester) async {
      await forEachLayout(
        tester,
        (context) => const AppTextField(
          label: 'Email',
          locked: true,
          helperText: 'From your Google account. You can’t change it here.',
          keyboardType: TextInputType.emailAddress,
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(_boxDecoration(tester).color, AppColors.ghost);
          expect(_icon(AppIcons.lock), findsOneWidget);
          expect(_opacityOf(tester, _icon(AppIcons.lock)), 1);
          final editable = tester.widget<EditableText>(_input);
          expect(editable.readOnly, isTrue);
          expect(editable.focusNode.canRequestFocus, isFalse);
          expect(editable.style.color, isNot(AppColors.navy));
        },
        layouts: [
          for (final layout in ComponentLayout.all)
            if (layout.size.width == 360) layout,
        ],
      );
    });

    testWidgets('it shows its value, is read only for screen readers and a '
        'tap does not focus it', (tester) async {
      final controller = TextEditingController(text: 'layla@gmail.com');
      addTearDown(controller.dispose);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpComponent(
        tester,
        (context) => AppTextField(
          label: 'Email',
          controller: controller,
          focusNode: focus,
          locked: true,
        ),
      );

      await tester.tap(_box);
      await tester.pump();

      expect(find.text('layla@gmail.com'), findsOneWidget);
      expect(focus.hasFocus, isFalse);
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel(RegExp('Email')), findsWidgets);
      expect(_fieldNode(tester).flagsCollection.isReadOnly, isTrue);
      handle.dispose();
    });

    testWidgets('an ordinary field is not locked: white, no lock', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) => const AppTextField(label: 'Email'),
      );

      expect(_boxDecoration(tester).color, AppColors.white);
      expect(_icon(AppIcons.lock), findsNothing);
      expect(tester.widget<EditableText>(_input).readOnly, isFalse);
    });

    testWidgets('typed text does not change it', (tester) async {
      final controller = TextEditingController(text: 'layla@gmail.com');
      addTearDown(controller.dispose);
      await pumpComponent(
        tester,
        (context) => AppTextField(
          label: 'Email',
          controller: controller,
          locked: true,
        ),
      );

      await tester.enterText(_input, 'other@example.com');

      expect(controller.text, 'layla@gmail.com');
    });
  });
}
