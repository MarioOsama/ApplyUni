import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../../helpers/pump_app.dart';

const _homeKey = Key('home');

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  // A minimal router: a placeholder home, and the page under test as the
  // error builder, which is how the app shows it.
  GoRouter createRouter() {
    final router = GoRouter(
      initialLocation: '/missing',
      routes: [
        GoRoute(
          name: AppRoutes.home,
          path: AppRoutes.homePath,
          builder: (_, _) => const SizedBox(key: _homeKey),
        ),
      ],
      errorBuilder: (_, _) => const NotFoundPage(),
    );
    addTearDown(router.dispose);
    return router;
  }

  group('NotFoundPage', () {
    testWidgets('shows the English title, message and button', (
      tester,
    ) async {
      await tester.pumpRouterApp(createRouter());

      expect(find.text(en.notFoundTitle), findsOneWidget);
      expect(find.text(en.notFoundMessage), findsOneWidget);
      expect(find.widgetWithText(FilledButton, en.goHome), findsOneWidget);
    });

    testWidgets('shows the Arabic title, right to left', (tester) async {
      await tester.pumpRouterApp(createRouter(), locale: const Locale('ar'));

      expect(find.text(ar.notFoundTitle), findsOneWidget);
      expect(find.text(ar.notFoundMessage), findsOneWidget);
      expect(find.widgetWithText(FilledButton, ar.goHome), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(NotFoundPage))),
        TextDirection.rtl,
      );
    });

    testWidgets('"Go home" navigates to home', (tester) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      await tester.tap(find.widgetWithText(FilledButton, en.goHome));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.homePath,
      );
      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byType(NotFoundPage), findsNothing);
    });

    testWidgets('meets the Android tap target guideline', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpRouterApp(createRouter());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        'does not overflow at text scale 1.3 on a small screen '
        '(${locale.languageCode})',
        (tester) async {
          await tester.pumpRouterApp(
            createRouter(),
            locale: locale,
            size: const Size(320, 568),
            textScale: 1.3,
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
