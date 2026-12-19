import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_step_header.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/step_counter_expect.dart';

final Finder _header = find.byType(AppStepHeader);
final Finder _back = find.descendant(
  of: _header,
  matching: find.byType(InteractiveSurface),
);

/// The navy fill of the progress line.
Finder get _fill => find.descendant(
  of: _header,
  matching: find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == AppColors.navy,
  ),
);

void main() {
  testWidgets('back only: no count and no line', (tester) async {
    var backs = 0;
    await pumpComponent(tester, (_) => AppStepHeader(onBack: () => backs++));

    expect(find.text(ltr('1 / 3')), findsNothing);
    expect(_fill, findsNothing);

    await tester.tap(_back);
    expect(backs, 1);
  });

  testWidgets('with a step: the "n / m" count and a line filled to n / m', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => SizedBox(
        width: 402,
        child: AppStepHeader(onBack: () {}, step: 2, total: 3),
      ),
    );

    expect(find.text(ltr('2 / 3')), findsOneWidget);
    final track = tester.getSize(
      find.ancestor(
        of: _fill,
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              (w.decoration as BoxDecoration?)?.color == AppColors.line,
        ),
      ),
    );
    final fill = tester.getSize(_fill);
    expect(fill.width / track.width, closeTo(2 / 3, 0.01));
  });

  testWidgets('a step above total is shown as complete', (tester) async {
    await pumpComponent(
      tester,
      (_) => SizedBox(
        width: 402,
        child: AppStepHeader(onBack: () {}, step: 4, total: 3),
      ),
    );
    expect(find.text(ltr('3 / 3')), findsOneWidget);
  });

  testWidgets('no onBack: the control is disabled', (tester) async {
    await pumpComponent(tester, (_) => const AppStepHeader());
    expect(tester.widget<InteractiveSurface>(_back).onTap, isNull);
  });

  testWidgets('CTS: no overflow, 48 back target, "Back" and "2 of 3"', (
    tester,
  ) {
    return forEachLayout(
      tester,
      (_) => AppStepHeader(onBack: () {}, step: 2, total: 3),
      (layout) {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, _back);
        expectLocalizedLabel(
          tester,
          _back,
          en: AppLocalizationsEn().actionBack,
          ar: AppLocalizationsAr().actionBack,
        );
        expectLocalizedLabel(
          tester,
          find.text(ltr('2 / 3')),
          en: AppLocalizationsEn().stepOfTotal(2, 3),
          ar: AppLocalizationsAr().stepOfTotal(2, 3),
        );

        final rtl = layout.locale.languageCode == 'ar';
        final box = tester.getRect(_header);
        // Back at the start, the count at the end; Western digits in both.
        expect(tester.getCenter(_back).dx < box.center.dx, !rtl);
        expect(
          tester.getCenter(find.text(ltr('2 / 3'))).dx < box.center.dx,
          rtl,
        );
        // The chevron mirrors, so it points right in Arabic.
        final chevron = tester.widget<Icon>(
          find.byWidgetPredicate(
            (w) => w is Icon && w.icon == AppIcons.chevronLeft,
          ),
        );
        expect(chevron.icon?.matchTextDirection, isTrue);
        // The fill grows from the start side.
        final fill = tester.getRect(_fill);
        final margin = AppSpacing.screenMargin;
        if (rtl) {
          expect(fill.right, closeTo(box.right - margin, 0.5));
        } else {
          expect(fill.left, closeTo(box.left + margin, 0.5));
        }
      },
    );
  });

  group('the count reads "n / m" left to right (T115)', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('${locale.languageCode}: 1 / 2 is drawn 1 then 2, and the '
          'label has no control characters', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpComponent(
          tester,
          (_) => SizedBox(
            width: 402,
            child: AppStepHeader(onBack: () {}, step: 1, total: 2),
          ),
          locale: locale,
        );
        expectCounterDrawnLeftToRight(tester, _header, first: 1, second: 2);
        final l10n = locale.languageCode == 'ar'
            ? AppLocalizationsAr()
            : AppLocalizationsEn();
        // Words, not "1 / 2", for screen readers; never the isolate marks.
        expect(find.bySemanticsLabel(l10n.stepOfTotal(1, 2)), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp(r'[\u2066-\u2069]')),
          findsNothing,
        );
        handle.dispose();
      });
    }

    testWidgets('the check catches the bug: plain "1 / 2" in Arabic is drawn '
        '2 / 1', (tester) async {
      await pumpComponent(
        tester,
        (context) => Text(AppLocalizationsAr().stepCounter(1, 2)),
        locale: const Locale('ar'),
      );
      expectCounterDrawnRightToLeft(
        tester,
        find.byType(Scaffold),
        first: 1,
        second: 2,
      );
    });
  });

  group('end label (004, A.15)', () {
    const long =
        'Profile and account settings, with a label far longer than any '
        'screen is wide';

    testWidgets('shows the label in the count style, with no line', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => AppStepHeader(onBack: () {}, endLabel: 'Profile'),
      );
      expect(find.text('Profile'), findsOneWidget);
      expect(_fill, findsNothing);
      final style = tester.widget<Text>(find.text('Profile')).style;
      final count = await _countStyle(tester);
      expect(style?.color, count?.color);
      expect(style?.fontSize, count?.fontSize);
      expect(style?.fontWeight, count?.fontWeight);
    });

    test('a step and an end label together are refused', () {
      expect(
        () => AppStepHeader(step: 1, total: 3, endLabel: 'Profile'),
        throwsAssertionError,
      );
    });

    testWidgets('CTS: at the end side, wrapping, read as written', (tester) {
      return forEachLayout(
        tester,
        (_) => AppStepHeader(onBack: () {}, endLabel: long),
        (layout) {
          expectNoOverflow(tester);
          expectMinTapTarget(tester, _back);
          expect(find.bySemanticsLabel(long), findsOneWidget);
          final rtl = layout.locale.languageCode == 'ar';
          final box = tester.getRect(_header);
          final label = tester.getRect(find.text(long));
          // It ends at the end side, after the back control.
          if (rtl) {
            expect(label.left, lessThan(tester.getRect(_back).left));
          } else {
            expect(label.right, greaterThan(tester.getRect(_back).right));
          }
          expect(label.left, greaterThanOrEqualTo(box.left));
          expect(label.right, lessThanOrEqualTo(box.right));
        },
      );
    });
  });
}

/// The step count's style, from a header with a step.
Future<TextStyle?> _countStyle(WidgetTester tester) async {
  await pumpComponent(
    tester,
    (_) => AppStepHeader(onBack: () {}, step: 1, total: 3),
  );
  return tester.widget<Text>(find.text(ltr('1 / 3'))).style;
}
