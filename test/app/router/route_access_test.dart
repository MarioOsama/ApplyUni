import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('accessOf', () {
    test('the auth screens are public', () {
      for (final path in [
        AppRoutes.welcomePath,
        AppRoutes.howItWorksPath,
        AppRoutes.signUpPath,
        AppRoutes.signInPath,
        AppRoutes.forgotPasswordPath,
      ]) {
        expect(accessOf(path), RouteAccess.public, reason: path);
      }
    });

    test('every password-reset step is public, for signed-out students and '
        'guests (spec 004)', () {
      for (final path in [
        AppRoutes.forgotPasswordPath,
        AppRoutes.forgotPasswordCodePath,
        AppRoutes.forgotPasswordNewPath,
        AppRoutes.forgotPasswordDonePath,
        '${AppRoutes.forgotPasswordCodePath}?from=%2Fsaved',
      ]) {
        expect(accessOf(path), RouteAccess.public, reason: path);
      }
    });

    test('Change password and its own-account reset are account-only '
        '(spec 004)', () {
      for (final path in [
        AppRoutes.changePasswordPath,
        AppRoutes.changePasswordResetPath,
        AppRoutes.changePasswordResetCodePath,
        AppRoutes.changePasswordResetNewPath,
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
    });

    test('the tab roots and / are guest-allowed', () {
      for (final path in [
        AppRoutes.homePath,
        AppRoutes.explorePath,
        AppRoutes.savedPath,
        AppRoutes.applicationsPath,
        AppRoutes.profilePath,
      ]) {
        expect(accessOf(path), RouteAccess.guestAllowed, reason: path);
      }
    });

    test('Account created and anything unknown are account-only', () {
      for (final path in [
        AppRoutes.accountCreatedPath,
        '/applications/42',
        '/nowhere',
        '',
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
    });

    test('the whole catalogue is guest-allowed (spec 006 removed P.6)', () {
      for (final path in [
        '/explore/university/7',
        '/explore/university/7/programmes',
        '/explore/programme/42',
        '/explore/field/3',
        '/explore/fields',
        '/explore/fields?level=6',
        '/explore/universities',
        '/explore/universities?focus=1&level=6',
        '/notifications',
        // The dev tab sub-screen sits under /explore/ too (dev builds only).
        '/explore/dev-sub',
        // P.6's old location, if anything still links to it.
        '/explore/programme/42/apply',
      ]) {
        expect(accessOf(path), RouteAccess.guestAllowed, reason: path);
      }
    });

    test("spec 006's routes: pick universities, compare and P.1's pending "
        'save are guest-allowed; the apply flow is account-only', () {
      for (final path in [
        AppRoutes.pickUniversitiesPath,
        AppRoutes.comparePath,
        '${AppRoutes.programmeLocation(42)}?${AppRoutes.saveQuery}=1',
      ]) {
        expect(accessOf(path), RouteAccess.guestAllowed, reason: path);
      }
      for (final path in [
        AppRoutes.applyFormPath,
        AppRoutes.applyReviewPath,
        AppRoutes.applySentPath,
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
    });

    test("spec 007's routes are account-only; the Applications tab root "
        'stays guest-allowed', () {
      for (final path in [
        '/applications/25',
        '/documents',
        '/documents/18',
        '/documents/passport?from=%2Fapply%2Freview',
        '/documents/18?from=%2Fapply%2Freview',
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
      expect(accessOf('/applications'), RouteAccess.guestAllowed);
    });

    test("spec 009's in-flow social sign-in screens are public", () {
      for (final path in [
        AppRoutes.completeAccountPath,
        AppRoutes.linkAccountPath,
        AppRoutes.linkExistingPath,
        '${AppRoutes.completeAccountPath}?from=%2Fsaved',
      ]) {
        expect(accessOf(path), RouteAccess.public, reason: path);
      }
    });

    test('Contact us is guest-allowed (spec 009 FR-052a)', () {
      expect(accessOf(AppRoutes.contactPath), RouteAccess.guestAllowed);
      expect(accessOf('/contact?x=1'), RouteAccess.guestAllowed);
      // Only the exact path: nothing below it is.
      expect(accessOf('/contact/other'), RouteAccess.accountOnly);
    });

    test("spec 009's /profile/... screens are account-only, while the Profile "
        'tab root stays guest-allowed', () {
      for (final path in [
        AppRoutes.profileDetailsPath,
        AppRoutes.connectedAccountsPath,
        AppRoutes.deleteAccountPath,
        AppRoutes.deleteAccountConfirmPath,
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
      expect(accessOf(AppRoutes.profilePath), RouteAccess.guestAllowed);
    });

    test('a path merely starting with /explore is not the catalogue', () {
      expect(accessOf('/explorer/apply'), RouteAccess.accountOnly);
      expect(accessOf('/explorex'), RouteAccess.accountOnly);
      expect(accessOf('/foo'), RouteAccess.accountOnly);
    });

    test('the query is ignored', () {
      expect(
        accessOf('/sign-in?reason=expired&from=%2Fsaved'),
        RouteAccess.public,
      );
      expect(accessOf('/explore?tab=1'), RouteAccess.guestAllowed);
    });
  });

  group('isValidReturnPath', () {
    // A fake router that knows a few paths.
    const known = {
      '/explore',
      '/saved',
      '/applications/42',
      '/documents',
      '/documents/18',
      // The route's pattern matches any segment; only digits are a file id.
      '/documents/passport',
      '/documents/1234567890',
      '/dev',
      '/sign-in',
      '/account-created',
      '/profile/change-password',
      '/profile/change-password/reset',
      '/profile/change-password/reset/code',
      '/profile/change-password/reset/new-password',
      '/forgot-password/code',
      '/complete-account',
      '/link-account',
      '/link-existing',
      '/profile/details',
      '/profile/connected-accounts',
      '/profile/delete-account',
      '/profile/delete-account/confirm-identity',
      '/contact',
    };
    bool matches(String path) => known.contains(Uri.parse(path).path);

    test('a known app path is valid, with or without a query', () {
      expect(isValidReturnPath('/saved', matches), isTrue);
      expect(isValidReturnPath('/applications/42', matches), isTrue);
      expect(isValidReturnPath('/explore?q=cairo', matches), isTrue);
    });

    test('a document preview is a return path only with a file id of one '
        'to nine digits', () {
      expect(isValidReturnPath('/documents', matches), isTrue);
      expect(isValidReturnPath('/documents/18', matches), isTrue);
      expect(isValidReturnPath('/documents/18?x=1', matches), isTrue);
      for (final from in [
        '/documents/passport',
        '/documents/1234567890',
        '/documents/',
      ]) {
        expect(isValidReturnPath(from, matches), isFalse, reason: from);
      }
    });

    test('isDocumentPreviewId: digits only, one to nine of them', () {
      for (final id in ['0', '7', '18', '123456789']) {
        expect(isDocumentPreviewId(id), isTrue, reason: id);
      }
      for (final id in [
        null,
        '',
        'passport',
        'attachment',
        '1234567890',
        '-1',
        '1.5',
        '1 ',
        ' 1',
        '١٢',
        '12a',
      ]) {
        expect(isDocumentPreviewId(id), isFalse, reason: '$id');
      }
    });

    test('a path with no route is dropped (US4 #3)', () {
      expect(isValidReturnPath('/nowhere', matches), isFalse);
    });

    test('nothing, empty or relative is dropped', () {
      expect(isValidReturnPath(null, matches), isFalse);
      expect(isValidReturnPath('', matches), isFalse);
      expect(isValidReturnPath('saved', matches), isFalse);
    });

    test('a scheme or a host is dropped', () {
      for (final from in [
        'https://evil.example',
        'https://evil.example/saved',
        '//evil.example/saved',
        'javascript:alert(1)',
        'applyuni:/saved',
      ]) {
        expect(isValidReturnPath(from, matches), isFalse, reason: from);
      }
    });

    test('an auth route or Account created is dropped (no loop)', () {
      for (final from in [
        '/sign-in',
        '/sign-in?from=%2Fsaved',
        '/sign-up',
        '/welcome',
        '/welcome/how-it-works',
        '/forgot-password',
        '/forgot-password/code',
        '/forgot-password/new-password',
        '/forgot-password/done',
        '/account-created',
        '/account-created?from=%2Fsaved',
      ]) {
        expect(isValidReturnPath(from, matches), isFalse, reason: from);
      }
    });

    test('the in-flow social sign-in screens are dropped: a new session has '
        'no pending sign-in (spec 009 R17)', () {
      for (final from in [
        '/complete-account',
        '/complete-account?from=%2Fsaved',
        '/link-account',
        '/link-existing',
      ]) {
        expect(isValidReturnPath(from, matches), isFalse, reason: from);
      }
    });

    test(
      "spec 009's profile screens and Contact us are valid return paths",
      () {
        for (final from in [
          '/profile/details',
          '/profile/connected-accounts',
          '/profile/delete-account',
          '/profile/delete-account/confirm-identity',
          '/contact',
        ]) {
          expect(isValidReturnPath(from, matches), isTrue, reason: from);
        }
      },
    );

    test('the own-account reset and everything under it is dropped '
        '(spec 004 recovery-routing §1)', () {
      for (final from in [
        '/profile/change-password/reset',
        '/profile/change-password/reset/code',
        '/profile/change-password/reset/new-password',
        '/profile/change-password/reset/new-password?x=1',
      ]) {
        expect(isValidReturnPath(from, matches), isFalse, reason: from);
      }
    });

    test('Change password itself stays a valid return path', () {
      expect(isValidReturnPath('/profile/change-password', matches), isTrue);
      // Only the reset path and its children are excluded, not a path that
      // merely starts with the same letters.
      expect(
        isValidReturnPath('/profile/change-password/resetx', (_) => true),
        isTrue,
      );
    });

    test("the application form is a valid return path (spec 006: a guest's "
        'Continue)', () {
      bool route(String path) =>
          Uri.parse(path).path == AppRoutes.applyFormPath;
      expect(isValidReturnPath(AppRoutes.applyFormPath, route), isTrue);
    });

    test("P.1 with a pending save is a valid return path (spec 006: F.9's "
        'Sign in)', () {
      final location =
          '${AppRoutes.programmeLocation(42)}?${AppRoutes.saveQuery}=1';
      expect(
        isValidReturnPath(
          location,
          (path) => Uri.parse(path).path == AppRoutes.programmeLocation(42),
        ),
        isTrue,
      );
    });

    test('a malformed URI is dropped', () {
      expect(isValidReturnPath('/%zz', matches), isFalse);
    });
  });
}
