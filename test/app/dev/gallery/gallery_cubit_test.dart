import 'package:apply_uni_app/app/dev/gallery/gallery_cubit.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GalleryCubit', () {
    test('starts in English at text scale 1.0', () {
      final state = GalleryCubit().state;

      expect(state.locale, const Locale('en'));
      expect(state.textScale, 1.0);
      expect(state.isArabic, isFalse);
      expect(state.isLargeScale, isFalse);
    });

    blocTest<GalleryCubit, GalleryState>(
      'toggleLocale goes to Arabic and back, keeping the text scale',
      build: GalleryCubit.new,
      act: (cubit) => cubit
        ..toggleTextScale()
        ..toggleLocale()
        ..toggleLocale(),
      expect: () => [
        const GalleryState(textScale: 1.3),
        const GalleryState(locale: Locale('ar'), textScale: 1.3),
        const GalleryState(textScale: 1.3),
      ],
    );

    blocTest<GalleryCubit, GalleryState>(
      'toggleTextScale goes to 1.3 and back, keeping the locale',
      build: GalleryCubit.new,
      act: (cubit) => cubit
        ..toggleLocale()
        ..toggleTextScale()
        ..toggleTextScale(),
      expect: () => [
        const GalleryState(locale: Locale('ar')),
        const GalleryState(locale: Locale('ar'), textScale: 1.3),
        const GalleryState(locale: Locale('ar')),
      ],
    );

    test('reports Arabic and the large scale', () {
      const state = GalleryState(locale: Locale('ar'), textScale: 1.3);

      expect(state.isArabic, isTrue);
      expect(state.isLargeScale, isTrue);
    });
  });
}
