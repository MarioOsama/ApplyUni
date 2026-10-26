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
        '/explore/dev-sub',
        '/nowhere',
        '',
      ]) {
        expect(accessOf(path), RouteAccess.accountOnly, reason: path);
      }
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
      '/dev',
      '/sign-in',
      '/account-created',
    };
    bool matches(String path) => known.contains(Uri.parse(path).path);

    test('a known app path is valid, with or without a query', () {
      expect(isValidReturnPath('/saved', matches), isTrue);
      expect(isValidReturnPath('/applications/42', matches), isTrue);
      expect(isValidReturnPath('/explore?q=cairo', matches), isTrue);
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
        '/account-created',
        '/account-created?from=%2Fsaved',
      ]) {
        expect(isValidReturnPath(from, matches), isFalse, reason: from);
      }
    });

    test('a malformed URI is dropped', () {
      expect(isValidReturnPath('/%zz', matches), isFalse);
    });
  });
}
