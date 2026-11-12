import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_tone_colors.dart';
import 'package:apply_uni_app/core/widgets/app_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Sample labels per language: a short one as in the export, and one far
/// longer than any screen, to force the ellipsis.
const _short = {'en': 'Received', 'ar': 'تم الاستلام'};
const _long = {
  'en':
      'Conditional offer received, we are waiting for your documents, the '
      'deposit and the signed acceptance letter',
  'ar':
      'تم استلام عرض مشروط، ونحن بانتظار مستنداتك والدفعة المقدمة وخطاب '
      'القبول الموقع من الجامعة',
};

String _sample(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

Key _keyOf(AppStatusTone tone) => ValueKey(tone);

/// The tokens each tone must draw, read from the live theme.
typedef _Expected = ({
  AppToneColors colors,
  TextStyle style,
  double minHeight,
  BorderRadius radius,
  double paddingX,
});

_Expected _expected(BuildContext context, AppStatusTone tone) {
  final colors = context.appColors;
  final text = context.appText;
  return switch (tone) {
    AppStatusTone.rose => (
      colors: colors.statusRose,
      style: text.badge,
      minHeight: AppSizes.badgeHeight,
      radius: AppRadii.badgeBorder,
      paddingX: AppSpacing.s10,
    ),
    AppStatusTone.apricot => (
      colors: colors.statusApricot,
      style: text.badge,
      minHeight: AppSizes.badgeHeight,
      radius: AppRadii.badgeBorder,
      paddingX: AppSpacing.s10,
    ),
    AppStatusTone.neutral => (
      colors: colors.statusNeutral,
      style: text.badgeSmall,
      minHeight: AppSizes.badgeSmallHeight,
      radius: AppRadii.badgeSmallBorder,
      paddingX: AppSpacing.s8,
    ),
    AppStatusTone.closed => (
      colors: colors.statusClosed,
      style: text.tag,
      minHeight: AppSizes.badgeClosedHeight,
      radius: AppRadii.tagBorder,
      paddingX: AppSpacing.s12,
    ),
    // Maro 2026-11-12, AP.2: the small badge in Success on Success Tint.
    AppStatusTone.success => (
      colors: colors.statusSuccess,
      style: text.badgeSmall,
      minHeight: AppSizes.badgeSmallHeight,
      radius: AppRadii.badgeSmallBorder,
      paddingX: AppSpacing.s8,
    ),
    // Maro 2026-11-12, AP.2: the rose colours at the small badge's size.
    AppStatusTone.roseSmall => (
      colors: colors.statusRose,
      style: text.badgeSmall,
      minHeight: AppSizes.badgeSmallHeight,
      radius: AppRadii.badgeSmallBorder,
      paddingX: AppSpacing.s8,
    ),
  };
}

Widget _allTones(BuildContext context, Map<String, String> samples) {
  final label = _sample(context, samples);
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final tone in AppStatusTone.values)
        AppStatusChip(key: _keyOf(tone), label: label, tone: tone),
    ],
  );
}

void main() {
  bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

  Finder labelOf(AppStatusTone tone) => find.descendant(
    of: find.byKey(_keyOf(tone)),
    matching: find.byType(Text),
  );

  testWidgets('every tone draws its colours, radius, height, padding and '
      'style, in en and ar', (tester) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      expectNoOverflow(tester);
      for (final tone in AppStatusTone.values) {
        final chip = find.byKey(_keyOf(tone));
        final expected = _expected(tester.element(chip), tone);

        final box = tester.widget<DecoratedBox>(
          find.descendant(of: chip, matching: find.byType(DecoratedBox)),
        );
        final decoration = box.decoration as BoxDecoration;
        expect(decoration.color, expected.colors.background, reason: '$tone');
        expect(decoration.borderRadius, expected.radius, reason: '$tone');

        final text = tester.widget<Text>(labelOf(tone));
        expect(
          text.style,
          expected.style.copyWith(color: expected.colors.foreground),
          reason: '$tone',
        );

        // The design height is a floor, not a fixed height: the badge is
        // exactly as tall as the taller of the token and its text, so large
        // text grows it instead of being clipped.
        final height = tester.getSize(chip).height;
        final textHeight = tester.getSize(labelOf(tone)).height;
        expect(
          height,
          moreOrLessEquals(math.max(expected.minHeight, textHeight)),
          reason: '$tone',
        );
        if (layout.textScale == 1) {
          expect(height, moreOrLessEquals(expected.minHeight), reason: '$tone');
        }

        // The content is inset by the tone's padding on both sides, which
        // also proves the badge hugs its label.
        final chipRect = tester.getRect(chip);
        final textRect = tester.getRect(labelOf(tone));
        final startInset = isRtl(layout)
            ? chipRect.right - textRect.right
            : textRect.left - chipRect.left;
        final endInset = isRtl(layout)
            ? textRect.left - chipRect.left
            : chipRect.right - textRect.right;
        expect(endInset, moreOrLessEquals(expected.paddingX), reason: '$tone');
        if (tone != AppStatusTone.closed) {
          expect(
            startInset,
            moreOrLessEquals(expected.paddingX),
            reason: '$tone',
          );
        }
      }
    });
  });

  testWidgets('success and roseSmall draw AP.2 Kept and Removed tags: '
      'the small badge in Success On Tint on Success Tint and in Raspberry '
      'Deep on Blush', (tester) async {
    await pumpComponent(tester, (context) => _allTones(context, _short));
    final context = tester.element(find.byKey(_keyOf(AppStatusTone.success)));
    final colors = context.appColors;
    for (final (tone, background, foreground) in [
      (
        AppStatusTone.success,
        colors.statusSuccess.background,
        colors.statusSuccess.foreground,
      ),
      (
        AppStatusTone.roseSmall,
        colors.statusRose.background,
        colors.statusRose.foreground,
      ),
    ]) {
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byKey(_keyOf(tone)),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, background, reason: '$tone');
      expect(tester.widget<Text>(labelOf(tone)).style?.color, foreground);
      expect(
        tester.getSize(find.byKey(_keyOf(tone))).height,
        moreOrLessEquals(AppSizes.badgeSmallHeight),
        reason: '$tone',
      );
    }
    // Success On Tint (a darkened Success, 4.5:1) on Success Tint.
    expect(colors.statusSuccess.background, AppColors.successTint);
    expect(colors.statusSuccess.foreground, AppColors.successOnTint);
  });

  testWidgets('every tone renders its own colour pair, or its own size', (
    tester,
  ) async {
    // Read from the rendered tree, so a widget that maps two tones to the
    // same pair fails even if each pair is a valid theme colour.
    await pumpComponent(tester, (context) => _allTones(context, _short));
    final pairs = {
      for (final tone in AppStatusTone.values)
        (
          (tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: find.byKey(_keyOf(tone)),
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .decoration
                  as BoxDecoration)
              .color,
          tester.widget<Text>(labelOf(tone)).style?.color,
        ),
    };
    // roseSmall shares rose's colours (it differs in size, which the test
    // above pins), so one pair fewer than tones.
    expect(pairs, hasLength(AppStatusTone.values.length - 1));
  });

  testWidgets('hugs its label in an unbounded width, as an inflexible Row '
      'child', (tester) async {
    await forEachLayout(
      tester,
      (context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [_allTones(context, _long)]),
      ),
      (layout) {
        expectNoOverflow(tester);
        for (final tone in AppStatusTone.values) {
          // Nothing to ellipsize against, so the whole label shows.
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: labelOf(tone), matching: find.byType(RichText)),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: '$tone');
          expect(
            tester.getSize(find.byKey(_keyOf(tone))).width,
            greaterThan(layout.size.width),
            reason: '$tone',
          );
        }
      },
    );
  });

  testWidgets('closed leads with the ban icon at inlineTiny and an s6 gap, '
      'mirrored in ar', (tester) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      // Only the closed tone has an icon.
      expect(find.byType(Icon), findsOneWidget);
      final chip = find.byKey(_keyOf(AppStatusTone.closed));
      final iconFinder = find.descendant(
        of: chip,
        matching: find.byIcon(AppIcons.ban),
      );
      final icon = tester.widget<Icon>(iconFinder);
      final expected = _expected(tester.element(chip), AppStatusTone.closed);
      expect(icon.size, AppIconSizes.inlineTiny);
      expect(icon.color, expected.colors.foreground);
      expect(icon.semanticLabel, isNull);

      final chipRect = tester.getRect(chip);
      final iconRect = tester.getRect(iconFinder);
      final textRect = tester.getRect(labelOf(AppStatusTone.closed));
      if (isRtl(layout)) {
        expect(
          chipRect.right - iconRect.right,
          moreOrLessEquals(expected.paddingX),
        );
        expect(iconRect.left - textRect.right, moreOrLessEquals(AppSpacing.s6));
      } else {
        expect(
          iconRect.left - chipRect.left,
          moreOrLessEquals(expected.paddingX),
        );
        expect(textRect.left - iconRect.right, moreOrLessEquals(AppSpacing.s6));
      }
    });
  });

  testWidgets('a long label stays on one line and ends in an ellipsis, with '
      'no overflow', (tester) async {
    await forEachLayout(tester, (context) => _allTones(context, _long), (
      layout,
    ) {
      expectNoOverflow(tester);
      final available = layout.size.width - 2 * AppSpacing.screenMargin;
      for (final tone in AppStatusTone.values) {
        final text = tester.widget<Text>(labelOf(tone));
        expect(text.maxLines, 1, reason: '$tone');
        expect(text.overflow, TextOverflow.ellipsis, reason: '$tone');

        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: labelOf(tone),
            matching: find.byType(RichText),
          ),
        );
        expect(paragraph.didExceedMaxLines, isTrue, reason: '$tone');

        final chip = tester.getSize(find.byKey(_keyOf(tone)));
        expect(
          chip.width,
          lessThanOrEqualTo(available + 0.01),
          reason: '$tone',
        );
        if (layout.textScale == 1) {
          // One line, so the badge keeps its design height.
          final expected = _expected(
            tester.element(find.byKey(_keyOf(tone))),
            tone,
          );
          expect(chip.height, moreOrLessEquals(expected.minHeight));
        }
      }
    });
  });

  testWidgets('announces only its label, in both languages', (tester) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) => AppStatusChip(
        key: _keyOf(AppStatusTone.closed),
        label: _sample(context, _short),
        tone: AppStatusTone.closed,
      ),
      (_) => expectLocalizedLabel(
        tester,
        find.byKey(_keyOf(AppStatusTone.closed)),
        en: _short['en']!,
        ar: _short['ar']!,
      ),
    );
    semantics.dispose();
  });
}
