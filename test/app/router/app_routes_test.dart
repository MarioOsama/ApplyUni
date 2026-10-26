import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRoutes', () {
    test('keeps home at / (contracts/app-shell.md)', () {
      expect(AppRoutes.home, 'home');
      expect(AppRoutes.homePath, '/');
    });

    test('puts the tab roots at their contract paths', () {
      expect(
        [
          AppRoutes.explorePath,
          AppRoutes.savedPath,
          AppRoutes.applicationsPath,
          AppRoutes.profilePath,
        ],
        ['/explore', '/saved', '/applications', '/profile'],
      );
    });

    test('puts the root-navigator dev routes under /dev', () {
      expect(AppRoutes.devToolsPath, '/dev');
      expect(AppRoutes.devGalleryPath, '/dev/gallery');
      expect(AppRoutes.devFlowPath, '/dev/flow');
    });

    test('keeps the dev tab sub-screen path relative to its tab', () {
      expect(AppRoutes.devTabSubPath, 'dev-sub');
      expect(AppRoutes.devTabSubPath, isNot(startsWith('/')));
    });

    test('names every route uniquely, including each tab dev sub-screen', () {
      // go_router asserts on a duplicate name, and the dev sub-screen is
      // nested once per tab.
      final names = [
        AppRoutes.home,
        AppRoutes.explore,
        AppRoutes.saved,
        AppRoutes.applications,
        AppRoutes.profile,
        AppRoutes.devTools,
        AppRoutes.devGallery,
        AppRoutes.devFlow,
        for (final tab in AppTab.values) AppRoutes.devTabSubOf(tab.routeName),
      ];
      expect(names.toSet(), hasLength(names.length));
    });

    test('derives each dev sub-screen name from its tab', () {
      expect(
        AppRoutes.devTabSubOf(AppRoutes.explore),
        allOf(contains(AppRoutes.devTabSub), contains(AppRoutes.explore)),
      );
    });

    test('has unique absolute paths', () {
      final paths = [
        AppRoutes.homePath,
        AppRoutes.explorePath,
        AppRoutes.savedPath,
        AppRoutes.applicationsPath,
        AppRoutes.profilePath,
        AppRoutes.devToolsPath,
        AppRoutes.devGalleryPath,
        AppRoutes.devFlowPath,
      ];
      expect(paths.toSet(), hasLength(paths.length));
      expect(paths, everyElement(startsWith('/')));
    });
  });
}
