import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'component_harness.dart';

// The harness is only useful if it can fail, so each helper is shown both
// passing and failing here.
void main() {
  const probeKey = Key('probe');
  final throwsTestFailure = throwsA(isA<TestFailure>());

  // Wider than any test screen. It needs a height: a Flex of zero height
  // skips painting, and overflow is only reported while painting.
  const overflowingRow = Row(children: [SizedBox(width: 1000, height: 10)]);

  Widget tappable(double width, double height) => GestureDetector(
    key: probeKey,
    onTap: () {},
    child: SizedBox(width: width, height: height),
  );

  group('pumpComponent', () {
    testWidgets('hosts the component at its own size on a Ghost page', (
      tester,
    ) async {
      await pumpComponent(tester, (_) => tappable(40, 40));

      expect(tester.getSize(find.byKey(probeKey)), const Size(40, 40));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.ghost);
    });

    testWidgets('background replaces the Ghost page colour', (tester) async {
      await pumpComponent(
        tester,
        (_) => const SizedBox(),
        background: AppColors.white,
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.white);
    });

    testWidgets('animated: a spinner does not hang the pump', (tester) async {
      await pumpComponent(
        tester,
        (_) => const CircularProgressIndicator(),
        animated: true,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
    });
  });

  group('forEachLayout', () {
    testWidgets('runs six cases with their size, scale and locale, then '
        'resets the view', (tester) async {
      final physicalBefore = tester.view.physicalSize;
      final ratioBefore = tester.view.devicePixelRatio;
      final seen = <ComponentLayout>[];

      await forEachLayout(
        tester,
        (_) => const SizedBox(key: probeKey),
        (layout) {
          seen.add(layout);
          final context = tester.element(find.byKey(probeKey));
          expect(MediaQuery.sizeOf(context), layout.size);
          expect(
            MediaQuery.textScalerOf(context).scale(10),
            moreOrLessEquals(10 * layout.textScale),
          );
          expect(Localizations.localeOf(context), layout.locale);
          expect(
            Directionality.of(context),
            layout.locale.languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
          );
        },
      );

      expect(seen, ComponentLayout.all);
      expect(seen.toSet(), hasLength(6));
      expect(seen.map((l) => l.locale.languageCode).toSet(), {'en', 'ar'});
      expect(seen.map((l) => (l.size, l.textScale)).toSet(), {
        (const Size(402, 874), 1.0),
        (const Size(360, 640), 1.3),
        (const Size(440, 956), 1.3),
      });
      expect(tester.view.physicalSize, physicalBefore);
      expect(tester.view.devicePixelRatio, ratioBefore);
    });

    testWidgets('a failure names its layout and still resets the view', (
      tester,
    ) async {
      final physicalBefore = tester.view.physicalSize;

      TestFailure? failure;
      try {
        await forEachLayout(
          tester,
          (_) => const SizedBox(),
          (layout) => expect(layout.locale.languageCode, 'en'),
        );
      } on TestFailure catch (e) {
        failure = e;
      }

      expect(failure?.message, startsWith('[ar 402x874 @1.0] '));
      expect(tester.view.physicalSize, physicalBefore);
    });

    testWidgets('remounts per case, so a repeated overflow is caught', (
      tester,
    ) async {
      var overflows = 0;

      await forEachLayout(
        tester,
        (_) => overflowingRow,
        (_) {
          expect(() => expectNoOverflow(tester), throwsTestFailure);
          overflows++;
        },
      );

      expect(overflows, ComponentLayout.all.length);
    });
    testWidgets('animated: runs every case with a spinner', (tester) async {
      var cases = 0;

      await forEachLayout(
        tester,
        (_) => const CircularProgressIndicator(),
        (_) {
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          cases++;
        },
        animated: true,
      );

      expect(cases, ComponentLayout.all.length);
    });
  });

  group('expectNoOverflow', () {
    testWidgets('passes on a fitting row', (tester) async {
      await pumpComponent(
        tester,
        (_) => const Row(children: [SizedBox(width: 10, height: 10)]),
      );

      expectNoOverflow(tester);
    });

    testWidgets('fails on an overflowing row', (tester) async {
      await pumpComponent(
        tester,
        (_) => overflowingRow,
      );

      expect(() => expectNoOverflow(tester), throwsTestFailure);
    });
  });

  group('expectMinTapTarget', () {
    testWidgets('passes at 48 x 48', (tester) async {
      const min = AppSizes.minTapTarget;
      await pumpComponent(tester, (_) => tappable(min, min));

      expectMinTapTarget(tester, find.byKey(probeKey));
    });

    testWidgets('fails at 40 x 40, 40 x 48 and 48 x 40', (tester) async {
      const min = AppSizes.minTapTarget;
      for (final (width, height) in [(40.0, 40.0), (40.0, min), (min, 40.0)]) {
        await pumpComponent(tester, (_) => tappable(width, height));

        expect(
          () => expectMinTapTarget(tester, find.byKey(probeKey)),
          throwsTestFailure,
          reason: '$width x $height',
        );
      }
    });

    testWidgets('fails when every match is not big enough', (tester) async {
      const min = AppSizes.minTapTarget;
      await pumpComponent(
        tester,
        (_) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              child: const SizedBox(width: min, height: min),
            ),
            GestureDetector(child: const SizedBox(width: 40, height: 40)),
          ],
        ),
      );

      expect(
        () => expectMinTapTarget(tester, find.byType(GestureDetector)),
        throwsTestFailure,
      );
    });

    testWidgets('fails when the finder matches nothing', (tester) async {
      await pumpComponent(tester, (_) => const SizedBox());

      expect(
        () => expectMinTapTarget(tester, find.byKey(probeKey)),
        throwsTestFailure,
      );
    });
  });

  group('expectLocalizedLabel', () {
    final en = AppLocalizationsEn().offlineBanner;
    final ar = AppLocalizationsAr().offlineBanner;

    testWidgets('passes for a localized label in both languages', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => Semantics(
          key: probeKey,
          container: true,
          label: context.l10n.offlineBanner,
          child: const SizedBox(),
        ),
        (_) => expectLocalizedLabel(
          tester,
          find.byKey(probeKey),
          en: en,
          ar: ar,
        ),
      );
    });

    testWidgets('reads the label when the finder wraps the Semantics', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => Padding(
          key: probeKey,
          padding: EdgeInsets.zero,
          child: Semantics(
            container: true,
            label: context.l10n.offlineBanner,
            child: const SizedBox(),
          ),
        ),
        (_) => expectLocalizedLabel(
          tester,
          find.byKey(probeKey),
          en: en,
          ar: ar,
        ),
      );
    });

    testWidgets('reads the merged label from an inner child', (tester) async {
      await forEachLayout(
        tester,
        (context) => MergeSemantics(
          child: Semantics(
            button: true,
            child: Text(context.l10n.offlineBanner, key: probeKey),
          ),
        ),
        (_) => expectLocalizedLabel(
          tester,
          find.byKey(probeKey),
          en: en,
          ar: ar,
        ),
      );
    });

    testWidgets('fails for an English label under Arabic', (tester) async {
      await pumpComponent(
        tester,
        (_) => Semantics(
          key: probeKey,
          container: true,
          label: en,
          child: const SizedBox(),
        ),
        locale: const Locale('ar'),
      );

      expect(
        () =>
            expectLocalizedLabel(tester, find.byKey(probeKey), en: en, ar: ar),
        throwsTestFailure,
      );
    });

    testWidgets('fails on a wrong label', (tester) async {
      await pumpComponent(
        tester,
        (_) => Semantics(
          key: probeKey,
          container: true,
          label: 'Something else',
          child: const SizedBox(),
        ),
      );

      expect(
        () =>
            expectLocalizedLabel(tester, find.byKey(probeKey), en: en, ar: ar),
        throwsTestFailure,
      );
    });

    testWidgets('fails when the finder matches nothing', (tester) async {
      await pumpComponent(tester, (_) => const SizedBox());

      expect(
        () =>
            expectLocalizedLabel(tester, find.byKey(probeKey), en: en, ar: ar),
        throwsTestFailure,
      );
    });
  });
}
