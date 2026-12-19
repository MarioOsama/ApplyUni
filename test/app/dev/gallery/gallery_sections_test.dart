/// The per-section smoke harness for the dev gallery (spec 002, T070).
///
/// For each of the 17 sections, in `en` and `ar` at text scale 1.0 and 1.3,
/// it pumps ONLY that section in a scroll view at 360 x 640, inside a
/// `GalleryFrame`, and checks that nothing threw and nothing overflowed.
///
/// Test names are `"<SectionTitle> <en|ar> <1.0|1.3> builds"`, so a section
/// author runs just theirs:
///
/// ```sh
/// flutter test test/app/dev/gallery/gallery_sections_test.dart \
///   --plain-name "Buttons"
/// ```
///
/// It pumps a fixed duration, never `pumpAndSettle`: shimmers and spinners
/// in a section never settle.
library;

import 'package:apply_uni_app/app/dev/gallery/gallery_frame.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_sections.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_state.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/component_harness.dart';
import '../../../helpers/pump_app.dart';

void main() {
  test('lists the 21 sections with unique titles', () {
    final titles = [for (final s in gallerySections) s.title];

    expect(titles, hasLength(21));
    expect(titles.toSet(), hasLength(21));
  });

  for (final section in gallerySections) {
    for (final locale in ComponentLayout.locales) {
      for (final scale in const [1.0, ComponentLayout.largeTextScale]) {
        testWidgets(
          '${section.title} ${locale.languageCode} '
          '${scale.toStringAsFixed(1)} builds',
          (tester) async {
            await tester.pumpApp(
              // A Builder so the margin is read after ScreenUtil is set up.
              Builder(
                builder: (_) => GalleryFrame(
                  state: GalleryState(locale: locale, textScale: scale),
                  child: Scaffold(
                    body: SingleChildScrollView(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.screenMargin,
                      ),
                      child: section.build(),
                    ),
                  ),
                ),
              ),
              locale: locale,
              size: ComponentLayout.smallSize,
              settle: false,
            );
            await tester.pump(AppMotion.stateChange);

            expect(find.text(section.title), findsWidgets);
            expectNoOverflow(tester);
          },
        );
      }
    }
  }
}
