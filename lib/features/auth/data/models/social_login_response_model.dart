import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';

/// The `status` of a provider sign-in reply (spec 009, research R2).
enum SocialLoginStatus {
  /// The provider account is known: [SocialLoginResponseModel.login] holds
  /// the session.
  loggedIn,

  /// No student has this provider account yet: the student completes one.
  registrationRequired,

  /// A password account has the provider's email: the student links it.
  linkRequired,

  /// A status the app doesn't know, or a `LoggedIn` with no `login`. The
  /// repository treats it as a refusal (research R2) and never crashes.
  unknown;

  /// Reads the reply's `status` text case-insensitively (R2: the server's
  /// capitalisation is not guaranteed); anything else is [unknown].
  static SocialLoginStatus parse(Object? value) {
    if (value is! String) return unknown;
    return switch (value.trim().toLowerCase()) {
      'loggedin' => loggedIn,
      'registrationrequired' => registrationRequired,
      'linkrequired' => linkRequired,
      _ => unknown,
    };
  }
}

/// `data` of the `social-login`, `social-link` and provider `create`
/// replies (captured 2026-12-09, `test/fixtures/api/social/`).
///
/// With [SocialLoginStatus.loggedIn] only [login] is filled; otherwise
/// [login] is null and the three hints are filled (each may still be null).
/// Written by hand, not generated: `status` needs its own reading and a
/// `loggedIn` without a [login] is turned into [SocialLoginStatus.unknown].
class SocialLoginResponseModel {
  /// Creates a [SocialLoginResponseModel].
  const SocialLoginResponseModel({
    required this.status,
    this.provider,
    this.email,
    this.firstName,
    this.lastName,
    this.login,
  });

  /// Parses `data`. A `LoggedIn` without a `login` can't give a session, so
  /// it reads as [SocialLoginStatus.unknown]. A `login` that is present but
  /// malformed throws, and the client turns that into a `ParseException`.
  factory SocialLoginResponseModel.fromJson(Map<String, dynamic> json) {
    final rawLogin = json['login'];
    final login = rawLogin is Map<String, dynamic>
        ? LoginResponseModel.fromJson(rawLogin)
        : null;
    final status = SocialLoginStatus.parse(json['status']);
    return SocialLoginResponseModel(
      status: status == SocialLoginStatus.loggedIn && login == null
          ? SocialLoginStatus.unknown
          : status,
      provider: _text(json['provider']),
      email: _text(json['email']),
      firstName: _text(json['firstName']),
      lastName: _text(json['lastName']),
      login: login,
    );
  }

  /// What the server decided.
  final SocialLoginStatus status;

  /// The provider id, such as `google.com`.
  final String? provider;

  /// The provider account's email, when the reply asks for an account or a
  /// link; personal data.
  final String? email;

  /// The provider's first name hint; personal data.
  final String? firstName;

  /// The provider's last name hint; personal data.
  final String? lastName;

  /// The session reply, only with [SocialLoginStatus.loggedIn].
  final LoginResponseModel? login;

  static String? _text(Object? value) => value is String ? value : null;

  // The hints and the session are personal data and secrets (FR-037).
  @override
  String toString() => 'SocialLoginResponseModel(status: $status)';
}
