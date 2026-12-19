import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/app_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Sample text per language, from the export's own copy
/// (Components.dc.html §2 and Banner.dc.html's default body).
typedef _Sample = ({
  String infoBody,
  String tintTitle,
  String tintBody,
  String errorTitle,
  String errorBody,
  String offline,
});

const _short = <String, _Sample>{
  'en': (
    infoBody:
        'Fees are shown as each university publishes them. Currencies '
        'aren’t stated, so treat these as a guide.',
    tintTitle: 'Your counsellor confirms',
    tintBody:
        'entry requirements, English rules and scholarships within two '
        'working days.',
    errorTitle: '2 things to fix before sending',
    errorBody:
        'Add your phone number and your passport. Everything else is saved.',
    offline: 'You’re offline. Showing what’s saved on this phone.',
  ),
  'ar': (
    infoBody:
        'تُعرض الرسوم كما تنشرها كل جامعة. العملات غير محددة، لذا اعتبرها '
        'دليلاً تقريبياً.',
    tintTitle: 'يؤكد مستشارك',
    tintBody: 'شروط القبول وقواعد اللغة الإنجليزية والمنح خلال يومي عمل.',
    errorTitle: 'أمران يجب إصلاحهما قبل الإرسال',
    errorBody: 'أضف رقم هاتفك وجواز سفرك. تم حفظ كل شيء آخر.',
    offline: 'أنت غير متصل. نعرض ما تم حفظه على هذا الهاتف.',
  ),
};

/// Far longer than any screen, with a title that alone wraps.
const _long = <String, _Sample>{
  'en': (
    infoBody:
        'Fees are shown exactly as each university publishes them on its '
        'own website. Currencies aren’t always stated, scholarships are not '
        'deducted and living costs are not included, so treat every figure '
        'here as a guide and confirm the final amount with your counsellor.',
    tintTitle:
        'Your counsellor confirms everything below before anything is sent '
        'to the university on your behalf',
    tintBody:
        'entry requirements, English language rules, scholarships, intake '
        'dates and the documents each programme needs, within two working '
        'days of your request.',
    errorTitle:
        '2 things to fix before sending your application to the university',
    errorBody:
        'Add your phone number in international format and upload a clear '
        'scan of your passport photo page. Everything else you entered is '
        'saved on this phone.',
    offline:
        'You’re offline. Showing what’s saved on this phone until the '
        'connection comes back.',
  ),
  'ar': (
    infoBody:
        'تُعرض الرسوم تماماً كما تنشرها كل جامعة على موقعها. العملات غير '
        'محددة دائماً، ولا تُخصم المنح ولا تشمل تكاليف المعيشة، لذا اعتبر كل '
        'رقم هنا دليلاً تقريبياً وتأكد من المبلغ النهائي مع مستشارك.',
    tintTitle: 'يؤكد مستشارك كل ما يلي قبل إرسال أي شيء إلى الجامعة نيابة عنك',
    tintBody:
        'شروط القبول وقواعد اللغة الإنجليزية والمنح ومواعيد القبول والمستندات '
        'التي يحتاجها كل برنامج، خلال يومي عمل من طلبك.',
    errorTitle: 'أمران يجب إصلاحهما قبل إرسال طلبك إلى الجامعة المختارة',
    errorBody:
        'أضف رقم هاتفك بالصيغة الدولية وارفع صورة واضحة لصفحة الصورة في جواز '
        'سفرك. تم حفظ كل ما أدخلته على هذا الهاتف.',
    offline: 'أنت غير متصل. نعرض ما تم حفظه على هذا الهاتف حتى يعود الاتصال.',
  ),
};

const _infoKey = Key('info');
const _infoTitledKey = Key('infoTitled');
const _tintKey = Key('tint');
const _tintTitledKey = Key('tintTitled');
const _errorKey = Key('error');
const _offlineKey = Key('offline');
const _errorUntitledKey = Key('errorUntitled');

const _px = 0.01;

_Sample _sample(BuildContext context, Map<String, _Sample> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

/// Every tone, info and tint with and without a title.
///
/// In a vertical scroll view because the six banners together are taller
/// than a small phone at text scale 1.3; the width, where a banner could
/// overflow, stays bounded.
Widget _allTones(BuildContext context, Map<String, _Sample> samples) {
  final s = _sample(context, samples);
  return SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBanner.info(key: _infoKey, body: s.infoBody),
        AppBanner.info(
          key: _infoTitledKey,
          title: s.tintTitle,
          body: s.tintBody,
        ),
        AppBanner.tint(key: _tintKey, body: s.tintBody),
        AppBanner.tint(
          key: _tintTitledKey,
          title: s.tintTitle,
          body: s.tintBody,
          icon: AppIcons.badgeCheck,
        ),
        AppBanner.error(key: _errorKey, title: s.errorTitle, body: s.errorBody),
        AppBanner.error(key: _errorUntitledKey, body: s.errorBody),
        AppBanner.offline(key: _offlineKey, body: s.offline),
      ],
    ),
  );
}

void main() {
  bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

  Finder inBanner(Key key, Finder matching) =>
      find.descendant(of: find.byKey(key), matching: matching);

  BoxDecoration decorationOf(WidgetTester tester, Key key) {
    final container = tester.widget<Container>(
      inBanner(key, find.byType(Container)),
    );
    return container.decoration! as BoxDecoration;
  }

  Finder iconOf(Key key) => inBanner(key, find.byType(Icon));

  /// The banner's only Text: info and tint keep the title in the body's
  /// paragraph, and offline has just its message.
  Text onlyText(WidgetTester tester, Key key) {
    final finder = inBanner(key, find.byType(Text));
    expect(finder, findsOneWidget, reason: 'one paragraph in $key');
    return tester.widget<Text>(finder);
  }

  /// The distance of [child]'s start and top edges from the banner's.
  (double, double) startTopInset(
    WidgetTester tester,
    ComponentLayout layout,
    Key key,
    Finder child,
  ) {
    final banner = tester.getRect(find.byKey(key));
    final rect = tester.getRect(child);
    final start = isRtl(layout)
        ? banner.right - rect.right
        : rect.left - banner.left;
    return (start, rect.top - banner.top);
  }

  /// The gap from the icon's end edge to the text's start edge.
  double iconToTextGap(
    WidgetTester tester,
    ComponentLayout layout,
    Key key,
    Finder text,
  ) {
    final icon = tester.getRect(iconOf(key));
    final rect = tester.getRect(text);
    return isRtl(layout) ? icon.left - rect.right : rect.left - icon.right;
  }

  /// Checks the icon's glyph, size, colour, start inset, top inset and the
  /// gap to [text], in reading order.
  void expectIcon(
    WidgetTester tester,
    ComponentLayout layout,
    Key key, {
    required IconData glyph,
    required double size,
    required Color color,
    required double startInset,
    required double gap,
    required Finder text,
    double? topInset,
  }) {
    final icon = tester.widget<Icon>(iconOf(key));
    expect(icon.icon, glyph);
    expect(icon.size, size);
    expect(icon.color, color);
    expect(icon.semanticLabel, isNull);
    final rect = tester.getRect(iconOf(key));
    // The icon keeps its token size at every text scale.
    expect(rect.width, moreOrLessEquals(size, epsilon: _px));
    final (start, top) = startTopInset(tester, layout, key, iconOf(key));
    expect(start, moreOrLessEquals(startInset, epsilon: _px));
    if (topInset != null) {
      expect(top, moreOrLessEquals(topInset, epsilon: _px));
    }
    expect(
      iconToTextGap(tester, layout, key, text),
      moreOrLessEquals(gap, epsilon: _px),
    );
  }

  /// Checks the inline title of an info or tint banner: a bold `title `
  /// run, then the body, in one paragraph styled [style].
  void expectParagraph(
    WidgetTester tester,
    Key key, {
    required TextStyle style,
    required String body,
    String? title,
  }) {
    final text = onlyText(tester, key);
    expect(text.style, style);
    final spans = (text.textSpan! as TextSpan).children!.cast<TextSpan>();
    if (title == null) {
      expect(spans, hasLength(1));
      expect(spans.single.text, body);
      expect(spans.single.style, isNull, reason: 'the body is not bold');
    } else {
      expect(spans, hasLength(2));
      expect(spans.first.text, '$title ');
      expect(spans.first.style?.fontWeight, AppFontWeights.bold);
      expect(
        spans.first.style,
        style.copyWith(fontWeight: AppFontWeights.bold),
      );
      expect(spans.last.text, body);
      expect(spans.last.style, isNull);
      expect(text.textSpan!.toPlainText(), '$title $body');
    }
  }

  testWidgets('info: white, Line hairline, r16, s16 x s14 padding, navy row '
      'icon nudged s2, s12 gap, navy bodySmallLoose', (tester) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      expectNoOverflow(tester);
      final context = tester.element(find.byKey(_infoKey));
      final s = _sample(context, _short);
      final style = context.appText.bodySmallLoose.copyWith(
        color: AppColors.navy,
      );

      for (final key in [_infoKey, _infoTitledKey]) {
        final decoration = decorationOf(tester, key);
        expect(decoration.color, AppColors.white);
        expect(
          decoration.border,
          Border.all(color: AppColors.line, width: AppStrokes.hairline),
        );
        expect(decoration.borderRadius, AppRadii.cardBorder);

        expectIcon(
          tester,
          layout,
          key,
          glyph: AppIcons.info,
          size: AppIconSizes.row,
          color: AppColors.navy,
          startInset: AppStrokes.hairline + AppSpacing.s16,
          topInset: AppStrokes.hairline + AppSpacing.s14 + AppSpacing.s2,
          gap: AppSpacing.s12,
          text: inBanner(key, find.byType(Text)),
        );
        final (_, textTop) = startTopInset(
          tester,
          layout,
          key,
          inBanner(key, find.byType(Text)),
        );
        expect(
          textTop,
          moreOrLessEquals(AppStrokes.hairline + AppSpacing.s14, epsilon: _px),
        );
      }

      expectParagraph(tester, _infoKey, style: style, body: s.infoBody);
      expectParagraph(
        tester,
        _infoTitledKey,
        style: style,
        title: s.tintTitle,
        body: s.tintBody,
      );
    });
  });

  testWidgets('tint: Ghost, no border, r14, s14 padding on every side, navy '
      'rowLarge icon nudged s2, s12 gap, navy bodyNote', (tester) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      final context = tester.element(find.byKey(_tintKey));
      final s = _sample(context, _short);
      final style = context.appText.bodyNote.copyWith(color: AppColors.navy);

      for (final (key, glyph) in [
        (_tintKey, AppIcons.info),
        (_tintTitledKey, AppIcons.badgeCheck),
      ]) {
        final decoration = decorationOf(tester, key);
        expect(decoration.color, AppColors.ghost);
        expect(decoration.border, isNull);
        expect(decoration.borderRadius, AppRadii.fieldBorder);

        expectIcon(
          tester,
          layout,
          key,
          glyph: glyph,
          size: AppIconSizes.rowLarge,
          color: AppColors.navy,
          startInset: AppSpacing.s14,
          topInset: AppSpacing.s14 + AppSpacing.s2,
          gap: AppSpacing.s12,
          text: inBanner(key, find.byType(Text)),
        );
        // s14 at the end too, unlike info's s16.
        final banner = tester.getRect(find.byKey(key));
        final text = tester.getRect(inBanner(key, find.byType(Text)));
        final end = isRtl(layout)
            ? text.left - banner.left
            : banner.right - text.right;
        expect(end, greaterThanOrEqualTo(AppSpacing.s14 - _px));
        expect(
          banner.bottom - text.bottom,
          moreOrLessEquals(AppSpacing.s14, epsilon: _px),
        );
      }

      expectParagraph(tester, _tintKey, style: style, body: s.tintBody);
      expectParagraph(
        tester,
        _tintTitledKey,
        style: style,
        title: s.tintTitle,
        body: s.tintBody,
      );
    });
  });

  testWidgets('error: Blush, 1.5 Raspberry border, r16, s16 x s14 padding, '
      'circleAlert, bodyStrong title directly over the bodySmall body', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      final context = tester.element(find.byKey(_errorKey));
      final s = _sample(context, _short);
      final colors = context.appColors;

      final decoration = decorationOf(tester, _errorKey);
      expect(decoration.color, colors.errorSurface);
      expect(decoration.color, AppColors.blush);
      expect(
        decoration.border,
        Border.all(color: colors.errorBorder, width: AppStrokes.outline),
      );
      expect(decoration.borderRadius, AppRadii.cardBorder);

      final titleFinder = inBanner(_errorKey, find.text(s.errorTitle));
      final bodyFinder = inBanner(_errorKey, find.text(s.errorBody));
      expect(
        tester.widget<Text>(titleFinder).style,
        context.appText.bodyStrong.copyWith(color: colors.textPrimary),
      );
      expect(
        tester.widget<Text>(bodyFinder).style,
        context.appText.bodySmall.copyWith(color: AppColors.navy),
      );

      expectIcon(
        tester,
        layout,
        _errorKey,
        glyph: AppIcons.circleAlert,
        size: AppIconSizes.rowLarge,
        color: colors.error,
        startInset: AppStrokes.outline + AppSpacing.s16,
        topInset: AppStrokes.outline + AppSpacing.s14 + AppSpacing.s2,
        gap: AppSpacing.s12,
        text: titleFinder,
      );

      // The title is its own line, with no gap, and both start together.
      final title = tester.getRect(titleFinder);
      final body = tester.getRect(bodyFinder);
      expect(body.top, moreOrLessEquals(title.bottom, epsilon: _px));
      final (titleStart, titleTop) = startTopInset(
        tester,
        layout,
        _errorKey,
        titleFinder,
      );
      final (bodyStart, _) = startTopInset(
        tester,
        layout,
        _errorKey,
        bodyFinder,
      );
      expect(bodyStart, moreOrLessEquals(titleStart, epsilon: _px));
      expect(
        titleTop,
        moreOrLessEquals(AppStrokes.outline + AppSpacing.s14, epsilon: _px),
      );
    });
  });

  testWidgets('error without a title (A.7): the body alone, beside the icon', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      final context = tester.element(find.byKey(_errorUntitledKey));
      final s = _sample(context, _short);
      final colors = context.appColors;

      expect(
        decorationOf(tester, _errorUntitledKey).color,
        colors.errorSurface,
      );
      expect(inBanner(_errorUntitledKey, find.byType(Text)), findsOneWidget);
      final bodyFinder = inBanner(_errorUntitledKey, find.text(s.errorBody));
      expect(
        tester.widget<Text>(bodyFinder).style,
        context.appText.bodySmall.copyWith(color: AppColors.navy),
      );
      expectIcon(
        tester,
        layout,
        _errorUntitledKey,
        glyph: AppIcons.circleAlert,
        size: AppIconSizes.rowLarge,
        color: colors.error,
        startInset: AppStrokes.outline + AppSpacing.s16,
        topInset: AppStrokes.outline + AppSpacing.s14 + AppSpacing.s2,
        gap: AppSpacing.s12,
        text: bodyFinder,
      );
    });
  });

  testWidgets('offline: Navy bar, no border, r12, s14 x s10 padding, white '
      'wifiOff at inline, s10 gap, white label, centred', (tester) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      final context = tester.element(find.byKey(_offlineKey));
      final s = _sample(context, _short);
      final colors = context.appColors;

      final decoration = decorationOf(tester, _offlineKey);
      expect(decoration.color, colors.info);
      expect(decoration.color, AppColors.navy);
      expect(decoration.border, isNull);
      expect(decoration.borderRadius, AppRadii.bubbleBorder);

      final text = onlyText(tester, _offlineKey);
      expect(text.data, s.offline);
      expect(
        text.style,
        context.appText.label.copyWith(color: colors.infoInverse),
      );

      final textFinder = inBanner(_offlineKey, find.byType(Text));
      expectIcon(
        tester,
        layout,
        _offlineKey,
        glyph: AppIcons.wifiOff,
        size: AppIconSizes.inline,
        color: colors.infoInverse,
        startInset: AppSpacing.s14,
        gap: AppSpacing.s10,
        text: textFinder,
      );
      final iconRect = tester.getRect(iconOf(_offlineKey));
      final textRect = tester.getRect(textFinder);
      expect(
        iconRect.center.dy,
        moreOrLessEquals(textRect.center.dy, epsilon: 0.5),
      );
      final (_, textTop) = startTopInset(
        tester,
        layout,
        _offlineKey,
        textFinder,
      );
      expect(textTop, moreOrLessEquals(AppSpacing.s10, epsilon: _px));
    });
  });

  testWidgets('an empty title is no title, as in the export', (tester) async {
    await forEachLayout(
      tester,
      (context) {
        final s = _sample(context, _short);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBanner.info(key: _infoKey, title: '', body: s.infoBody),
            AppBanner.tint(key: _tintKey, title: '', body: s.tintBody),
          ],
        );
      },
      (_) {
        final context = tester.element(find.byKey(_infoKey));
        final s = _sample(context, _short);
        final text = context.appText;
        expectParagraph(
          tester,
          _infoKey,
          style: text.bodySmallLoose.copyWith(color: AppColors.navy),
          body: s.infoBody,
        );
        expectParagraph(
          tester,
          _tintKey,
          style: text.bodyNote.copyWith(color: AppColors.navy),
          body: s.tintBody,
        );
      },
    );
  });

  testWidgets('the icon sits at the start: left in en, right in ar', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      for (final key in [
        _infoKey,
        _infoTitledKey,
        _tintKey,
        _tintTitledKey,
        _errorKey,
        _offlineKey,
      ]) {
        final banner = tester.getRect(find.byKey(key));
        final icon = tester.getRect(iconOf(key));
        if (isRtl(layout)) {
          expect(icon.center.dx, greaterThan(banner.center.dx), reason: '$key');
          expect(
            tester.getTopRight(iconOf(key)).dx,
            greaterThan(
              tester.getTopRight(inBanner(key, find.byType(Text)).first).dx,
            ),
            reason: '$key',
          );
        } else {
          expect(icon.center.dx, lessThan(banner.center.dx), reason: '$key');
          expect(
            tester.getTopLeft(iconOf(key)).dx,
            lessThan(
              tester.getTopLeft(inBanner(key, find.byType(Text)).first).dx,
            ),
            reason: '$key',
          );
        }
      }
    });
  });

  testWidgets('fills the width its parent allows', (tester) async {
    await forEachLayout(tester, (context) => _allTones(context, _short), (
      layout,
    ) {
      final available = layout.size.width - 2 * AppSpacing.screenMargin;
      for (final key in [_infoKey, _tintKey, _errorKey, _offlineKey]) {
        expect(
          tester.getSize(find.byKey(key)).width,
          moreOrLessEquals(available, epsilon: _px),
          reason: '$key',
        );
      }
    });
  });

  testWidgets('hugs its content in an unbounded width without throwing', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) {
        final s = _sample(context, _short);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            children: [
              AppBanner.offline(key: _offlineKey, body: s.offline),
              AppBanner.error(
                key: _errorKey,
                title: s.errorTitle,
                body: s.errorBody,
              ),
            ],
          ),
        );
      },
      (_) {
        expectNoOverflow(tester);
        // As wide as its content: padding, icon, gap and one unwrapped line.
        final text = tester.getSize(inBanner(_offlineKey, find.byType(Text)));
        expect(
          tester.getSize(find.byKey(_offlineKey)).width,
          moreOrLessEquals(
            2 * AppSpacing.s14 +
                AppIconSizes.inline +
                AppSpacing.s10 +
                text.width,
            epsilon: _px,
          ),
        );
        expect(find.byKey(_errorKey), findsOneWidget);
      },
    );
  });

  testWidgets('long text wraps without overflow in every tone and layout', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _allTones(context, _long), (
      layout,
    ) {
      expectNoOverflow(tester);
      final context = tester.element(find.byKey(_infoKey));
      final s = _sample(context, _long);
      // Nothing is cut: the whole message stays in the tree, unclipped.
      for (final key in [_infoKey, _tintKey, _offlineKey]) {
        final text = onlyText(tester, key);
        expect(text.maxLines, isNull);
        expect(text.overflow, isNull);
      }
      expect(inBanner(_errorKey, find.text(s.errorBody)), findsOneWidget);
      // Long copy wraps onto more lines rather than widening the banner.
      final available = layout.size.width - 2 * AppSpacing.screenMargin;
      expect(
        tester.getSize(find.byKey(_tintTitledKey)).width,
        moreOrLessEquals(available, epsilon: _px),
      );
    });
  });

  testWidgets('reads as one item: the title and body, with no icon and no '
      'action', (tester) async {
    final handle = tester.ensureSemantics();
    final en = _short['en']!;
    final ar = _short['ar']!;
    // Each banner on its own, so none is scrolled out of the semantics
    // tree on a small phone.
    final cases = <(Widget Function(_Sample), String, String)>[
      (
        (s) => AppBanner.info(key: _infoKey, body: s.infoBody),
        en.infoBody,
        ar.infoBody,
      ),
      (
        (s) => AppBanner.info(
          key: _infoKey,
          title: s.tintTitle,
          body: s.tintBody,
        ),
        '${en.tintTitle} ${en.tintBody}',
        '${ar.tintTitle} ${ar.tintBody}',
      ),
      (
        (s) => AppBanner.tint(key: _infoKey, body: s.tintBody),
        en.tintBody,
        ar.tintBody,
      ),
      (
        (s) => AppBanner.tint(
          key: _infoKey,
          title: s.tintTitle,
          body: s.tintBody,
          icon: AppIcons.badgeCheck,
        ),
        '${en.tintTitle} ${en.tintBody}',
        '${ar.tintTitle} ${ar.tintBody}',
      ),
      (
        (s) => AppBanner.error(
          key: _infoKey,
          title: s.errorTitle,
          body: s.errorBody,
        ),
        // A merged node joins its children's labels with a newline.
        '${en.errorTitle}\n${en.errorBody}',
        '${ar.errorTitle}\n${ar.errorBody}',
      ),
      (
        (s) => AppBanner.offline(key: _infoKey, body: s.offline),
        en.offline,
        ar.offline,
      ),
    ];
    for (final (build, enLabel, arLabel) in cases) {
      await forEachLayout(
        tester,
        (context) => build(_sample(context, _short)),
        (layout) {
          expectLocalizedLabel(
            tester,
            find.byKey(_infoKey),
            en: enLabel,
            ar: arLabel,
          );
          final label = isRtl(layout) ? arLabel : enLabel;
          // One node for the whole banner: no node for the icon or for a
          // single line of text, and nothing to tap or focus.
          final node = tester.getSemantics(
            find
                .descendant(
                  of: find.byKey(_infoKey),
                  matching: find.byType(Text),
                )
                .first,
          );
          expect(
            node,
            containsSemantics(
              label: label,
              isButton: false,
              hasTapAction: false,
              isFocusable: false,
            ),
          );
          expect(node.mergeAllDescendantsIntoThisNode, isTrue);
          expect(find.bySemanticsLabel(label), findsOneWidget);
        },
      );
    }
    handle.dispose();
  });

  // The action-needed tone (spec 007: Review's documents notice).
  testWidgets('warning: Apricot Tint, 1.5 Apricot border, r16, circleAlert; '
      'title over body like error', (tester) async {
    const key = Key('warning');
    await forEachLayout(
      tester,
      (context) => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBanner.warning(key: key, title: 'Heads up', body: 'Do this first'),
          AppBanner.warning(key: Key('untitled'), body: 'Alone'),
        ],
      ),
      (layout) {
        final context = tester.element(find.byKey(key));
        final colors = context.appColors;
        final decoration = decorationOf(tester, key);
        expect(decoration.color, colors.warningSurface);
        expect(decoration.color, AppColors.apricotTint);
        expect(
          decoration.border,
          Border.all(color: colors.warning, width: AppStrokes.outline),
        );
        expect(decoration.borderRadius, AppRadii.cardBorder);
        final icon = tester.widget<Icon>(iconOf(key));
        expect(icon.icon, AppIcons.circleAlert);
        expect(icon.size, AppIconSizes.rowLarge);
        expect(icon.color, AppColors.navy);
        expect(inBanner(key, find.text('Heads up')), findsOneWidget);
        expect(inBanner(key, find.text('Do this first')), findsOneWidget);
        expect(find.text('Alone'), findsOneWidget);
        expectNoOverflow(tester);
      },
    );
  });
}
