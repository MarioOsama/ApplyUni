import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockGoRouterState extends Mock implements GoRouterState {}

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

    test(
      "spec 009's paths, and the in-flow set that stays out of authPaths",
      () {
        expect(AppRoutes.completeAccountPath, '/complete-account');
        expect(AppRoutes.linkAccountPath, '/link-account');
        expect(AppRoutes.linkExistingPath, '/link-existing');
        expect(AppRoutes.profileDetailsPath, '/profile/details');
        expect(
          AppRoutes.connectedAccountsPath,
          '/profile/connected-accounts',
        );
        expect(AppRoutes.deleteAccountPath, '/profile/delete-account');
        expect(
          AppRoutes.deleteAccountConfirmPath,
          '/profile/delete-account/confirm-identity',
        );
        expect(AppRoutes.contactPath, '/contact');
        expect(AppRoutes.devFirebaseTokenPath, '/dev/firebase-token');
        expect(AppRoutes.socialFlowPaths, {
          '/complete-account',
          '/link-account',
          '/link-existing',
        });
        // authPaths is what a signed-in student leaves; the in-flow screens are
        // guarded by their own pending sign-in instead.
        expect(
          AppRoutes.authPaths.intersection(AppRoutes.socialFlowPaths),
          isEmpty,
        );
      },
    );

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
        AppRoutes.completeAccount,
        AppRoutes.linkAccount,
        AppRoutes.linkExisting,
        AppRoutes.profileDetails,
        AppRoutes.connectedAccounts,
        AppRoutes.deleteAccount,
        AppRoutes.deleteAccountConfirm,
        AppRoutes.contact,
        AppRoutes.devFirebaseToken,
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
        AppRoutes.exploreFieldPath,
        AppRoutes.universitiesPath,
        AppRoutes.universityPath,
        AppRoutes.universityProgrammesPath,
        AppRoutes.programmePath,
        AppRoutes.notificationsPath,
      ];
      expect(paths.toSet(), hasLength(paths.length));
      expect(paths, everyElement(startsWith('/')));
    });
  });

  group('catalogue routes (spec 005, catalogue-routing §1)', () {
    test('sit at their contract paths', () {
      expect(AppRoutes.exploreFieldPath, '/explore/field/:fieldId');
      expect(AppRoutes.universitiesPath, '/explore/universities');
      expect(AppRoutes.universityPath, '/explore/university/:universityId');
      expect(
        AppRoutes.universityProgrammesPath,
        '/explore/university/:universityId/programmes',
      );
      expect(AppRoutes.programmePath, '/explore/programme/:programmeId');
      expect(AppRoutes.notificationsPath, '/notifications');
    });

    test('have unique names', () {
      final names = [
        AppRoutes.exploreField,
        AppRoutes.universities,
        AppRoutes.university,
        AppRoutes.universityProgrammes,
        AppRoutes.programme,
        AppRoutes.notifications,
        AppRoutes.explore,
      ];
      expect(names.toSet(), hasLength(names.length));
    });

    test('the query keys', () {
      expect(AppRoutes.levelQuery, 'level');
      expect(AppRoutes.focusQuery, 'focus');
    });

    test('the location helpers carry the level when set', () {
      expect(
        AppRoutes.fieldLocation(3, levelId: 6),
        '/explore/field/3?level=6',
      );
      expect(
        AppRoutes.fieldsLocation(levelId: 6),
        '/explore/fields?level=6',
      );
      expect(
        AppRoutes.universitiesLocation(focus: true, levelId: 6),
        '/explore/universities?focus=1&level=6',
      );
      expect(
        AppRoutes.universityLocation(7, levelId: 6),
        '/explore/university/7?level=6',
      );
      expect(
        AppRoutes.universityProgrammesLocation(7, levelId: 6),
        '/explore/university/7/programmes?level=6',
      );
      expect(
        AppRoutes.programmeLocation(42, levelId: 6),
        '/explore/programme/42?level=6',
      );
    });

    test('a null level and no focus leave no query', () {
      expect(AppRoutes.fieldLocation(3), '/explore/field/3');
      expect(AppRoutes.fieldsLocation(), '/explore/fields');
      expect(AppRoutes.universitiesLocation(), '/explore/universities');
      expect(AppRoutes.universityLocation(7), '/explore/university/7');
      expect(
        AppRoutes.universityProgrammesLocation(7),
        '/explore/university/7/programmes',
      );
      expect(AppRoutes.programmeLocation(42), '/explore/programme/42');
    });

    test('a pending save adds save=1 after the level (spec 006, R9)', () {
      expect(
        AppRoutes.programmeLocation(42, save: true),
        '/explore/programme/42?save=1',
      );
      expect(
        AppRoutes.programmeLocation(42, levelId: 6, save: true),
        '/explore/programme/42?level=6&save=1',
      );
      expect(
        AppRoutes.programmeLocation(42, levelId: 6),
        '/explore/programme/42?level=6',
      );
    });

    test("F.9's return location survives `from`, and is a valid return "
        'path with its query', () {
      final returnTo = AppRoutes.programmeLocation(42, levelId: 6, save: true);
      final signIn = Uri.parse(
        AppRoutes.withFrom(AppRoutes.signInPath, returnTo),
      );
      expect(signIn.queryParameters[AppRoutes.fromQuery], returnTo);
      expect(
        isValidReturnPath(
          signIn.queryParameters[AppRoutes.fromQuery],
          (path) => Uri.parse(path).path == '/explore/programme/42',
        ),
        isTrue,
      );
    });
  });

  group('spec 006 routes (routing-and-slots §1)', () {
    test('sit at their contract paths', () {
      expect(AppRoutes.pickUniversitiesPath, '/explore/pick-universities');
      expect(AppRoutes.comparePath, '/explore/compare');
      expect(AppRoutes.applyFormPath, '/apply');
      expect(AppRoutes.applyReviewPath, '/apply/review');
      expect(AppRoutes.applySentPath, '/apply/sent');
      expect(AppRoutes.saveQuery, 'save');
    });
  });

  group('spec 007 routes (routing-and-slots §1)', () {
    test('application details sit under the Applications tab', () {
      expect(AppRoutes.applicationDetails, 'applicationDetails');
      expect(AppRoutes.applicationDetailsPath(25), '/applications/25');
      expect(AppRoutes.applicationDetailsPattern, '/applications/:id');
    });

    test('My documents sits at /documents', () {
      expect(AppRoutes.documents, 'documents');
      expect(AppRoutes.documentsPath, '/documents');
    });

    test('a preview is /documents/<file id>', () {
      expect(AppRoutes.documentPreview, 'documentPreview');
      expect(AppRoutes.documentPreviewPath(18), '/documents/18');
      expect(AppRoutes.documentPreviewPath(1), '/documents/1');
      expect(AppRoutes.documentPreviewPattern, '/documents/:id');
      expect(AppRoutes.documentIdParam, 'id');
    });

    test('the route names are unique and new', () {
      final names = [
        AppRoutes.applications,
        AppRoutes.applicationDetails,
        AppRoutes.documents,
        AppRoutes.documentPreview,
      ];
      expect(names.toSet(), hasLength(names.length));
    });

    test('every path is account-only except the Applications tab root', () {
      for (final path in [
        AppRoutes.applicationDetailsPath(25),
        AppRoutes.documentsPath,
        AppRoutes.documentPreviewPath(1),
        AppRoutes.documentPreviewPath(18),
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
      expect(
        accessOf(AppRoutes.applicationsPath),
        RouteAccess.guestAllowed,
      );
    });
  });

  group('notifications (spec 008)', () {
    GoRouterState stateAt(String location) {
      final state = _MockGoRouterState();
      when(() => state.uri).thenReturn(Uri.parse(location));
      return state;
    }

    test('notificationsLocation is the path, with the id when given', () {
      expect(AppRoutes.notificationsLocation(), '/notifications');
      expect(
        AppRoutes.notificationsLocation(highlight: 12),
        '/notifications?highlight=12',
      );
      expect(AppRoutes.highlightQuery, 'highlight');
    });

    test('highlightOf reads a positive integer', () {
      expect(
        AppRoutes.highlightOf(stateAt('/notifications?highlight=12')),
        12,
      );
    });

    test('highlightOf ignores a missing, zero, negative or bad value', () {
      for (final location in [
        '/notifications',
        '/notifications?highlight=',
        '/notifications?highlight=0',
        '/notifications?highlight=-3',
        '/notifications?highlight=abc',
        '/notifications?highlight=1.5',
      ]) {
        expect(
          AppRoutes.highlightOf(stateAt(location)),
          isNull,
          reason: location,
        );
      }
    });
  });
}
