import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';

const _homeKey = Key('home');
const _pageKey = Key('page');
const _pagePath = '/page';
const _pushedNotFoundPath = '/page/not-found';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  // A minimal router: a placeholder home, a page with a child route that
  // builds the page under test (so it can be pushed on top of something),
  // and the page under test as the error builder, which is how the app
  // shows it.
  GoRouter createRouter({String initialLocation = '/missing'}) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          name: AppRoutes.home,
          path: AppRoutes.homePath,
          builder: (_, _) => const SizedBox(key: _homeKey),
        ),
        GoRoute(
          path: _pagePath,
          builder: (_, _) => const SizedBox(key: _pageKey),
          routes: [
            GoRoute(
              path: 'not-found',
              builder: (_, _) => const NotFoundPage(),
            ),
          ],
        ),
      ],
      errorBuilder: (_, _) => const NotFoundPage(),
    );
    addTearDown(router.dispose);
    return router;
  }

  String pathOf(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  /// The nav bar's back control.
  Finder backControl() => find.descendant(
    of: find.byType(AppAppBar),
    matching: find.byIcon(AppIcons.chevronLeft),
  );

  /// The "Go home" button in the empty state.
  Finder goHomeButton(String label) => find.descendant(
    of: find.byType(AppEmptyState),
    matching: find.widgetWithText(AppButton, label),
  );

  group('NotFoundPage', () {
    for (final (locale, l10n) in [
      (const Locale('en'), en),
      (const Locale('ar'), ar),
    ]) {
      testWidgets('shows the back bar and the neutral empty state '
          '(${locale.languageCode})', (tester) async {
        await tester.pumpRouterApp(createRouter(), locale: locale);

        final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
        expect(bar.title, l10n.notFoundTitle);
        expect(bar.onBack, isNotNull, reason: 'a null onBack disables it');
        expect(backControl(), findsOneWidget);

        final empty = tester.widget<AppEmptyState>(
          find.byType(AppEmptyState),
        );
        expect(empty.tone, AppEmptyTone.neutral);
        expect(empty.icon, AppIcons.searchX);
        expect(empty.title, l10n.notFoundTitle);
        expect(empty.body, l10n.notFoundMessage);
        expect(empty.primaryLabel, l10n.goHome);

        // The title shows twice: in the nav bar and in the empty state.
        expect(find.text(l10n.notFoundTitle), findsNWidgets(2));
        expect(find.text(l10n.notFoundMessage), findsOneWidget);
        // Navy on Ghost (about 14:1). Asserted as tokens because Flutter's
        // pixel-sampling contrast guideline misreads this thin 15-pt text
        // (see responsive_layout_test.dart).
        expect(
          tester.widget<Text>(find.text(l10n.notFoundMessage)).style?.color,
          AppColors.navy,
        );
        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          AppColors.ghost,
        );
        expect(goHomeButton(l10n.goHome), findsOneWidget);
        expect(find.byIcon(AppIcons.searchX), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(NotFoundPage))),
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
      });
    }

    testWidgets('"Go home" navigates to home', (tester) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);

      await tester.tap(goHomeButton(en.goHome));
      await tester.pumpAndSettle();

      expect(pathOf(router), AppRoutes.homePath);
      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byType(NotFoundPage), findsNothing);
    });

    testWidgets('back goes home when there is nothing to pop (deep link)', (
      tester,
    ) async {
      final router = createRouter();
      await tester.pumpRouterApp(router);
      expect(router.canPop(), isFalse);

      await tester.tap(backControl());
      await tester.pumpAndSettle();

      expect(pathOf(router), AppRoutes.homePath);
      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byType(NotFoundPage), findsNothing);
    });

    testWidgets('back pops to the previous page when there is one', (
      tester,
    ) async {
      final router = createRouter(initialLocation: _pagePath);
      await tester.pumpRouterApp(router);
      unawaited(router.push<void>(_pushedNotFoundPath));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundPage), findsOneWidget);

      await tester.tap(backControl());
      await tester.pumpAndSettle();

      expect(pathOf(router), _pagePath);
      expect(find.byKey(_pageKey), findsOneWidget);
      expect(find.byKey(_homeKey), findsNothing);
      expect(find.byType(NotFoundPage), findsNothing);
    });

    testWidgets('meets the Android tap target guideline', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpRouterApp(createRouter());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    for (final locale in ComponentLayout.locales) {
      for (final size in const [
        ComponentLayout.smallSize,
        ComponentLayout.largeSize,
      ]) {
        testWidgets(
          'does not overflow at text scale 1.3 on '
          '${size.width.toInt()}x${size.height.toInt()} '
          '(${locale.languageCode})',
          (tester) async {
            await tester.pumpRouterApp(
              createRouter(),
              locale: locale,
              size: size,
              textScale: ComponentLayout.largeTextScale,
            );

            expectNoOverflow(tester);
          },
        );
      }
    }
  });
}
