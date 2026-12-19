import 'package:apply_uni_app/app/dev/dev_routes_factory.dart';
import 'package:apply_uni_app/app/dev/dev_tools_page.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/fake_social_auth_service.dart';
import 'dev_app_harness.dart';

/// The `GoRoute`s in [routes], failing if any route is of another kind.
List<GoRoute> _goRoutes(List<RouteBase> routes) {
  expect(routes, everyElement(isA<GoRoute>()));
  return routes.cast<GoRoute>();
}

/// Services that do nothing: these tests only read the routes.
final _services = DevServices(
  simulateSessionExpiry: () {},
  socialAuth: FakeSocialAuthService(),
);

void main() {
  group('createDevRoutes', () {
    test('puts /dev and every dev screen, from /dev/gallery to '
        '/dev/notifications, on the root navigator', () {
      final routes = _goRoutes(createDevRoutes(_services).routes);

      expect(
        [for (final r in routes) (r.name, r.path)],
        [
          (AppRoutes.devTools, AppRoutes.devToolsPath),
          (AppRoutes.devGallery, AppRoutes.devGalleryPath),
          (AppRoutes.devFlow, AppRoutes.devFlowPath),
          (AppRoutes.devRecovery, AppRoutes.devRecoveryPath),
          (AppRoutes.devCatalogue, AppRoutes.devCataloguePath),
          (AppRoutes.devApply, AppRoutes.devApplyPath),
          (AppRoutes.devSaved, AppRoutes.devSavedPath),
          (AppRoutes.devCompare, AppRoutes.devComparePath),
          (AppRoutes.devApplications, AppRoutes.devApplicationsPath),
          (AppRoutes.devDocuments, AppRoutes.devDocumentsPath),
          (AppRoutes.devNotifications, AppRoutes.devNotificationsPath),
          (AppRoutes.devFirebaseToken, AppRoutes.devFirebaseTokenPath),
        ],
      );
      for (final route in routes) {
        expect(
          route.parentNavigatorKey,
          same(AppRouter.rootNavigatorKey),
          reason: '${route.path} must cover the tab bar',
        );
      }
    });

    test('nests exactly one dev-sub route in each tab', () {
      final dev = createDevRoutes(_services);

      for (final tab in AppTab.values) {
        final routes = _goRoutes(dev.tabSubRoutes(tab));
        expect(routes, hasLength(1), reason: tab.name);
        expect(routes.single.path, AppRoutes.devTabSubPath);
        expect(routes.single.name, AppRoutes.devTabSubOf(tab.routeName));
        // In the tab's branch, not on the root navigator.
        expect(routes.single.parentNavigatorKey, isNull);
      }
    });

    test('names every route uniquely, as go_router requires', () {
      final dev = createDevRoutes(_services);
      final names = [
        for (final route in _goRoutes(dev.routes)) route.name,
        for (final tab in AppTab.values)
          for (final route in _goRoutes(dev.tabSubRoutes(tab))) route.name,
        for (final tab in AppTab.values) tab.routeName,
        AppRoutes.home,
      ];

      expect(names, everyElement(isNotNull));
      expect(names.toSet(), hasLength(names.length));
    });
  });

  group('the Dev tools entry', () {
    final harness = DevAppHarness();

    setUp(harness.setUp);
    tearDown(harness.tearDown);

    for (final language in AppLanguage.values) {
      final label = lookupAppLocalizations(language.locale).devToolsLabel;
      for (final size in const [
        ComponentLayout.smallSize,
        ComponentLayout.largeSize,
      ]) {
        testWidgets('shows on every tab with no overflow in '
            '${language.name}, ${size.width.toStringAsFixed(0)}x'
            '${size.height.toStringAsFixed(0)} @1.3', (tester) async {
          final router = await harness.pump(
            tester,
            language: language,
            size: size,
            textScale: ComponentLayout.largeTextScale,
          );

          for (final tab in AppTab.values) {
            router.go(tab.path);
            await tester.pumpAndSettle();

            expectNoOverflow(tester, reason: tab.name);
            final entry = find.descendant(
              of: find.byType(
                tab == AppTab.explore ? ExplorePage : TabPlaceholderPage,
              ),
              matching: find.widgetWithText(AppButton, label),
            );
            // Explore ends with every field and the universities: the
            // entry is at the end of its scroll.
            if (tab == AppTab.explore) {
              await tester.scrollUntilVisible(
                entry,
                500,
                scrollable: find
                    .descendant(
                      of: find.byType(ExplorePage),
                      matching: find.byType(Scrollable),
                    )
                    .first,
              );
              expectNoOverflow(tester, reason: tab.name);
            }
            expect(entry, findsOneWidget, reason: tab.name);
            expect(tester.widget<AppButton>(entry).icon, AppIcons.cog);
          }
        });
      }
    }

    testWidgets('pushes Dev tools over the tab, so back returns to it', (
      tester,
    ) async {
      final router = await harness.pump(tester);
      // Not Explore: going home would also land there, and this must tell
      // a push apart from a go.
      router.go(AppRoutes.savedPath);
      await tester.pumpAndSettle();

      final entry = find.widgetWithText(
        AppButton,
        lookupAppLocalizations(AppLanguage.en.locale).devToolsLabel,
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();

      expect(find.byType(DevToolsPage), findsOneWidget);
      expect(locationOf(router), AppRoutes.devToolsPath);

      await tester.tap(find.byIcon(AppIcons.chevronLeft));
      await tester.pumpAndSettle();

      expect(find.byType(DevToolsPage), findsNothing);
      expect(locationOf(router), AppRoutes.savedPath);
      expect(selectedTab(tester), AppTab.saved);
    });
  });
}
