// What screen readers hear for the catalogue's logos and photos (spec 005,
// FR-039): "{university} logo", "Photo of {university}", "Image of
// {programme}", only when there is an image to show.
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/universities_carousel.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_header.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const String _name = 'جامعة APU';
final Uri _logo = Uri.parse('https://abeereducation.com/storage/logo.png');
final Uri _photo = Uri.parse('https://abeereducation.com/storage/photo.jpg');

University _university({bool images = true}) => University(
  id: 1,
  name: _name,
  country: 'Malaysia',
  logoUrl: images ? _logo : null,
  photoUrl: images ? _photo : null,
);

void main() {
  group('labels', () {
    for (final (locale, l10n) in [
      (const Locale('en'), _en),
      (const Locale('ar'), _ar),
    ]) {
      testWidgets('${locale.languageCode}: each label names the image, with '
          'the name isolated; none without an image', (tester) async {
        late BuildContext context;
        await pumpComponent(tester, (c) {
          context = c;
          return const SizedBox.shrink();
        }, locale: locale);
        expect(
          CatalogueImages.logoLabel(context, _logo, _name),
          l10n.universityLogoLabel(isolate(_name)),
        );
        expect(
          CatalogueImages.photoLabel(context, _photo, _name),
          l10n.universityPhotoLabel(isolate(_name)),
        );
        expect(
          CatalogueImages.programmeImageLabel(context, _photo, 'Diploma'),
          l10n.programmeImageLabel(isolate('Diploma')),
        );
        expect(CatalogueImages.logoLabel(context, null, _name), isNull);
        expect(CatalogueImages.photoLabel(context, null, _name), isNull);
        expect(
          CatalogueImages.programmeImageLabel(context, null, 'Diploma'),
          isNull,
        );
      });
    }
  });

  group('on screen', () {
    Future<void> check(
      WidgetTester tester,
      Widget Function(University university) build,
      List<String> labels,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await pumpComponent(tester, (_) => build(_university()));
        for (final label in labels) {
          expect(find.bySemanticsLabel(RegExp(label)), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpComponent(tester, (_) => build(_university(images: false)));
        for (final label in labels) {
          expect(find.bySemanticsLabel(RegExp(label)), findsNothing);
        }
      } finally {
        semantics.dispose();
      }
    }

    testWidgets("U.7's header announces the logo", (tester) async {
      await check(tester, (u) => UniversityHeader(university: u), [
        _en.universityLogoLabel(isolate(_name)),
      ]);
    });

    testWidgets("U.1's carousel card announces the photo and the logo", (
      tester,
    ) async {
      await check(
        tester,
        (u) => UniversitiesCarousel(
          universities: [u],
          onSeeAll: () {},
          onUniversity: (_) {},
        ),
        [
          _en.universityPhotoLabel(isolate(_name)),
          _en.universityLogoLabel(isolate(_name)),
        ],
      );
    });
  });
}
