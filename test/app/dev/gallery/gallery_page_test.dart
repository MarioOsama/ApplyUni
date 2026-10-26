import 'package:apply_uni_app/app/dev/gallery/gallery_cubit.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_frame.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_page.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_sections.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/component_harness.dart';
import '../../../helpers/mocks.dart';
import '../../../helpers/pump_app.dart';

/// The gallery's own scrolling list (sections may hold other scrollables).
Finder _list() => find
    .descendant(
      of: find.byType(GalleryFrame),
      matching: find.byType(Scrollable),
    )
    .first;

/// The direction, font family and text scale the first title is shown in.
(TextDirection, String?, double) _shown(WidgetTester tester) {
  final context = tester.element(find.text(gallerySections.first.title).first);
  return (
    Directionality.of(context),
    DefaultTextStyle.of(context).style.fontFamily ??
        Theme.of(context).textTheme.bodyMedium?.fontFamily,
    MediaQuery.textScalerOf(context).scale(10) / 10,
  );
}

/// Scrolls down through the lazy list until each section title has been
/// found, checking for exceptions after every step.
Future<void> _scrollAll(WidgetTester tester, String state) async {
  for (final section in gallerySections) {
    await tester.scrollUntilVisible(
      find.text(section.title),
      300,
      scrollable: _list(),
      maxScrolls: 400,
    );
    await tester.pump(AppMotion.stateChange);
    expectNoOverflow(tester, reason: '[$state] "${section.title}"');
  }
  // Back to the top for the next state.
  await tester.scrollUntilVisible(
    find.text(gallerySections.first.title),
    -600,
    scrollable: _list(),
    maxScrolls: 400,
  );
  await tester.pump(AppMotion.stateChange);
  expectNoOverflow(tester, reason: '[$state] back to top');
}

void main() {
  group('GalleryPage', () {
    testWidgets('scrolls every section in en/ar x 1.0/1.3 without errors', (
      tester,
    ) async {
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
      await tester.pump(AppMotion.stateChange);
      expect(_shown(tester).$1, TextDirection.ltr);
      expect(_shown(tester).$2, contains('Cairo'));

      Future<void> tapAndPump(String text) async {
        await tester.tap(find.text(text));
        await tester.pump(AppMotion.stateChange);
      }

      // en 1.0
      expect(_shown(tester).$1, TextDirection.ltr);
      expect(_shown(tester).$3, 1.0);
      await _scrollAll(tester, 'en 1.0');

      // en 1.3
      await tapAndPump('Text 1.3×');
      expect(_shown(tester).$1, TextDirection.ltr);
      expect(_shown(tester).$3, 1.3);
      await _scrollAll(tester, 'en 1.3');

      // ar 1.3
      await tapAndPump('AR');
      expect(_shown(tester).$1, TextDirection.rtl);
      expect(_shown(tester).$2, contains('Cairo'));
      expect(_shown(tester).$3, 1.3);
      await _scrollAll(tester, 'ar 1.3');

      // ar 1.0
      await tapAndPump('Text 1.0×');
      expect(_shown(tester).$1, TextDirection.rtl);
      expect(_shown(tester).$3, 1.0);
      await _scrollAll(tester, 'ar 1.0');

      // Back to English with no restart (US4 #2, SC-006).
      await tapAndPump('EN');
      expect(_shown(tester).$1, TextDirection.ltr);
      expect(_shown(tester).$3, 1.0);

      // The gallery's toggles never touch the app's language.
      expect(localeCubit.state, before);
      verifyNever(() => setLanguage(any()));
      expectNoOverflow(tester);
    });
  });
}
