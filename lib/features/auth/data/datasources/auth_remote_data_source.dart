import 'dart:convert';

import 'package:apply_uni_app/core/network/api_client.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/network/request_extras.dart';
import 'package:apply_uni_app/features/auth/data/models/acknowledged_model.dart';
import 'package:apply_uni_app/features/auth/data/models/change_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/forgot_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/remove_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/reset_password_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_link_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/verify_otp_request_model.dart';

/// The auth endpoints of the Abeer System API (contracts/auth-api.md, and
/// spec 004 contracts/recovery-api.md).
///
/// Every method throws 001's typed `AppException`s and nothing else.
class AuthRemoteDataSource {
  /// Creates the data source over [_client].
  const AuthRemoteDataSource(this._client);

  /// How long a reset-code request waits for its reply.
  ///
  /// The server sends the email before it answers, and one request took
  /// 52 s, so the default 30 s would end most sends on a timeout. The one
  /// exception to CLAUDE.md §5's limit, approved by Maro (spec 004 plan,
  /// Complexity Tracking; research R4).
  static const Duration forgotPasswordReceiveTimeout = Duration(seconds: 90);

  /// How long `Auth/create`, `Auth/login`, `Auth/social-login` and
  /// `Auth/social-link` wait for their reply.
  ///
  /// Dev's create and login twice took over 30 s: the account was made, but
  /// the app gave up with "taking too long", and a retry is refused as already
  /// registered. CLAUDE.md §5 lets a named endpoint wait longer when Maro
  /// approves it (2026-12-12; spec 009 plan, Complexity Tracking).
  static const Duration authWriteReceiveTimeout = Duration(seconds: 60);

  final ApiClient _client;

  /// Signs in with [request].
  Future<LoginResponseModel> login(LoginRequestModel request) => _client.post(
    ApiEndpoints.authLogin,
    body: request.toJson(),
    receiveTimeout: authWriteReceiveTimeout,
    parse: (json) => LoginResponseModel.fromJson(_asMap(json)),
  );

  /// Creates a student account with [request]. The reply holds no session.
  ///
  /// For a provider account (`request.idToken`) use [createWithToken]: its
  /// reply is a sign-in.
  Future<CreateAccountResponseModel> create(
    CreateAccountRequestModel request,
  ) => _client.post(
    ApiEndpoints.authCreate,
    body: request.toJson(),
    receiveTimeout: authWriteReceiveTimeout,
    parse: (json) => CreateAccountResponseModel.fromJson(_asMap(json)),
    // The password variant's body is as redacted as before; the token
    // variant carries a secret no key list may miss (research R19).
    extra: const {RequestExtras.logBody: false},
  );

  /// Creates a student account from a provider sign-in: [request] holds
  /// `idToken` and no password, and the reply signs the student in (spec 009,
  /// `social/create_with_token_logged_in_200.json`).
  Future<SocialLoginResponseModel> createWithToken(
    CreateAccountRequestModel request,
  ) => _client.post(
    ApiEndpoints.authCreate,
    body: request.toJson(),
    receiveTimeout: authWriteReceiveTimeout,
    extra: const {RequestExtras.logBody: false},
    parse: (json) => SocialLoginResponseModel.fromJson(_asMap(json)),
  );

  /// Signs in with a provider ID token (spec 009). Public: nobody is signed
  /// in. A reply may ask for an account or a link instead of a session.
  Future<SocialLoginResponseModel> socialLogin(
    SocialLoginRequestModel request,
  ) => _client.post(
    ApiEndpoints.authSocialLogin,
    body: request.toJson(),
    receiveTimeout: authWriteReceiveTimeout,
    extra: const {RequestExtras.logBody: false},
    parse: (json) => SocialLoginResponseModel.fromJson(_asMap(json)),
  );

  /// Links a provider to a password account (spec 009).
  ///
  /// Pass [bearer] from Connected accounts, where a session exists; the
  /// sign-in variants pass none. As for `logout`, the auth interceptor
  /// keeps the stored token over [bearer] when there is one.
  Future<SocialLoginResponseModel> socialLink(
    SocialLinkRequestModel request, {
    String? bearer,
  }) => _client.post(
    ApiEndpoints.authSocialLink,
    body: request.toJson(),
    headers: bearer == null ? null : {'Authorization': 'Bearer $bearer'},
    receiveTimeout: authWriteReceiveTimeout,
    extra: const {RequestExtras.logBody: false},
    parse: (json) => SocialLoginResponseModel.fromJson(_asMap(json)),
  );

  /// Deletes the account of the session with [bearer] (spec 009), proven by
  /// [request]. Completes on `data: true`; any other reply is a
  /// `ParseException`, so a changed reply can't pass as a deletion.
  ///
  /// [bearer] is passed explicitly, as for `logout`, so a caller can send the
  /// token it holds before it clears storage (research R10).
  Future<void> removeAccount(
    RemoveAccountRequestModel request,
    String bearer,
  ) => _client.post<void>(
    ApiEndpoints.authRemoveAccount,
    body: request.toJson(),
    headers: {'Authorization': 'Bearer $bearer'},
    extra: const {RequestExtras.logBody: false},
    parse: AcknowledgedModel.fromData,
  );

  /// Tells the server the session with [token] ended, and which push
  /// address stops receiving this student's pushes (spec 008, research R8).
  ///
  /// The token is passed explicitly because sign-out clears storage before
  /// this runs, so the auth interceptor has none to add (research R5). The
  /// body is [pushAddress] as a bare JSON string, or `""` when the phone has
  /// none. Because that string is personal data with no key for the
  /// redactor to find, the request is marked so its body is never logged
  /// (`RequestExtras.logBody`). The reply is ignored: today it is a
  /// redirect, which the client reports as an `UnknownException`.
  Future<void> logout(String token, String? pushAddress) => _client.post<void>(
    ApiEndpoints.authLogout,
    body: jsonEncode(pushAddress ?? ''),
    headers: {'Authorization': 'Bearer $token'},
    extra: const {RequestExtras.logBody: false},
    unwrap: false,
    parse: (_) {},
  );

  /// Asks for a reset code to be emailed (spec 004). Public: no token.
  ///
  /// Waits up to [forgotPasswordReceiveTimeout] for the reply; past that it
  /// throws `TimeoutException`, which the repository treats as sent.
  Future<void> forgotPassword(ForgotPasswordRequestModel request) =>
      _client.post<void>(
        ApiEndpoints.authForgotPassword,
        body: request.toJson(),
        receiveTimeout: forgotPasswordReceiveTimeout,
        parse: AcknowledgedModel.fromData,
      );

  /// Checks a reset code (spec 004). Public: no token.
  Future<void> verifyOtp(VerifyOtpRequestModel request) => _client.post<void>(
    ApiEndpoints.authVerifyOtp,
    body: request.toJson(),
    parse: AcknowledgedModel.fromData,
  );

  /// Resets the password with a code (spec 004). Public: no token.
  Future<void> resetPassword(ResetPasswordRequestModel request) =>
      _client.post<void>(
        ApiEndpoints.authResetPassword,
        body: request.toJson(),
        parse: AcknowledgedModel.fromData,
      );

  /// Changes the signed-in student's password (spec 004). Carries the
  /// session's token, so a 401 is an expiry.
  Future<void> changePassword(ChangePasswordRequestModel request) =>
      _client.post<void>(
        ApiEndpoints.authChangePassword,
        body: request.toJson(),
        parse: AcknowledgedModel.fromData,
      );

  // The parser hands over `Object?`. Anything but a JSON object throws here,
  // and the client turns that into a ParseException.
  static Map<String, dynamic> _asMap(Object? json) => switch (json) {
    final Map<String, dynamic> map => map,
    _ => throw const FormatException('Expected a JSON object'),
  };
}
