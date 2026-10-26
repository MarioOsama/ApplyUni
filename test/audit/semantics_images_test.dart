/// Semantics audit, part 2: the country-code box, skeletons and images
/// (spec 002, T090, US5 #3, FR-044).
///
/// The box is a button only when it has a picker; a fixed code is plain
/// content. Skeletons read `loadingLabel` (shimmer never settles, so they
/// are pumped with `animated: true`). Logos and photos are excluded from
/// semantics, with a positive control proving the check can fail.
library;

import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';
import 'semantics_cases.dart';

void main() {
  group('the country-code box of AppPhoneField', () {
    testWidgets('with a picker it is a button with the localized label', (
      tester,
    ) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppPhoneField(
            label: 'Phone',
            countryCode: '+20',
            onCountryCodeTap: () {},
          ),
          (layout) {
            final box = find.descendant(
              of: find.byType(AppPhoneField),
              matching: find.byType(InteractiveSurface),
            );
            expect(box, findsOneWidget, reason: 'control is not on screen');
            final data = tester.getSemantics(box).getSemanticsData();
            // The code is part of the button's value, so it follows the
            // localized name rather than replacing it.
            final name = layout.locale.languageCode == 'ar'
                ? semAr.selectCountryCodeLabel
                : semEn.selectCountryCodeLabel;
            expect(data.label, startsWith(name));
            expect(data.label, contains('+20'));
            expect(data.flagsCollection.isButton, isTrue);
            expect(data.hasAction(SemanticsAction.tap), isTrue);
          },
        );
      });
    });

    testWidgets('a fixed code is plain content: no button, no tap', (
      tester,
    ) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => const AppPhoneField(label: 'Phone', countryCode: '+20'),
          (layout) {
            expect(
              find.descendant(
                of: find.byType(AppPhoneField),
                matching: find.byType(InteractiveSurface),
              ),
              findsNothing,
            );
            final code = find.text(ltr('+20'));
            expect(code, findsOneWidget);
            final data = tester.getSemantics(code).getSemanticsData();
            expect(data.flagsCollection.isButton, isFalse);
            expect(data.hasAction(SemanticsAction.tap), isFalse);
            expect(data.label, contains('+20'));
          },
        );
      });
    });
  });

  group('skeletons read the loading label', () {
    testWidgets('AppSkeletonCard', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => const AppSkeletonCard(),
          (layout) => expectLabel(
            tester,
            find.byType(AppSkeletonCard),
            (l) => l.loadingLabel,
            (l) => l.loadingLabel,
          ),
          animated: true,
        );
      });
    });
  });

  group('logos and photos are excluded from semantics', () {
    testWidgets('positive control: a labelled AppImage is an image', (
      tester,
    ) async {
      // Proves expectNoImageNode can fail, so the checks below mean it.
      await withSemantics(tester, () async {
        await pumpComponent(
          tester,
          (_) => AppImage(
            image: semPng,
            width: 40,
            height: 40,
            borderRadius: BorderRadius.zero,
            semanticLabel: 'Logo',
          ),
        );
        expect(
          () => expectNoImageNode(tester),
          throwsA(isA<TestFailure>()),
        );
      });
    });

    testWidgets('list row logo', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppListRow(
            title: 'APU',
            leading: AppRowLeading.logo(semPng),
            trailing: AppRowTrailing.chevron,
          ),
          (layout) {
            expect(find.byType(AppImage), findsOneWidget);
            expectNoImageNode(tester);
            expect(
              tester.getSemantics(find.byType(AppListRow)).label,
              isolate('APU'),
            );
          },
        );
      });
    });

    for (final compact in [false, true]) {
      testWidgets('university card ${compact ? 'compact' : 'full'}: photo '
          'and logo', (tester) async {
        await withSemantics(tester, () {
          return forEachLayout(
            tester,
            (_) => compact
                ? AppUniversityCard.compact(
                    name: 'APU',
                    fee: r'$7,000',
                    photo: semPng,
                    logo: semPng,
                  )
                : AppUniversityCard.full(
                    name: 'APU',
                    country: 'UK',
                    photo: semPng,
                    logo: semPng,
                    stats: const [
                      (label: 'a', value: '1'),
                      (label: 'b', value: '2'),
                      (label: 'c', value: '3'),
                    ],
                  ),
            (layout) {
              expect(find.byType(AppImage), findsNWidgets(2));
              expectNoImageNode(tester);
            },
          );
        });
      });
    }

    testWidgets('hero photo', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppAppBar.hero(photo: semPng, onBack: () {}),
          (layout) {
            expect(find.byType(AppImage), findsOneWidget);
            expectNoImageNode(tester);
          },
          gutter: false,
        );
      });
    });

    testWidgets('root bar brand logo is announced by the app title, not as '
        'an image of a name', (tester) async {
      // The bar draws no name beside the logo, so the product labels it
      // with the app title (app_bar_root.dart); it is one image node.
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => const AppAppBar.root(
            title: 'T',
            languageLabel: 'EN · ع',
            hasUnread: false,
          ),
          (layout) {
            final logo = find.byType(AppImage);
            expect(logo, findsOneWidget);
            final language = layout.locale.languageCode;
            expect(
              tester.getSemantics(logo).label,
              language == 'ar' ? semAr.appTitle : semEn.appTitle,
            );
          },
          gutter: false,
        );
      });
    });
  });
}
