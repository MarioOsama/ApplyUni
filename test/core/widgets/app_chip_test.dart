import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_chip.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Every look the export draws.
enum _Variant { mdOn, mdOff, smOn, smOff, tag, tagNeutral }

extension on _Variant {
  bool get isFilter => switch (this) {
    _Variant.tag || _Variant.tagNeutral => false,
    _ => true,
  };

  bool get selected => this == _Variant.mdOn || this == _Variant.smOn;
}

/// Sample labels per language: a short one as in the export, and one far
/// longer than any screen, to force the ellipsis.
const _short = {'en': 'Diploma', 'ar': 'دبلوم'};
const _long = {
  'en':
      'Postgraduate diploma in international business administration and '
      'management, part time',
  'ar':
      'دبلوم الدراسات العليا في إدارة الأعمال الدولية والإدارة، بدوام جزئي '
      'مع التدريب العملي',
};

String _sample(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

Key _keyOf(_Variant variant) => ValueKey(variant);

Widget _chip(
  BuildContext context,
  _Variant variant, {
  Map<String, String> samples = _short,
  ValueChanged<bool>? onSelected,
  bool enabled = true,
}) {
  final label = _sample(context, samples);
  final key = _keyOf(variant);
  final callback = enabled ? onSelected ?? (_) {} : null;
  return switch (variant) {
    _Variant.mdOn => AppChip.md(
      key: key,
      label: label,
      selected: true,
      onSelected: callback,
    ),
    _Variant.mdOff => AppChip.md(
      key: key,
      label: label,
      selected: false,
      onSelected: callback,
    ),
    _Variant.smOn => AppChip.sm(
      key: key,
      label: label,
      selected: true,
      onSelected: callback,
    ),
    _Variant.smOff => AppChip.sm(
      key: key,
      label: label,
      selected: false,
      onSelected: callback,
    ),
    _Variant.tag => AppChip.tag(key: key, label: label),
    _Variant.tagNeutral => AppChip.tagNeutral(key: key, label: label),
  };
}

Widget _all(
  BuildContext context, {
  Map<String, String> samples = _short,
  bool enabled = true,
  Iterable<_Variant> variants = _Variant.values,
}) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    for (final variant in variants)
      _chip(context, variant, samples: samples, enabled: enabled),
  ],
);

/// The tokens each variant must draw, read from the live theme.
typedef _Expected = ({
  Color? fill,
  BoxBorder? border,
  BorderRadius radius,
  TextStyle style,
  double minHeight,
  double paddingX,
});

_Expected _expected(BuildContext context, _Variant variant) {
  final text = context.appText;
  final hairline = Border.all(
    color: AppColors.lineStrong,
    width: AppStrokes.hairline,
  );
  return switch (variant) {
    _Variant.mdOn => (
      fill: AppColors.navy,
      border: null,
      radius: AppRadii.pillBorder,
      style: text.chipMdSelected.copyWith(color: AppColors.white),
      minHeight: AppSizes.chipMd,
      paddingX: AppSpacing.s18,
    ),
    _Variant.mdOff => (
      fill: AppColors.white,
      border: hairline,
      radius: AppRadii.pillBorder,
      style: text.chipMd.copyWith(color: AppColors.navy),
      minHeight: AppSizes.chipMd,
      paddingX: AppSpacing.s18,
    ),
    _Variant.smOn => (
      fill: AppColors.navy,
      border: null,
      radius: AppRadii.pillBorder,
      style: text.chipSmSelected.copyWith(color: AppColors.white),
      minHeight: AppSizes.chipSm,
      paddingX: AppSpacing.s16,
    ),
    _Variant.smOff => (
      fill: null,
      border: hairline,
      radius: AppRadii.pillBorder,
      style: text.chipSm.copyWith(color: AppColors.navy),
      minHeight: AppSizes.chipSm,
      paddingX: AppSpacing.s16,
    ),
    _Variant.tag => (
      fill: AppColors.blush,
      border: null,
      radius: AppRadii.tagBorder,
      style: text.tag.copyWith(color: AppColors.raspberryDeep),
      minHeight: AppSizes.tagHeight,
      paddingX: AppSpacing.s12,
    ),
    _Variant.tagNeutral => (
      fill: AppColors.ghost,
      border: null,
      radius: AppRadii.tagBorder,
      style: text.tagNeutral.copyWith(color: AppColors.navy),
      minHeight: AppSizes.tagHeight,
      paddingX: AppSpacing.s12,
    ),
  };
}

Finder _in(_Variant variant, Finder matching) =>
    find.descendant(of: find.byKey(_keyOf(variant)), matching: matching);

/// The chip's own box. `InteractiveSurface` adds only `ShapeDecoration`s.
Finder _box(_Variant variant) => _in(
  variant,
  find.byWidgetPredicate(
    (w) => w is DecoratedBox && w.decoration is BoxDecoration,
  ),
);

Finder _label(_Variant variant) => _in(variant, find.byType(Text));

ShapeDecoration _overlay(WidgetTester tester, _Variant variant) {
  final box = tester.widget<DecoratedBox>(
    _in(
      variant,
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground,
      ),
    ),
  );
  return box.decoration as ShapeDecoration;
}

final List<_Variant> _filters = _Variant.values
    .where((v) => v.isFilter)
    .toList();
final List<_Variant> _tags = _Variant.values.where((v) => !v.isFilter).toList();

void main() {
  bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

  testWidgets('every variant draws its fill, border, radius, height, padding '
      'and style, in en and ar', (tester) async {
    await forEachLayout(tester, _all, (layout) {
      expectNoOverflow(tester);
      for (final variant in _Variant.values) {
        final reason = '$variant';
        final expected = _expected(tester.element(_box(variant)), variant);

        final decoration =
            tester.widget<DecoratedBox>(_box(variant)).decoration
                as BoxDecoration;
        expect(decoration.color, expected.fill, reason: reason);
        expect(decoration.border, expected.border, reason: reason);
        expect(decoration.borderRadius, expected.radius, reason: reason);

        final text = tester.widget<Text>(_label(variant));
        expect(text.style, expected.style, reason: reason);
        expect(text.maxLines, 1, reason: reason);
        expect(text.overflow, TextOverflow.ellipsis, reason: reason);

        // The design height is a floor: the chip is exactly as tall as the
        // taller of the token and its text, so large text grows it.
        final height = tester.getSize(_box(variant)).height;
        final textHeight = tester.getSize(_label(variant)).height;
        expect(
          height,
          moreOrLessEquals(math.max(expected.minHeight, textHeight)),
          reason: reason,
        );
        if (layout.textScale == 1) {
          expect(height, moreOrLessEquals(expected.minHeight), reason: reason);
        }

        // Inset by the padding at start and end, and the label centred
        // vertically. The start side is the right one in Arabic.
        final box = tester.getRect(_box(variant));
        final label = tester.getRect(_label(variant));
        final startInset = isRtl(layout)
            ? box.right - label.right
            : label.left - box.left;
        final endInset = isRtl(layout)
            ? label.left - box.left
            : box.right - label.right;
        expect(startInset, moreOrLessEquals(expected.paddingX), reason: reason);
        expect(endInset, moreOrLessEquals(expected.paddingX), reason: reason);
        expect(label.center.dy, moreOrLessEquals(box.center.dy));
      }
    });
  });

  testWidgets('selected and unselected are the same height: the hairline '
      'sits inside the pill', (tester) async {
    await forEachLayout(tester, _all, (layout) {
      // Widths differ only by the bolder selected label.
      expect(
        tester.getSize(_box(_Variant.mdOn)).height,
        tester.getSize(_box(_Variant.mdOff)).height,
      );
      expect(
        tester.getSize(_box(_Variant.smOn)).height,
        tester.getSize(_box(_Variant.smOff)).height,
      );
    });
  });

  testWidgets('long labels stay on one line and end in an ellipsis, with no '
      'overflow', (tester) async {
    await forEachLayout(
      tester,
      (context) => _all(context, samples: _long),
      (layout) {
        expectNoOverflow(tester);
        for (final variant in _Variant.values) {
          final paragraph = tester.renderObject<RenderParagraph>(
            _in(variant, find.byType(RichText)),
          );
          expect(paragraph.didExceedMaxLines, isTrue, reason: '$variant');
          // Still inside the screen's gutters.
          final screen = Offset.zero & layout.size;
          final chip = tester.getRect(find.byKey(_keyOf(variant)));
          expect(screen.contains(chip.topLeft), isTrue, reason: '$variant');
          expect(
            screen.contains(chip.bottomRight - const Offset(1, 1)),
            isTrue,
            reason: '$variant',
          );
        }
      },
    );
  });

  testWidgets('hugs its label in an unbounded width, as in a scrolling filter '
      'row', (tester) async {
    await forEachLayout(
      tester,
      (context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [_all(context, samples: _long)]),
      ),
      (layout) {
        expectNoOverflow(tester);
        for (final variant in _Variant.values) {
          final paragraph = tester.renderObject<RenderParagraph>(
            _in(variant, find.byType(RichText)),
          );
          // Nothing to ellipsize against, so the whole label shows.
          expect(paragraph.didExceedMaxLines, isFalse, reason: '$variant');
          final expected = _expected(tester.element(_box(variant)), variant);
          expect(
            tester.getSize(_box(variant)).width,
            moreOrLessEquals(
              tester.getSize(_label(variant)).width + 2 * expected.paddingX,
            ),
            reason: '$variant',
          );
        }
      },
    );
  });

  testWidgets('filter chips take taps across at least 48', (tester) async {
    await forEachLayout(
      tester,
      (context) => _all(context, variants: _filters),
      (layout) {
        for (final variant in _filters) {
          expectMinTapTarget(tester, find.byKey(_keyOf(variant)));
          // The pill itself keeps its design height.
          if (layout.textScale == 1) {
            expect(
              tester.getSize(_box(variant)).height,
              lessThan(AppSizes.minTapTarget),
              reason: '$variant',
            );
          }
        }
      },
    );
  });

  testWidgets('tapping a filter chip reports the opposite of selected', (
    tester,
  ) async {
    final reported = <bool>[];
    await pumpComponent(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final variant in _filters)
            _chip(context, variant, onSelected: reported.add),
        ],
      ),
    );
    for (final variant in _filters) {
      // Tap just below the pill but inside the 48 hit area.
      final pill = tester.getRect(_box(variant));
      final hit = tester.getRect(find.byKey(_keyOf(variant)));
      expect(hit.bottom, greaterThan(pill.bottom));
      await tester.tapAt(Offset(pill.center.dx, hit.bottom - 1));
    }
    expect(reported, [false, true, false, true]);
  });

  testWidgets('filter chips announce their label and selected state', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => _all(context, variants: _filters),
      (layout) {
        for (final variant in _filters) {
          final chip = find.byKey(_keyOf(variant));
          expectLocalizedLabel(
            tester,
            chip,
            en: _short['en']!,
            ar: _short['ar']!,
          );
          expect(
            tester.getSemantics(_in(variant, find.byType(InteractiveSurface))),
            containsSemantics(
              isButton: true,
              hasSelectedState: true,
              isSelected: variant.selected,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
            ),
            reason: '$variant',
          );
        }
      },
    );
  });

  testWidgets('tags are not interactive: no surface, no tap, no focus', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => _all(context, variants: _tags),
      (layout) {
        for (final variant in _tags) {
          expect(_in(variant, find.byType(InteractiveSurface)), findsNothing);
          expectLocalizedLabel(
            tester,
            find.byKey(_keyOf(variant)),
            en: _short['en']!,
            ar: _short['ar']!,
          );
          expect(
            tester.getSemantics(_label(variant)),
            isNot(
              containsSemantics(hasTapAction: true),
            ),
            reason: '$variant',
          );
          expect(
            tester.getSemantics(_label(variant)),
            containsSemantics(
              isButton: false,
              isFocusable: false,
              hasSelectedState: false,
            ),
            reason: '$variant',
          );
        }
      },
    );
  });

  testWidgets('pressed: white overlay on a selected (navy) chip, navy on an '
      'unselected one, clipped to the pill', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: _all(context, variants: _filters),
      ),
      (layout) {
        for (final variant in _filters) {
          final overlay = _overlay(tester, variant);
          expect(
            overlay.color,
            variant.selected
                ? AppStateTokens.pressedOverlayOnFilled
                : AppStateTokens.pressedOverlayOnLight,
            reason: '$variant',
          );
          expect(overlay.shape, AppRadii.pillShape, reason: '$variant');
        }
      },
    );
  });

  testWidgets('at rest there is no overlay', (tester) async {
    await pumpComponent(tester, (context) => _all(context, variants: _filters));
    for (final variant in _filters) {
      expect(_overlay(tester, variant).color, isNull, reason: '$variant');
    }
  });

  testWidgets('focused: a navy pill ring outside the chip', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: _all(context, variants: _filters),
      ),
      (layout) {
        for (final variant in _filters) {
          final ring = _in(variant, find.byType(PositionedDirectional));
          expect(ring, findsOneWidget, reason: '$variant');
          final expected = tester
              .getRect(_box(variant))
              .inflate(AppStateTokens.focusRingGap);
          final actual = tester.getRect(ring);
          expect(actual.topLeft, offsetMoreOrLessEquals(expected.topLeft));
          expect(
            actual.bottomRight,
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
                  .shape;
          expect(shape, isA<StadiumBorder>(), reason: '$variant');
          final side = (shape as StadiumBorder).side;
          expect(side.width, AppStateTokens.focusRingWidth);
          expect(side.color, AppColors.navy);
        }
      },
    );
  });

  testWidgets('disabled without onSelected: dimmed, announced disabled, and '
      'still showing its selected state', (tester) async {
    await forEachLayout(
      tester,
      (context) => _all(context, variants: _filters, enabled: false),
      (layout) {
        for (final variant in _filters) {
          final opacity = tester.widget<Opacity>(
            _in(variant, find.byType(Opacity)),
          );
          expect(opacity.opacity, AppStateTokens.disabledOpacity);
          expect(
            tester.getSemantics(_in(variant, find.byType(InteractiveSurface))),
            containsSemantics(
              hasEnabledState: true,
              isEnabled: false,
              hasTapAction: false,
              hasSelectedState: true,
              isSelected: variant.selected,
            ),
            reason: '$variant',
          );
          final expected = _expected(tester.element(_box(variant)), variant);
          final decoration =
              tester.widget<DecoratedBox>(_box(variant)).decoration
                  as BoxDecoration;
          expect(decoration.color, expected.fill, reason: '$variant');
        }
      },
    );
  });
}
