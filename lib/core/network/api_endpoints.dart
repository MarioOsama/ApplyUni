/// Paths of every Abeer System API endpoint the V1 app uses.
///
/// Paths are relative to `Env.apiBaseUrl`. Only V1 student endpoints live
/// here (CLAUDE.md §15); back-office and agent-only endpoints are never
/// declared, so they cannot be called by accident.
abstract final class ApiEndpoints {
  /// `POST`: signs in with email and password. Public.
  static const String authLogin = '/api/Auth/login';

  /// `POST`: registers a student. Public.
  static const String authCreate = '/api/Auth/create';

  /// `POST`: sends a password-recovery OTP. Public.
  static const String authForgotPassword = '/api/Auth/forgot-password';

  /// `POST`: checks a password-recovery OTP. Public.
  static const String authVerifyOtp = '/api/Auth/verify-otp';

  /// `POST`: sets a new password after OTP verification. Public.
  static const String authResetPassword = '/api/Auth/reset-password';

  /// `POST`: ends the current session.
  static const String authLogout = '/api/Auth/logout';

  /// `POST`: changes the signed-in user's password.
  static const String authChangePassword = '/api/Auth/change-password';

  /// `POST`: signs in with a Google or Apple Firebase ID token (spec 009).
  ///
  /// Not in [publicEndpoints] (CLAUDE.md §5 lists five): nobody is signed in
  /// when it runs, so no token is stored to send.
  static const String authSocialLogin = '/api/Auth/social-login';

  /// `POST`: links a provider to the password account with the same email
  /// (spec 009). Sent without a session at sign-in and with the session's
  /// bearer token from Connected accounts, so it is not in
  /// [publicEndpoints].
  static const String authSocialLink = '/api/Auth/social-link';

  /// `POST`: deletes the signed-in student's account, proven with the
  /// password or a fresh provider ID token (spec 009). Needs a session.
  static const String authRemoveAccount = '/api/Auth/remove-account';

  /// `GET`: lists universities, optionally by `category`.
  static const String universities = '/api/Universities';

  /// `GET`: the catalogue's departments, a list of `{id, name}`.
  ///
  /// The dev server only (CLAUDE.md §15): prod doesn't serve it yet. Not
  /// public, so a signed-in student's token is still sent (spec 005).
  static const String departments = '/api/departments';

  /// `GET`: the catalogue's study levels, a list of `{id, name, nameAr}`.
  ///
  /// The dev server only (CLAUDE.md §15). Not public.
  static const String degrees = '/api/degrees';

  /// `GET`: one page of 15 programmes, filtered by `universityId`, `degree`
  /// and `department`, with `page`.
  ///
  /// The dev server only (CLAUDE.md §15). Not public.
  static const String programs = '/api/programs';

  /// `GET`: one programme by [id]. An id the catalogue doesn't have answers
  /// 400 "Program not found." (spec 005, research R10).
  ///
  /// The dev server only (CLAUDE.md §15). Not public.
  static String program(int id) => '$programs/$id';

  /// `GET`: the signed-in student's saved programmes, newest first (spec
  /// 006, research R1). Needs a session: without one, 401 with no body.
  ///
  /// The dev server only so far (CLAUDE.md §15). Not public.
  static const String wishlist = '/api/Wishlist';

  /// `POST` (no body) saves programme [programId] to the signed-in
  /// student's list; `DELETE` removes it (spec 006, contracts
  /// apply-saved-api §1). Saving twice answers 200 with the same entry;
  /// removing one that isn't saved answers 400. Needs a session. Not public.
  static String wishlistProgram(int programId) => '$wishlist/$programId';

  /// `POST`: applies to universities.
  static const String applicationApply = '/api/Application/apply';

  /// `GET`: the signed-in student's applications.
  static const String applicationMine = '/api/Application/mine';

  /// `GET`: countries dropdown.
  static const String dropdownCountries = '/api/Dropdowns/Countries';

  /// `GET`: one of the signed-in student's applications by [id] (spec 007,
  /// contracts applications-documents-api). Needs a session. Not public.
  static String application(int id) => '/api/Application/$id';

  /// `POST` (multipart: `Type`, `File`): uploads one of the student's
  /// documents, a Passport or an Attachment (spec 007). Needs a session. Not
  /// public.
  static const String documentsUpload = '/api/Documents/upload';

  /// `GET`: lists the signed-in student's documents (spec 007). Needs a
  /// session. Not public.
  static const String documentsMine = '/api/Documents/mine';

  /// `GET`: the bytes of one of the student's documents, by its file [id]
  /// (spec 007, captured on dev 2026-11-29). Answers the raw file with its
  /// own `Content-Type`; 404 for a missing, deleted or another student's id.
  /// Needs a session. Not public.
  static String documentsFile(int id) => '/api/Documents/file/$id';

  /// `DELETE`: removes one of the student's documents by its file [id] (spec
  /// 007, captured on dev 2026-11-27). 404 for a missing, already deleted or
  /// another student's id. Needs a session. Not public.
  static String documentsDelete(int id) => '/api/Documents/$id';

  /// `GET`: the in-app notifications list.
  static const String notificationsList = '/api/Notifications/GetNotifications';

  /// `POST`: marks a notification as read.
  static const String notificationsRead = '/api/Notifications/ReadNotification';

  /// `POST`: sends a contact-us message.
  static const String contactUs = '/api/ContactUs/PostContactUs';

  /// Endpoints called without a token: the `Authorization` header is never
  /// sent to them, and a 401 from them is a wrong credential, not an expired
  /// session.
  static const Set<String> publicEndpoints = {
    authLogin,
    authCreate,
    authForgotPassword,
    authVerifyOtp,
    authResetPassword,
  };

  // Lower-cased once so isPublic does not rebuild it on every request.
  static final Set<String> _publicLowerCase = {
    for (final path in publicEndpoints) path.toLowerCase(),
  };

  /// Whether [path] is one of the [publicEndpoints].
  ///
  /// The query string is ignored and an absolute URL is reduced to its path,
  /// so both `RequestOptions.path` and `RequestOptions.uri` can be passed.
  /// Matching is otherwise exact and case-insensitive (ASP.NET routes are
  /// case-insensitive, so `/api/auth/LOGIN` reaches the same endpoint). A
  /// path that cannot be parsed is not public.
  static bool isPublic(String path) {
    final parsed = Uri.tryParse(path);
    if (parsed == null) return false;
    return _publicLowerCase.contains(parsed.path.toLowerCase());
  }
}
