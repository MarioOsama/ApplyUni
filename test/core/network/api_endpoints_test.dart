import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('publicEndpoints', () {
    test('holds exactly the five public auth paths', () {
      expect(ApiEndpoints.publicEndpoints, {
        ApiEndpoints.authLogin,
        ApiEndpoints.authCreate,
        ApiEndpoints.authForgotPassword,
        ApiEndpoints.authVerifyOtp,
        ApiEndpoints.authResetPassword,
      });
    });

    test('paths match the contract', () {
      expect(ApiEndpoints.authLogin, '/api/Auth/login');
      expect(ApiEndpoints.authCreate, '/api/Auth/create');
      expect(ApiEndpoints.authForgotPassword, '/api/Auth/forgot-password');
      expect(ApiEndpoints.authVerifyOtp, '/api/Auth/verify-otp');
      expect(ApiEndpoints.authResetPassword, '/api/Auth/reset-password');
      expect(ApiEndpoints.authLogout, '/api/Auth/logout');
      expect(ApiEndpoints.authChangePassword, '/api/Auth/change-password');
      expect(ApiEndpoints.universities, '/api/Universities');
      expect(ApiEndpoints.applicationApply, '/api/Application/apply');
      expect(ApiEndpoints.applicationMine, '/api/Application/mine');
      expect(ApiEndpoints.dropdownCountries, '/api/Dropdowns/Countries');
      expect(ApiEndpoints.application(42), '/api/Application/42');
      expect(ApiEndpoints.documentsUpload, '/api/Documents/upload');
      expect(ApiEndpoints.documentsMine, '/api/Documents/mine');
      expect(ApiEndpoints.documentsFile(21), '/api/Documents/file/21');
      expect(ApiEndpoints.documentsDelete(14), '/api/Documents/14');
      expect(
        ApiEndpoints.notificationsList,
        '/api/Notifications/GetNotifications',
      );
      expect(
        ApiEndpoints.notificationsRead,
        '/api/Notifications/ReadNotification',
      );
      expect(ApiEndpoints.contactUs, '/api/ContactUs/PostContactUs');
      expect(ApiEndpoints.wishlist, '/api/Wishlist');
      expect(ApiEndpoints.wishlistProgram(272), '/api/Wishlist/272');
    });
  });

  group('isPublic', () {
    test('true for each public path, exactly', () {
      for (final path in ApiEndpoints.publicEndpoints) {
        expect(ApiEndpoints.isPublic(path), isTrue, reason: path);
      }
    });

    test('is case-insensitive', () {
      expect(ApiEndpoints.isPublic('/api/auth/LOGIN'), isTrue);
      expect(ApiEndpoints.isPublic('/API/AUTH/CREATE'), isTrue);
      expect(ApiEndpoints.isPublic('/api/Auth/Forgot-Password'), isTrue);
    });

    test('strips the query string', () {
      expect(ApiEndpoints.isPublic('/api/Auth/verify-otp?x=1'), isTrue);
      expect(ApiEndpoints.isPublic('/api/Auth/login?'), isTrue);
    });

    test('tolerates an absolute URL', () {
      expect(
        ApiEndpoints.isPublic(
          'https://system.abeereducation.com/api/Auth/reset-password?a=b',
        ),
        isTrue,
      );
      expect(
        ApiEndpoints.isPublic(
          'https://system.abeereducation.com/api/Application/mine',
        ),
        isFalse,
      );
    });

    test('false for non-public paths', () {
      expect(ApiEndpoints.isPublic(ApiEndpoints.authLogout), isFalse);
      expect(ApiEndpoints.isPublic(ApiEndpoints.authChangePassword), isFalse);
      expect(ApiEndpoints.isPublic(ApiEndpoints.applicationMine), isFalse);
      expect(ApiEndpoints.isPublic(ApiEndpoints.application(42)), isFalse);
      expect(ApiEndpoints.isPublic(ApiEndpoints.documentsUpload), isFalse);
      expect(ApiEndpoints.isPublic(ApiEndpoints.documentsMine), isFalse);
      expect(ApiEndpoints.isPublic(ApiEndpoints.documentsFile(21)), isFalse);
      expect(ApiEndpoints.isPublic(ApiEndpoints.documentsDelete(14)), isFalse);
      // The wishlist needs a session (spec 006, research R1).
      expect(ApiEndpoints.isPublic(ApiEndpoints.wishlist), isFalse);
      expect(
        ApiEndpoints.isPublic(ApiEndpoints.wishlistProgram(272)),
        isFalse,
      );
      expect(ApiEndpoints.isPublic('/api/DoesNotExist'), isFalse);
      expect(ApiEndpoints.isPublic(''), isFalse);
    });

    test('matching is exact, not by prefix or suffix', () {
      expect(ApiEndpoints.isPublic('/api/Auth/login/extra'), isFalse);
      expect(ApiEndpoints.isPublic('/api/Auth/login/'), isFalse);
      expect(ApiEndpoints.isPublic('api/Auth/login'), isFalse);
      expect(ApiEndpoints.isPublic('/v2/api/Auth/login'), isFalse);
    });

    test('false for a malformed path', () {
      expect(ApiEndpoints.isPublic('%'), isFalse);
    });
  });

  group('provider sign-in and account removal (spec 009)', () {
    test('paths match the contract', () {
      expect(ApiEndpoints.authSocialLogin, '/api/Auth/social-login');
      expect(ApiEndpoints.authSocialLink, '/api/Auth/social-link');
      expect(ApiEndpoints.authRemoveAccount, '/api/Auth/remove-account');
    });

    test('none is public: Connect and deletion send the session token', () {
      for (final path in [
        ApiEndpoints.authSocialLogin,
        ApiEndpoints.authSocialLink,
        ApiEndpoints.authRemoveAccount,
      ]) {
        expect(ApiEndpoints.publicEndpoints, isNot(contains(path)));
        expect(ApiEndpoints.isPublic(path), isFalse, reason: path);
      }
    });
  });

  group('catalogue (spec 005)', () {
    test('paths match the catalogue contract', () {
      expect(ApiEndpoints.departments, '/api/departments');
      expect(ApiEndpoints.degrees, '/api/degrees');
      expect(ApiEndpoints.programs, '/api/programs');
      expect(ApiEndpoints.program(42), '/api/programs/42');
    });

    test('none is public, so a signed-in token is still sent', () {
      for (final path in [
        ApiEndpoints.universities,
        ApiEndpoints.departments,
        ApiEndpoints.degrees,
        ApiEndpoints.programs,
        ApiEndpoints.program(42),
      ]) {
        expect(ApiEndpoints.publicEndpoints, isNot(contains(path)));
        expect(ApiEndpoints.isPublic(path), isFalse, reason: path);
      }
      expect(ApiEndpoints.isPublic('/api/programs/42'), isFalse);
      expect(ApiEndpoints.isPublic('/api/programs?page=1'), isFalse);
    });
  });
}
