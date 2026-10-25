import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_progress_segments.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

void main() {
  const en = Locale('en');
  const ar = Locale('ar');
  const longLabel =
      'Applied to university and waiting for the admissions office to reply';
  const longLabelAr =
      'تم التقديم إلى الجامعة وننتظر رد مكتب القبول بخصوص الطلب';

  final segmentFinder = find.descendant(
    of: find.byType(AppProgressSegments),
    matching: find.byType(DecoratedBox),
  );

  BoxDecoration decorationAt(WidgetTester tester, int i) =>
      tester.widget<DecoratedBox>(segmentFinder.at(i)).decoration
          as BoxDecoration;

  BuildContext contextOf(WidgetTester tester) =>
      tester.element(find.byType(AppProgressSegments));

  /// Checks the segment colours, sizes and the count for one step/total.
  void expectSegments(
    WidgetTester tester, {
    required int filled,
    required int total,
  }) {
    final context = contextOf(tester);
    final plumage = context.appColors.plumage;
    expect(segmentFinder, findsNWidgets(total));
    for (var i = 0; i < total; i++) {
      final decoration = decorationAt(tester, i);
      expect(
        decoration.color,
        i < filled ? plumage[i] : AppColors.line,
        reason: 'segment $i of $total, $filled filled',
      );
      expect(decoration.borderRadius, AppRadii.pillBorder);
      expect(
        tester.getSize(segmentFinder.at(i)).height,
        AppSizes.progressSegment,
      );
    }
    expect(
      find.text(context.l10n.stepOfTotal(filled, total)),
      findsOneWidget,
    );
  }

  group('every step of every total', () {
    for (final locale in [en, ar]) {
      testWidgets('${locale.languageCode}: total 2–5 × step 0…total', (
        tester,
      ) async {
        for (var total = 2; total <= 5; total++) {
          for (var step = 0; step <= total; step++) {
            await pumpComponent(
              tester,
              (_) => AppProgressSegments(
                step: step,
                total: total,
                label: 'Received',
              ),
              locale: locale,
            );
            expectSegments(tester, filled: step, total: total);
          }
        }
      });
    }
  });

  group('clamping', () {
    testWidgets('a step below 0 fills nothing and reads 0', (tester) async {
      await pumpComponent(
        tester,
        (_) => const AppProgressSegments(step: -2, total: 4, label: 'x'),
      );
      expectSegments(tester, filled: 0, total: 4);
    });

    testWidgets('a step above the total fills everything', (tester) async {
      await pumpComponent(
        tester,
        (_) => const AppProgressSegments(step: 9, total: 4, label: 'x'),
      );
      expectSegments(tester, filled: 4, total: 4);
    });

    test('total outside 2–5 is rejected', () {
      for (final total in [1, 6]) {
        expect(
          () => AppProgressSegments(step: 0, total: total, label: 'x'),
          throwsAssertionError,
          reason: 'total $total',
        );
      }
    });
  });

  testWidgets('ar: the count reads "1 من 4" with Western digits', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => const AppProgressSegments(step: 1, total: 4, label: 'تم الاستلام'),
      locale: ar,
    );

    expect(find.text('1 من 4'), findsOneWidget);
  });

  testWidgets('label in navy message, count in slate caption', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => const AppProgressSegments(step: 2, total: 4, label: 'Received'),
    );

    final context = contextOf(tester);
    final label = tester.widget<Text>(find.text('Received'));
    expect(
      label.style,
      context.appText.message.copyWith(color: AppColors.navy),
    );
    final count = tester.widget<Text>(
      find.text(context.l10n.stepOfTotal(2, 4)),
    );
    expect(
      count.style,
      context.appText.caption.copyWith(color: context.appColors.textSecondary),
    );
  });

  testWidgets('segments are s4 apart and the label sits s10 below them', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (_) => const AppProgressSegments(step: 2, total: 4, label: 'Received'),
      (layout) {
        final isRtl = layout.locale == ar;
        final first = tester.getRect(segmentFinder.at(0));
        final second = tester.getRect(segmentFinder.at(1));
        final gap = isRtl
            ? first.left - second.right
            : second.left - first.right;
        expect(gap, moreOrLessEquals(AppSpacing.s4));
        final label = tester.getRect(find.text('Received'));
        expect(label.top - first.bottom, moreOrLessEquals(AppSpacing.s10));
      },
    );
  });

  testWidgets('no overflow with a long label in every layout', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => AppProgressSegments(
        step: 3,
        total: 5,
        label: Localizations.localeOf(context) == ar ? longLabelAr : longLabel,
      ),
      (_) => expectNoOverflow(tester),
    );
  });

  testWidgets('RTL: the first segment and the label start on the right', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (_) => const AppProgressSegments(step: 1, total: 3, label: 'Received'),
      (layout) {
        final component = tester.getRect(find.byType(AppProgressSegments));
        final first = tester.getRect(segmentFinder.at(0));
        final last = tester.getRect(segmentFinder.at(2));
        final label = tester.getRect(find.text('Received'));
        if (layout.locale == ar) {
          expect(first.right, moreOrLessEquals(component.right));
          expect(last.left, moreOrLessEquals(component.left));
          expect(label.right, moreOrLessEquals(component.right));
        } else {
          expect(first.left, moreOrLessEquals(component.left));
          expect(last.right, moreOrLessEquals(component.right));
          expect(label.left, moreOrLessEquals(component.left));
        }
      },
    );
  });
}
