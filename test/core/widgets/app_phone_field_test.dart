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
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_phone_field.dart';
import 'package:apply_uni_app/core/widgets/app_text_field.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

typedef _Sample = ({String label, String error});

const _short = <String, _Sample>{
  'en': (
    label: 'Phone number',
    error: 'Enter a phone number so the university can reach you.',
  ),
  'ar': (
    label: 'رقم الهاتف',
    error: 'أدخل رقم هاتف حتى تتمكن الجامعة من التواصل معك.',
  ),
};

const _long = <String, _Sample>{
  'en': (
    label:
        'Mobile phone number the university and your counsellor can reach '
        'you on, with WhatsApp if possible',
    error:
        'Enter a phone number so the university can reach you about your '
        'application, interviews, offers and visa appointments.',
  ),
  'ar': (
    label:
        'رقم الهاتف المحمول الذي يمكن للجامعة ولمستشارك التواصل معك عليه، '
        'ويفضل أن يكون عليه واتساب',
    error:
        'أدخل رقم هاتف حتى تتمكن الجامعة من التواصل معك بشأن طلبك والمقابلات '
        'والعروض ومواعيد التأشيرة.',
  ),
};

const _code = '+971';
const _number = '50 123 4567';

/// The longest dialling code in use, to stress the fixed 96 box.
const _longCode = '+1-268';

_Sample _sample(BuildContext context, [Map<String, _Sample> set = _short]) =>
    set[Localizations.localeOf(context).languageCode]!;

bool _isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

final Finder _field = find.byType(AppPhoneField);
final Finder _input = find.byType(EditableText);
final Finder _surface = find.descendant(
  of: _field,
  matching: find.byType(InteractiveSurface),
);

Iterable<Container> _decorated(WidgetTester tester) =>
    tester.widgetList<Container>(
      find.descendant(
        of: _field,
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.decoration is BoxDecoration,
        ),
      ),
    );

/// The code box: the decorated Container inside the surface.
final Finder _prefix = find.descendant(
  of: _surface,
  matching: find.byWidgetPredicate(
    (w) => w is Container && w.decoration is BoxDecoration,
  ),
);

/// The number's box: the decorated Container around the input.
final Finder _box = find.ancestor(
  of: _input,
  matching: find.byWidgetPredicate(
    (w) => w is Container && w.decoration is BoxDecoration,
  ),
);

/// The code box with or without a surface: the decorated Container that
/// holds the code.
final Finder _fixedBox = find.ancestor(
  of: find.text(ltr(_code)),
  matching: find.byWidgetPredicate(
    (w) => w is Container && w.decoration is BoxDecoration,
  ),
);

final Finder _chevron = find.descendant(
  of: _field,
  matching: find.byWidgetPredicate(
    (w) => w is Icon && w.icon == AppIcons.chevronDown,
  ),
);

double _opacityOf(WidgetTester tester, Finder finder) => tester
    .widgetList<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)),
    )
    .fold(1, (product, opacity) => product * opacity.opacity);

/// The resting look, built from the tokens.
void _expectResting(BoxDecoration decoration) {
  expect(decoration.color, AppColors.white);
  expect(decoration.borderRadius, AppRadii.fieldBorder);
  expect(
    decoration.border,
    Border.all(color: AppColors.lineStrong, width: AppStrokes.hairline),
  );
}

BoxDecoration _decorationOf(WidgetTester tester, Finder finder) =>
    tester.widget<Container>(finder).decoration! as BoxDecoration;

void main() {
  testWidgets('code box: 96 wide, as tall as the field, resting look, LTR '
      'code and chevron, at the start, in every layout', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppPhoneField(
        label: _sample(context).label,
        countryCode: _code,
        controller: TextEditingController(text: _number),
        onCountryCodeTap: () {},
      ),
      (layout) {
        expectNoOverflow(tester);
        expect(_decorated(tester), hasLength(2));
        final context = tester.element(_field);
        final colors = context.appColors;

        _expectResting(_decorationOf(tester, _prefix));
        final prefixRect = tester.getRect(_prefix);
        final boxRect = tester.getRect(_box);
        expect(prefixRect.width, moreOrLessEquals(AppSizes.prefixBoxWidth));
        expect(prefixRect.height, moreOrLessEquals(boxRect.height));
        expect(prefixRect.top, moreOrLessEquals(boxRect.top));
        if (layout.textScale == 1) {
          expect(prefixRect.height, moreOrLessEquals(AppSizes.fieldHeight));
        }

        // The code is isolated LTR and printed as passed.
        final code = tester.widget<Text>(
          find.descendant(of: _prefix, matching: find.byType(Text)),
        );
        expect(code.data, ltr(_code));
        expect(
          code.style,
          context.appText.input.copyWith(
            color: colors.textPrimary,
          ),
        );

        final chevron = tester.widget<Icon>(_chevron);
        expect(chevron.size, AppIconSizes.inlineSmall);
        expect(chevron.color, colors.textSecondary);
        expect(colors.textSecondary, AppColors.slate);

        // The prefix sits at the start, s8 before the number's box; the
        // chevron follows the code s4 later.
        final codeRect = tester.getRect(
          find.descendant(of: _prefix, matching: find.byType(Text)),
        );
        final chevronRect = tester.getRect(_chevron);
        if (_isRtl(layout)) {
          expect(
            prefixRect.left - boxRect.right,
            moreOrLessEquals(AppSpacing.s8),
          );
          expect(
            codeRect.left - chevronRect.right,
            moreOrLessEquals(AppSpacing.s4),
          );
        } else {
          expect(
            boxRect.left - prefixRect.right,
            moreOrLessEquals(AppSpacing.s8),
          );
          expect(
            chevronRect.left - codeRect.right,
            moreOrLessEquals(AppSpacing.s4),
          );
        }
      },
    );
  });

  testWidgets('the number stays LTR with the phone keypad in both languages', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => AppPhoneField(
        label: _sample(context).label,
        countryCode: _code,
        controller: TextEditingController(text: _number),
      ),
      (layout) {
        final editable = tester.widget<EditableText>(_input);
        expect(editable.textDirection, TextDirection.ltr);
        expect(editable.keyboardType, TextInputType.phone);
        final rtl = layout.locale.languageCode == 'ar';
        // Left to right in both languages, on the field's start side: next
        // to the code box and where the hint sits (left in en, right in ar).
        expect(editable.textAlign, rtl ? TextAlign.right : TextAlign.start);
        final paragraph = tester
            .state<EditableTextState>(_input)
            .renderEditable;
        expect(paragraph.textDirection, TextDirection.ltr);
        final inputRect = tester.getRect(_input);
        final first = paragraph.localToGlobal(
          paragraph.getLocalRectForCaret(const TextPosition(offset: 0)).topLeft,
        );
        final last = paragraph.localToGlobal(
          paragraph
              .getLocalRectForCaret(const TextPosition(offset: _number.length))
              .topRight,
        );
        expect(first.dx, lessThan(last.dx));
        if (rtl) {
          expect(last.dx, moreOrLessEquals(inputRect.right, epsilon: 2));
        } else {
          expect(first.dx, moreOrLessEquals(inputRect.left, epsilon: 1));
        }
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  testWidgets('a caller keyboard type wins over the phone keypad', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => const AppPhoneField(
        label: 'Phone',
        countryCode: _code,
        keyboardType: TextInputType.number,
      ),
    );
    expect(
      tester.widget<EditableText>(_input).keyboardType,
      TextInputType.number,
    );
  });

  testWidgets('code box: 48+ tap target, calls back, and is announced as '
      '"Select country code" with the code', (tester) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (context) => AppPhoneField(
        label: _sample(context).label,
        countryCode: _code,
        onCountryCodeTap: () => taps++,
      ),
      (layout) async {
        expectMinTapTarget(tester, _surface);
        expectLocalizedLabel(
          tester,
          _surface,
          en: '${AppLocalizationsEn().selectCountryCodeLabel}\n${ltr(_code)}',
          ar: '${AppLocalizationsAr().selectCountryCodeLabel}\n${ltr(_code)}',
        );
        final before = taps;
        await tester.tap(_surface);
        await tester.pump();
        expect(taps, before + 1);
        // The code box doesn't focus the number.
        expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isFalse);
      },
    );
  });

  testWidgets('error: only the number box turns error; the code box stays '
      'resting', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppPhoneField(
        label: _sample(context).label,
        countryCode: _code,
        errorText: _sample(context).error,
        onCountryCodeTap: () {},
      ),
      (layout) {
        expectNoOverflow(tester);
        final colors = tester.element(_field).appColors;
        _expectResting(_decorationOf(tester, _prefix));
        final box = _decorationOf(tester, _box);
        expect(box.color, colors.errorSurface);
        expect(
          box.border,
          Border.all(color: colors.errorBorder, width: AppStrokes.error),
        );
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  testWidgets('forced focus draws the focus border on the number box', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: AppPhoneField(
          label: 'Phone',
          countryCode: _code,
          onCountryCodeTap: () {},
        ),
      ),
    );
    expect(
      _decorationOf(tester, _box).border,
      Border.all(color: AppColors.navy, width: AppStrokes.focus),
    );
    _expectResting(_decorationOf(tester, _prefix));
  });

  testWidgets('code box pressed (derived): the light overlay on its r14 '
      'shape', (tester) async {
    await pumpComponent(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: AppPhoneField(
          label: 'Phone',
          countryCode: _code,
          onCountryCodeTap: () {},
        ),
      ),
    );
    final overlay =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: _surface,
                    matching: find.byWidgetPredicate(
                      (w) =>
                          w is DecoratedBox &&
                          w.position == DecorationPosition.foreground,
                    ),
                  ),
                )
                .decoration
            as ShapeDecoration;
    expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
    expect(
      overlay.shape,
      RoundedRectangleBorder(borderRadius: AppRadii.fieldBorder),
    );
  });

  testWidgets('code box focused (derived): a navy ring outside it', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: AppPhoneField(
          label: _sample(context).label,
          countryCode: _code,
          onCountryCodeTap: () {},
        ),
      ),
      (layout) {
        final ring = find.descendant(
          of: _surface,
          matching: find.byType(PositionedDirectional),
        );
        expect(ring, findsOneWidget);
        final expected = tester
            .getRect(_prefix)
            .inflate(AppStateTokens.focusRingGap);
        expect(
          tester.getRect(ring).topLeft,
          offsetMoreOrLessEquals(expected.topLeft),
        );
        expect(
          tester.getRect(ring).bottomRight,
          offsetMoreOrLessEquals(expected.bottomRight),
        );
        final shape =
            (tester
                            .widget<DecoratedBox>(
                              find.descendant(
                                of: ring,
                                matching: find.byType(DecoratedBox),
                              ),
                            )
                            .decoration
                        as ShapeDecoration)
                    .shape
                as RoundedRectangleBorder;
        expect(shape.side.width, AppStateTokens.focusRingWidth);
        expect(shape.side.color, AppColors.navy);
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  testWidgets('a phone field and a text field are equally tall in every '
      'layout', (tester) async {
    await forEachLayout(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(label: _sample(context).label),
          AppPhoneField(
            label: _sample(context).label,
            countryCode: _code,
            onCountryCodeTap: () {},
          ),
        ],
      ),
      (layout) {
        expectNoOverflow(tester);
        final boxes = find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              w.child is Row &&
              (w.child! as Row).children.first is Expanded,
        );
        expect(boxes, findsNWidgets(2));
        expect(
          tester.getSize(boxes.first).height,
          moreOrLessEquals(tester.getSize(boxes.last).height),
        );
        expect(
          tester.getSize(boxes.first).height,
          greaterThanOrEqualTo(AppSizes.minTapTarget),
        );
      },
    );
  });

  testWidgets('disabled: field and code box faded exactly once, the box '
      'inert and announced disabled', (tester) async {
    for (final locale in ComponentLayout.locales) {
      var taps = 0;
      await pumpComponent(
        tester,
        (context) => AppPhoneField(
          label: _sample(context).label,
          countryCode: _code,
          enabled: false,
          onCountryCodeTap: () => taps++,
        ),
        locale: locale,
      );
      expect(_opacityOf(tester, _prefix), AppStateTokens.disabledOpacity);
      expect(_opacityOf(tester, _box), AppStateTokens.disabledOpacity);
      // A disabled picker is still a picker: the chevron stays.
      expect(_chevron, findsOneWidget);

      await tester.tap(_surface, warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      final data = tester.getSemantics(_surface).getSemanticsData();
      expect(data.flagsCollection.hasEnabledState, isTrue);
      expect(data.flagsCollection.isEnabled, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('without onCountryCodeTap the code is fixed: full colour, no '
      'chevron, read as plain text, and a tap does nothing', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppPhoneField(
        label: _sample(context).label,
        countryCode: _code,
      ),
      (layout) async {
        expectNoOverflow(tester);
        expect(_surface, findsNothing);
        expect(_chevron, findsNothing);
        expect(_opacityOf(tester, _fixedBox), 1);
        expect(_opacityOf(tester, _box), 1);
        _expectResting(_decorationOf(tester, _fixedBox));
        expect(
          tester.getSize(_fixedBox).width,
          moreOrLessEquals(AppSizes.prefixBoxWidth),
        );
        expect(
          tester.getSize(_fixedBox).height,
          moreOrLessEquals(tester.getSize(_box).height),
        );

        final data = tester.getSemantics(_fixedBox).getSemanticsData();
        expect(data.label, ltr(_code));
        expect(data.flagsCollection.isButton, isFalse);
        expect(data.flagsCollection.hasEnabledState, isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);

        await tester.tap(_fixedBox);
        await tester.pump();
        expect(tester.widget<EditableText>(_input).focusNode.hasFocus, isFalse);
      },
    );
  });

  testWidgets('a fixed code box and a picker box are the same size, so the '
      'number box does not move', (tester) async {
    await forEachLayout(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppPhoneField(
            key: const Key('fixed'),
            label: _sample(context).label,
            countryCode: _code,
          ),
          AppPhoneField(
            key: const Key('picker'),
            label: _sample(context).label,
            countryCode: _code,
            onCountryCodeTap: () {},
          ),
        ],
      ),
      (layout) {
        Finder boxIn(String key) => find.descendant(
          of: find.byKey(Key(key)),
          matching: _fixedBox,
        );
        Finder numberIn(String key) => find.ancestor(
          of: find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(EditableText),
          ),
          matching: find.byWidgetPredicate(
            (w) => w is Container && w.decoration is BoxDecoration,
          ),
        );
        expect(tester.getSize(boxIn('fixed')), tester.getSize(boxIn('picker')));
        final fixedNumber = tester.getRect(numberIn('fixed'));
        final pickerNumber = tester.getRect(numberIn('picker'));
        expect(fixedNumber.left, moreOrLessEquals(pickerNumber.left));
        expect(fixedNumber.width, moreOrLessEquals(pickerNumber.width));
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  testWidgets('a disabled field fades a fixed code box exactly once', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => const AppPhoneField(
        label: 'Phone',
        countryCode: _code,
        enabled: false,
      ),
    );
    expect(_chevron, findsNothing);
    expect(_opacityOf(tester, _fixedBox), AppStateTokens.disabledOpacity);
    expect(_opacityOf(tester, _box), AppStateTokens.disabledOpacity);
  });

  testWidgets('no overflow with a long code, label and error', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppPhoneField(
        label: _sample(context, _long).label,
        countryCode: _longCode,
        controller: TextEditingController(text: '$_number $_number'),
        errorText: _sample(context, _long).error,
        onCountryCodeTap: () {},
      ),
      (layout) {
        expectNoOverflow(tester);
        expect(
          tester.getSize(_prefix).width,
          moreOrLessEquals(AppSizes.prefixBoxWidth),
        );
      },
    );
  });
}
