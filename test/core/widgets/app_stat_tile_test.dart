import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_stat_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Sample text per language, as the export's defaults.
typedef _Sample = ({
  String label,
  String value,
  String detailLabel,
  String detailValue,
  String feeLabel,
  String fee,
  String note,
});

const _short = <String, _Sample>{
  'en': (
    label: 'Duration',
    value: '4 years',
    detailLabel: 'Intake',
    detailValue: 'September 2026',
    feeLabel: 'Fees from',
    fee: '7000',
    note:
        'As published by the university. Your counsellor confirms the '
        'currency and full breakdown.',
  ),
  'ar': (
    label: 'المدة',
    value: '4 سنوات',
    detailLabel: 'موعد القبول',
    detailValue: 'سبتمبر 2026',
    feeLabel: 'الرسوم تبدأ من',
    fee: '7000',
    note: 'كما نشرتها الجامعة. يؤكد مستشارك العملة والتفاصيل الكاملة.',
  ),
};

/// Far longer than any screen: labels must ellipsize, values must wrap.
const _long = <String, _Sample>{
  'en': (
    label:
        'Average duration of the full-time undergraduate programme including '
        'the foundation year',
    value:
        'Four academic years of full-time study, plus an optional placement '
        'year in industry',
    detailLabel:
        'Next available intake for international students applying from '
        'abroad this cycle',
    detailValue:
        'September 2026, with a second intake in January 2027 for selected '
        'programmes only',
    feeLabel:
        'Tuition fees per academic year for international students before '
        'any scholarship',
    fee: '7,000.00 – 12,500.00 USD per academic year',
    note:
        'As published by the university. Your counsellor confirms the '
        'currency, the full breakdown and any scholarship you may receive.',
  ),
  'ar': (
    label: 'متوسط مدة البرنامج الجامعي بدوام كامل بما في ذلك السنة التأسيسية',
    value: 'أربع سنوات دراسية بدوام كامل مع سنة تدريب اختيارية في القطاع',
    detailLabel:
        'موعد القبول القادم المتاح للطلاب الدوليين المتقدمين من الخارج',
    detailValue: 'سبتمبر 2026 مع دفعة ثانية في يناير 2027 لبرامج مختارة فقط',
    feeLabel:
        'الرسوم الدراسية لكل عام دراسي للطلاب الدوليين قبل أي منحة دراسية',
    fee: '7,000.00 – 12,500.00 USD per academic year',
    note:
        'كما نشرتها الجامعة. يؤكد مستشارك العملة والتفاصيل الكاملة وأي '
        'منحة قد تحصل عليها.',
  ),
};

const _outlineKey = Key('outline');
const _detailKey = Key('detail');
const _feeKey = Key('fee');
const _feeNoNoteKey = Key('feeNoNote');

_Sample _sample(BuildContext context, Map<String, _Sample> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

Widget _allVariants(BuildContext context, Map<String, _Sample> samples) {
  final s = _sample(context, samples);
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppStatTile.outline(key: _outlineKey, label: s.label, value: s.value),
      AppStatTile.detail(
        key: _detailKey,
        label: s.detailLabel,
        value: s.detailValue,
        icon: AppIcons.clock,
      ),
      AppStatTile.fee(
        key: _feeKey,
        label: s.feeLabel,
        value: s.fee,
        note: s.note,
      ),
      AppStatTile.fee(key: _feeNoNoteKey, label: s.feeLabel, value: s.fee),
    ],
  );
}

void main() {
  bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

  Finder textIn(Key key, String data) =>
      find.descendant(of: find.byKey(key), matching: find.text(data));

  BoxDecoration decorationOf(WidgetTester tester, Key key) {
    final container = tester.widget<Container>(
      find.descendant(of: find.byKey(key), matching: find.byType(Container)),
    );
    return container.decoration! as BoxDecoration;
  }

  /// The inset of [child]'s start and top edges from the tile at [key].
  (double, double) startTopInset(
    WidgetTester tester,
    ComponentLayout layout,
    Key key,
    Finder child,
  ) {
    final tile = tester.getRect(find.byKey(key));
    final rect = tester.getRect(child);
    final start = isRtl(layout)
        ? tile.right - rect.right
        : rect.left - tile.left;
    return (start, rect.top - tile.top);
  }

  testWidgets('outline: white, Line hairline, r14, s12 x s10 padding, '
      'statLabel over statValue', (tester) async {
    await forEachLayout(tester, (context) => _allVariants(context, _short), (
      layout,
    ) {
      expectNoOverflow(tester);
      final context = tester.element(find.byKey(_outlineKey));
      final s = _sample(context, _short);
      final colors = context.appColors;

      final decoration = decorationOf(tester, _outlineKey);
      expect(decoration.color, AppColors.white);
      expect(
        decoration.border,
        Border.all(color: AppColors.line, width: AppStrokes.hairline),
      );
      expect(decoration.borderRadius, AppRadii.fieldBorder);

      final label = tester.widget<Text>(textIn(_outlineKey, s.label));
      expect(
        label.style,
        context.appText.statLabel.copyWith(color: colors.textSecondary),
      );
      final value = tester.widget<Text>(textIn(_outlineKey, s.value));
      expect(
        value.style,
        context.appText.statValue.copyWith(color: colors.textPrimary),
      );

      // The padding starts inside the border, as in the export's CSS box,
      // and mirrors in Arabic.
      final (start, top) = startTopInset(
        tester,
        layout,
        _outlineKey,
        textIn(_outlineKey, s.label),
      );
      expect(
        start,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s12, epsilon: _px),
      );
      expect(
        top,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s10, epsilon: _px),
      );
      final (valueStart, _) = startTopInset(
        tester,
        layout,
        _outlineKey,
        textIn(_outlineKey, s.value),
      );
      expect(
        valueStart,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s12, epsilon: _px),
      );
    });
  });

  testWidgets('detail: slate icon at inlineTiny, s6 gap, caption label, '
      'detailValue, s14 x s12 padding, mirrored in ar', (tester) async {
    await forEachLayout(tester, (context) => _allVariants(context, _short), (
      layout,
    ) {
      final context = tester.element(find.byKey(_detailKey));
      final s = _sample(context, _short);
      final colors = context.appColors;

      final decoration = decorationOf(tester, _detailKey);
      expect(decoration.color, AppColors.white);
      expect(
        decoration.border,
        Border.all(color: AppColors.line, width: AppStrokes.hairline),
      );
      expect(decoration.borderRadius, AppRadii.fieldBorder);

      final iconFinder = find.descendant(
        of: find.byKey(_detailKey),
        matching: find.byIcon(AppIcons.clock),
      );
      final icon = tester.widget<Icon>(iconFinder);
      expect(icon.size, AppIconSizes.inlineTiny);
      expect(icon.color, colors.textSecondary);
      expect(icon.semanticLabel, isNull);

      final labelLine = tester.widget<Text>(
        textIn(_detailKey, s.detailLabel),
      );
      expect(
        labelLine.style,
        context.appText.caption.copyWith(color: colors.textSecondary),
      );
      final value = tester.widget<Text>(textIn(_detailKey, s.detailValue));
      expect(
        value.style,
        context.appText.detailValue.copyWith(color: colors.textPrimary),
      );

      // The icon leads at the start padding, then the s6 gap, in reading
      // order: on the left in en and on the right in ar.
      final (iconStart, _) = startTopInset(
        tester,
        layout,
        _detailKey,
        iconFinder,
      );
      expect(
        iconStart,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s14, epsilon: _px),
      );
      final (valueStart, _) = startTopInset(
        tester,
        layout,
        _detailKey,
        textIn(_detailKey, s.detailValue),
      );
      expect(
        valueStart,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s14, epsilon: _px),
      );
      final (_, labelTop) = startTopInset(
        tester,
        layout,
        _detailKey,
        textIn(_detailKey, s.detailLabel),
      );
      expect(
        labelTop,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s12, epsilon: _px),
      );
      final iconRect = tester.getRect(iconFinder);
      final lineRect = tester.getRect(textIn(_detailKey, s.detailLabel));
      // The icon keeps its token size at every text scale.
      expect(
        iconRect.width,
        moreOrLessEquals(AppIconSizes.inlineTiny, epsilon: _px),
      );
      expect(
        iconRect.height,
        moreOrLessEquals(AppIconSizes.inlineTiny, epsilon: _px),
      );
      final gap = isRtl(layout)
          ? iconRect.left - lineRect.right
          : lineRect.left - iconRect.right;
      expect(gap, moreOrLessEquals(AppSpacing.s6, epsilon: _px));
      expect(iconRect.center.dy, closeTo(lineRect.center.dy, 1.5));
    });
  });

  testWidgets('fee: Blush card, blushLine hairline, r16, s16 padding, '
      'raspberryDeep label, display figure, navy feeNote', (tester) async {
    await forEachLayout(tester, (context) => _allVariants(context, _short), (
      layout,
    ) {
      final context = tester.element(find.byKey(_feeKey));
      final s = _sample(context, _short);

      for (final key in [_feeKey, _feeNoNoteKey]) {
        final decoration = decorationOf(tester, key);
        expect(decoration.color, AppColors.blush);
        expect(
          decoration.border,
          Border.all(color: AppColors.blushLine, width: AppStrokes.hairline),
        );
        expect(decoration.borderRadius, AppRadii.cardBorder);

        final label = tester.widget<Text>(textIn(key, s.feeLabel));
        expect(
          label.style,
          context.appText.label.copyWith(color: AppColors.raspberryDeep),
        );
        final value = tester.widget<Text>(textIn(key, ltr(s.fee)));
        expect(
          value.style,
          context.appText.display.copyWith(
            color: context.appColors.textPrimary,
          ),
        );

        final (start, top) = startTopInset(
          tester,
          layout,
          key,
          textIn(key, s.feeLabel),
        );
        expect(
          start,
          moreOrLessEquals(AppStrokes.hairline + AppSpacing.s16, epsilon: _px),
        );
        expect(
          top,
          moreOrLessEquals(AppStrokes.hairline + AppSpacing.s16, epsilon: _px),
        );
      }

      final note = tester.widget<Text>(textIn(_feeKey, s.note));
      expect(
        note.style,
        context.appText.feeNote.copyWith(color: AppColors.navy),
      );
      // Without a note there are only the label and the value, and the card
      // ends s16 under the value.
      expect(
        find.descendant(
          of: find.byKey(_feeNoNoteKey),
          matching: find.byType(Text),
        ),
        findsNWidgets(2),
      );
      final card = tester.getRect(find.byKey(_feeNoNoteKey));
      final value = tester.getRect(textIn(_feeNoNoteKey, ltr(s.fee)));
      expect(
        card.bottom - value.bottom,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s16, epsilon: _px),
      );
    });
  });

  testWidgets('fee values are printed exactly as passed, always LTR', (
    tester,
  ) async {
    const values = [
      '7000',
      '7,000 – 9,000 USD',
      '€12.500',
      'USD 7,000.50 / year',
      '٧٠٠٠ ج.م',
      '  7000  ',
    ];
    for (final value in values) {
      await forEachLayout(
        tester,
        (context) => AppStatTile.fee(
          key: _feeKey,
          label: _sample(context, _short).feeLabel,
          value: value,
        ),
        (_) {
          // Wrapped in an LRI isolate and otherwise untouched: no number,
          // currency or whitespace formatting.
          expect(textIn(_feeKey, ltr(value)), findsOneWidget, reason: value);
          expect(textIn(_feeKey, value), findsNothing, reason: value);
        },
        layouts: [
          for (final locale in ComponentLayout.locales)
            ComponentLayout(
              locale: locale,
              size: ComponentLayout.designSize,
              textScale: 1,
            ),
        ],
      );
    }
  });

  testWidgets('outline and detail values are not forced LTR', (tester) async {
    // Only the fee is a fixed-LTR value (R8). An Arabic value such as
    // "4 سنوات" must keep its RTL order.
    await pumpComponent(
      tester,
      (context) => _allVariants(context, _short),
      locale: const Locale('ar'),
    );
    final s = _short['ar']!;
    expect(textIn(_outlineKey, s.value), findsOneWidget);
    expect(textIn(_detailKey, s.detailValue), findsOneWidget);
  });

  testWidgets('fee highlight: a badge-percent icon, then bold raspberryDeep '
      'text that wraps, between the figure and the note; read with the rest', (
    tester,
  ) async {
    const highlight =
        r'10% discount, $2,350 after discount per year, for the first two '
        'years of study only.';
    final semantics = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) => const AppStatTile.fee(
        key: _feeKey,
        label: 'Tuition per year',
        value: '2600',
        highlight: highlight,
        note: 'As published.',
      ),
      (layout) {
        expectNoOverflow(tester);
        final context = tester.element(find.byKey(_feeKey));
        final text = tester.widget<Text>(textIn(_feeKey, highlight));
        expect(
          text.style,
          context.appText.tag.copyWith(color: AppColors.raspberryDeep),
        );
        expect(text.maxLines, isNull);
        final icon = tester.widget<Icon>(find.byIcon(AppIcons.badgePercent));
        expect(icon.color, AppColors.raspberryDeep);
        expect(icon.size, AppIconSizes.inlineTiny);
        final figure = tester.getRect(textIn(_feeKey, ltr('2600')));
        final line = tester.getRect(textIn(_feeKey, highlight));
        final note = tester.getRect(textIn(_feeKey, 'As published.'));
        expect(line.top, greaterThanOrEqualTo(figure.bottom));
        expect(note.top, greaterThanOrEqualTo(line.bottom));
        expect(
          tester.getSemantics(find.byKey(_feeKey)).label,
          contains(highlight),
        );
      },
    );
    semantics.dispose();
  });

  testWidgets('outline and detail take no highlight', (tester) async {
    expect(
      const AppStatTile.outline(label: 'a', value: 'b').highlight,
      isNull,
    );
    expect(
      const AppStatTile.detail(
        label: 'a',
        value: 'b',
        icon: AppIcons.clock,
      ).highlight,
      isNull,
    );
  });

  testWidgets('long text: labels wrap to two lines, then an ellipsis; '
      'values and the note wrap, no overflow', (tester) async {
    await forEachLayout(
      tester,
      // Scrollable: four tiles of wrapped long text are taller than a small
      // screen, which is the page's concern, not the tile's.
      (context) => SingleChildScrollView(child: _allVariants(context, _long)),
      (layout) {
        expectNoOverflow(tester);
        final s = _sample(tester.element(find.byKey(_outlineKey)), _long);

        final labels = {
          _outlineKey: textIn(_outlineKey, s.label),
          _detailKey: textIn(_detailKey, s.detailLabel),
          _feeKey: textIn(_feeKey, s.feeLabel),
        };
        for (final MapEntry(key: key, value: finder) in labels.entries) {
          final text = tester.widget<Text>(finder);
          expect(text.maxLines, 2, reason: '$key');
          expect(text.overflow, TextOverflow.ellipsis, reason: '$key');
          expect(_lineCount(tester, finder), lessThanOrEqualTo(2));
        }

        final values = [
          textIn(_outlineKey, s.value),
          textIn(_detailKey, s.detailValue),
          textIn(_feeKey, ltr(s.fee)),
          textIn(_feeKey, s.note),
        ];
        for (final finder in values) {
          final text = tester.widget<Text>(finder);
          expect(text.maxLines, isNull);
          final paragraph = _paragraph(tester, finder);
          expect(paragraph.didExceedMaxLines, isFalse);
          // Wrapped onto more than one line rather than cut off.
          expect(_lineCount(tester, finder), greaterThan(1), reason: text.data);
        }
      },
    );
  });

  testWidgets('a label past two lines ends in an ellipsis', (tester) async {
    const label =
        'Average duration of the full-time undergraduate programme including '
        'the foundation year and an optional placement year in industry';
    await pumpComponent(
      tester,
      (context) => const SizedBox(
        width: 160,
        child: AppStatTile.outline(label: label, value: '4'),
      ),
    );
    expectNoOverflow(tester);
    final finder = find.text(label);
    expect(_paragraph(tester, finder).didExceedMaxLines, isTrue);
    expect(_lineCount(tester, finder), 2);
  });

  group('a narrow tile at 1.3 (U.7: three in a 360-wide row)', () {
    Future<RenderParagraph> pumpThirds(
      WidgetTester tester,
      String label,
    ) async {
      await pumpComponent(
        tester,
        (context) => Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) SizedBox(width: AppSpacing.s8),
              Expanded(
                child: AppStatTile.outline(label: label, value: '97'),
              ),
            ],
          ],
        ),
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expectNoOverflow(tester);
      return tester.renderObject<RenderParagraph>(find.text(label).first);
    }

    testWidgets('one word too wide is drawn smaller, whole, on one line', (
      tester,
    ) async {
      final paragraph = await pumpThirds(tester, 'Programmes');
      final label = find.text('Programmes').first;
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(_lineCount(tester, label), 1, reason: 'not split');
      // Drawn smaller: the painted width is under the laid-out width, and
      // inside the tile's padding.
      final drawn = tester.getRect(label);
      expect(drawn.width, lessThan(paragraph.size.width));
      final tile = tester.getRect(find.byType(AppStatTile).first);
      expect(
        drawn.left,
        greaterThanOrEqualTo(tile.left + AppSpacing.s12 - _px),
      );
      expect(drawn.right, lessThanOrEqualTo(tile.right - AppSpacing.s12 + _px));
    });

    testWidgets('words that fit wrap at the space at full size', (
      tester,
    ) async {
      const label = 'الرسوم تبدأ من';
      final paragraph = await pumpThirds(tester, label);
      final finder = find.text(label).first;
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(_lineCount(tester, finder), 2);
      // Full size: drawn as laid out.
      expect(
        tester.getRect(finder).width,
        moreOrLessEquals(paragraph.size.width, epsilon: _px),
      );
    });
  });

  testWidgets('fills the width its parent allows', (tester) async {
    await forEachLayout(tester, (context) => _allVariants(context, _short), (
      layout,
    ) {
      final available = layout.size.width - 2 * AppSpacing.screenMargin;
      for (final key in [_outlineKey, _detailKey, _feeKey, _feeNoNoteKey]) {
        // The drawn box, not the widget's outer box, so a wrapper that
        // fills while the card hugs its text would fail.
        final box = find.descendant(
          of: find.byKey(key),
          matching: find.byType(Container),
        );
        expect(
          tester.getSize(box).width,
          moreOrLessEquals(available, epsilon: _px),
          reason: '$key',
        );
      }
    });
  });

  testWidgets('three outline tiles share a row at 360 x 640 @1.3, and line up '
      'under IntrinsicHeight', (tester) async {
    await forEachLayout(
      tester,
      (context) {
        final s = _sample(context, _long);
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: AppStatTile.outline(
                    key: ValueKey(i),
                    label: s.label,
                    value: s.value,
                  ),
                ),
            ],
          ),
        );
      },
      (_) {
        expectNoOverflow(tester);
        final heights = {
          for (var i = 0; i < 3; i++)
            tester.getSize(find.byKey(ValueKey(i))).height,
        };
        expect(heights, hasLength(1));
      },
    );
  });

  testWidgets('hugs its content in an unbounded width', (tester) async {
    await pumpComponent(
      tester,
      (context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _allVariants(context, _short),
      ),
    );
    expectNoOverflow(tester);
    final s = _short['en']!;
    final tile = tester.getSize(find.byKey(_outlineKey));
    final value = tester.getSize(textIn(_outlineKey, s.value));
    expect(
      tile.width,
      moreOrLessEquals(
        value.width + 2 * (AppStrokes.hairline + AppSpacing.s12),
        epsilon: _px,
      ),
    );
  });

  testWidgets('reads label, value and note as one item', (tester) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(tester, (context) => _allVariants(context, _short), (
      _,
    ) {
      final en = _short['en']!;
      final ar = _short['ar']!;
      expectLocalizedLabel(
        tester,
        find.byKey(_outlineKey),
        en: '${en.label}\n${en.value}',
        ar: '${ar.label}\n${ar.value}',
      );
      expectLocalizedLabel(
        tester,
        find.byKey(_detailKey),
        en: '${en.detailLabel}\n${en.detailValue}',
        ar: '${ar.detailLabel}\n${ar.detailValue}',
      );
      expectLocalizedLabel(
        tester,
        find.byKey(_feeKey),
        en: '${en.feeLabel}\n${ltr(en.fee)}\n${en.note}',
        ar: '${ar.feeLabel}\n${ltr(ar.fee)}\n${ar.note}',
      );
    });
    semantics.dispose();
  });
}

/// Tolerance for positions measured through text layout, which rounds in
/// the fifth decimal; any token is at least a pixel.
const double _px = 0.01;

RenderParagraph _paragraph(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)),
    );

/// How many lines [text] was laid out on.
int _lineCount(WidgetTester tester, Finder text) {
  final paragraph = _paragraph(tester, text);
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  );
  return boxes.map((box) => box.top.round()).toSet().length;
}
