import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/app_chip.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/app_stat_tile.dart';
import 'package:apply_uni_app/core/widgets/app_status_chip.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Long enough to be cut on any screen, in the script opposite the app's.
const _longEnglish =
    'Bachelor of Science in Computer Science and Artificial Intelligence '
    'with a year in industry';
const _longArabic =
    'بكالوريوس العلوم في علوم الحاسوب والذكاء الاصطناعي مع سنة تدريب '
    'في الصناعة';

/// The text in the script opposite [locale]'s.
String _opposite(Locale locale) =>
    locale.languageCode == 'ar' ? _longEnglish : _longArabic;

TextDirection _contentOf(Locale locale) =>
    locale.languageCode == 'ar' ? TextDirection.ltr : TextDirection.rtl;

TextAlign _startOf(Locale locale) =>
    locale.languageCode == 'ar' ? TextAlign.right : TextAlign.left;

RenderParagraph _paragraph(WidgetTester tester, Finder within) {
  final finder = find.descendant(of: within, matching: find.byType(RichText));
  return tester.renderObject<RenderParagraph>(finder.first);
}

RenderParagraph _paragraphWith(
  WidgetTester tester,
  Finder within,
  String text,
) {
  return tester
      .renderObjectList<RenderParagraph>(
        find.descendant(of: within, matching: find.byType(RichText)),
      )
      .firstWhere((p) => p.text.toPlainText() == text);
}

/// One layout's checks for an opposite-script component: the paragraph is
/// laid out in the content's direction, stays aligned to the ambient start,
/// is cut, and nothing overflows.
void _expectContentLayout(
  WidgetTester tester,
  ComponentLayout layout,
  Finder component,
) {
  expectNoOverflow(tester);
  final paragraph = _paragraphWith(
    tester,
    component,
    _opposite(layout.locale),
  );
  expect(paragraph.textDirection, _contentOf(layout.locale), reason: '$layout');
  expect(paragraph.textAlign, _startOf(layout.locale), reason: '$layout');
  expect(paragraph.didExceedMaxLines, isTrue, reason: '$layout: cut');
}

void main() {
  group('ContentText', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      final lang = locale.languageCode;

      testWidgets('$lang: short opposite-script text hugs the ambient start', (
        tester,
      ) async {
        final text = lang == 'ar' ? 'Computer Science' : 'علوم الحاسوب';
        await pumpComponent(
          tester,
          (_) => SizedBox(
            width: 300,
            child: ContentText(text, key: const Key('t')),
          ),
          locale: locale,
        );
        final paragraph = _paragraph(tester, find.byKey(const Key('t')));
        expect(paragraph.textDirection, _contentOf(locale));
        final box = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: text.length),
            )
            .first;
        if (lang == 'ar') {
          expect(box.right, closeTo(paragraph.size.width, 0.5));
        } else {
          expect(box.left, closeTo(0, 0.5));
        }
      });

      testWidgets('$lang: text of the ambient script keeps its direction', (
        tester,
      ) async {
        final text = lang == 'ar' ? 'جامعة' : 'University';
        await pumpComponent(tester, (_) => ContentText(text), locale: locale);
        final paragraph = _paragraph(tester, find.byType(ContentText));
        expect(
          paragraph.textDirection,
          lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
      });
    }

    testWidgets('text without a strong character uses the ambient direction', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => const ContentText('12,500'),
        locale: const Locale('ar'),
      );
      final paragraph = _paragraph(tester, find.byType(ContentText));
      expect(paragraph.textDirection, TextDirection.rtl);
    });

    testWidgets('a requested alignment wins; start and end follow the app', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => const Column(
          children: [
            ContentText('a', key: Key('center'), textAlign: TextAlign.center),
            ContentText('b', key: Key('end'), textAlign: TextAlign.end),
          ],
        ),
        locale: const Locale('ar'),
      );
      expect(
        _paragraph(tester, find.byKey(const Key('center'))).textAlign,
        TextAlign.center,
      );
      expect(
        _paragraph(tester, find.byKey(const Key('end'))).textAlign,
        TextAlign.left,
      );
    });
  });

  group('truncating caller content', () {
    final component = find.byKey(const Key('c'));

    testWidgets('AppListRow badge', (tester) {
      return forEachLayout(
        tester,
        (context) => SizedBox(
          width: 220,
          child: AppListRow(
            key: const Key('c'),
            title: 'APU',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.badge(
              _opposite(Localizations.localeOf(context)),
            ),
          ),
        ),
        (layout) => _expectContentLayout(tester, layout, component),
      );
    });

    testWidgets('AppStatusChip', (tester) {
      return forEachLayout(
        tester,
        (context) => SizedBox(
          width: 200,
          child: AppStatusChip(
            key: const Key('c'),
            label: _opposite(Localizations.localeOf(context)),
            tone: AppStatusTone.rose,
          ),
        ),
        (layout) => _expectContentLayout(tester, layout, component),
      );
    });

    testWidgets('AppChip', (tester) {
      return forEachLayout(
        tester,
        (context) => SizedBox(
          width: 200,
          child: AppChip.tag(
            key: const Key('c'),
            label: _opposite(Localizations.localeOf(context)),
          ),
        ),
        (layout) => _expectContentLayout(tester, layout, component),
      );
    });

    testWidgets('AppStatTile label', (tester) {
      return forEachLayout(
        tester,
        (context) => SizedBox(
          width: 160,
          child: AppStatTile.outline(
            key: const Key('c'),
            label: _opposite(Localizations.localeOf(context)),
            value: '12',
          ),
        ),
        (layout) => _expectContentLayout(tester, layout, component),
      );
    });

    testWidgets('AppAppBar.modal title stays centred', (tester) {
      return forEachLayout(
        tester,
        (context) => AppAppBar.modal(
          key: const Key('c'),
          title: _opposite(Localizations.localeOf(context)),
          onBack: () {},
        ),
        (layout) {
          expectNoOverflow(tester);
          final paragraph = _paragraphWith(
            tester,
            component,
            _opposite(layout.locale),
          );
          expect(paragraph.textDirection, _contentOf(layout.locale));
          expect(paragraph.textAlign, TextAlign.center);
        },
        gutter: false,
      );
    });
  });
}
