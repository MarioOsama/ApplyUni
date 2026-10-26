import 'package:apply_uni_app/app/dev/gallery/gallery_cubit.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_page.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_sections.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/component_harness.dart';
import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

/// The direction and text scale the first section shows.
(TextDirection, double) _shown(WidgetTester tester) {
  final context = tester.element(find.text(gallerySections.first.title));
  return (
    Directionality.of(context),
    MediaQuery.textScalerOf(context).scale(10) / 10,
  );
}

void main() {
  group('GalleryPage toggles', () {
    testWidgets('switch the specimens, not the app language', (tester) async {
      final setLanguage = MockSetLanguageUseCase();
      final resolve = MockResolveInitialLanguageUseCase();
      registerFallbackValue(AppLanguage.en);
      when(() => resolve(any())).thenAnswer((_) async => AppLanguage.en);
      final localeCubit = LocaleCubit(
        resolveInitialLanguage: resolve,
        setLanguage: setLanguage,
        logger: MockAppLogger(),
      );
      addTearDown(localeCubit.close);
      await localeCubit.init(const []);
      final before = localeCubit.state;

      await tester.pumpApp(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: localeCubit),
            BlocProvider(create: (_) => GalleryCubit()),
          ],
          child: const GalleryPage(),
        ),
        size: ComponentLayout.smallSize,
        settle: false,
      );
      await tester.pump();
      expect(_shown(tester), (TextDirection.ltr, 1.0));

      await tester.tap(find.text('AR'));
      await tester.pump();
      expect(_shown(tester), (TextDirection.rtl, 1.0));
      expect(find.text('EN'), findsOneWidget);

      await tester.tap(find.text('Text 1.3×'));
      await tester.pump();
      expect(_shown(tester), (TextDirection.rtl, 1.3));

      await tester.tap(find.text('EN'));
      await tester.tap(find.text('Text 1.0×'));
      await tester.pump();
      expect(_shown(tester), (TextDirection.ltr, 1.0));

      expect(localeCubit.state, before);
      verifyNever(() => setLanguage(any()));
      expectNoOverflow(tester);
    });
  });
}
