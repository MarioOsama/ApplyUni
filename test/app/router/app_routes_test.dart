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

    test('puts the auth routes at their contract paths (spec 003)', () {
      expect(AppRoutes.welcomePath, '/welcome');
      expect(AppRoutes.howItWorksPath, '/welcome/how-it-works');
      expect(AppRoutes.signUpPath, '/sign-up');
      expect(AppRoutes.accountCreatedPath, '/account-created');
      expect(AppRoutes.signInPath, '/sign-in');
      expect(AppRoutes.forgotPasswordPath, '/forgot-password');
    });

    test('puts the spec 004 routes at their contract paths', () {
      expect(AppRoutes.forgotPasswordCodePath, '/forgot-password/code');
      expect(
        AppRoutes.forgotPasswordNewPath,
        '/forgot-password/new-password',
      );
      expect(AppRoutes.forgotPasswordDonePath, '/forgot-password/done');
      expect(AppRoutes.changePasswordPath, '/profile/change-password');
      expect(
        AppRoutes.changePasswordResetPath,
        '/profile/change-password/reset',
      );
      expect(
        AppRoutes.changePasswordResetCodePath,
        '/profile/change-password/reset/code',
      );
      expect(
        AppRoutes.changePasswordResetNewPath,
        '/profile/change-password/reset/new-password',
      );
    });

    test('the public auth paths leave out Account created', () {
      expect(AppRoutes.authPaths, {
        '/welcome',
        '/welcome/how-it-works',
        '/sign-up',
        '/sign-in',
        '/forgot-password',
        '/forgot-password/code',
        '/forgot-password/new-password',
        '/forgot-password/done',
      });
      expect(
        AppRoutes.authPaths,
        isNot(contains(AppRoutes.accountCreatedPath)),
      );
    });

    test('names the auth query keys', () {
      expect(AppRoutes.fromQuery, 'from');
      expect(AppRoutes.reasonQuery, 'reason');
      expect(AppRoutes.reasonExpired, 'expired');
      expect(AppRoutes.stepQuery, 'step');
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
        AppRoutes.welcome,
        AppRoutes.howItWorks,
        AppRoutes.signUp,
        AppRoutes.accountCreated,
        AppRoutes.signIn,
        AppRoutes.forgotPassword,
        AppRoutes.forgotPasswordCode,
        AppRoutes.forgotPasswordNew,
        AppRoutes.forgotPasswordDone,
        AppRoutes.changePassword,
        AppRoutes.changePasswordReset,
        AppRoutes.changePasswordResetCode,
        AppRoutes.changePasswordResetNew,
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
        AppRoutes.welcomePath,
        AppRoutes.howItWorksPath,
        AppRoutes.signUpPath,
        AppRoutes.accountCreatedPath,
        AppRoutes.signInPath,
        AppRoutes.forgotPasswordPath,
        AppRoutes.forgotPasswordCodePath,
        AppRoutes.forgotPasswordNewPath,
        AppRoutes.forgotPasswordDonePath,
        AppRoutes.changePasswordPath,
        AppRoutes.changePasswordResetPath,
        AppRoutes.changePasswordResetCodePath,
        AppRoutes.changePasswordResetNewPath,
      ];
      expect(paths.toSet(), hasLength(paths.length));
      expect(paths, everyElement(startsWith('/')));
    });
  });
}
