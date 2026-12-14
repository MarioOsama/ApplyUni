import 'package:go_router/go_router.dart';

/// Route names and paths, so navigation never spells them inline.
///
/// Navigate by name (`context.goNamed(AppRoutes.explore)`); the path
/// constants exist for the router table and deep links
/// (contracts/app-shell.md).
abstract final class AppRoutes {
  /// Name of the home route.
  static const String home = 'home';

  /// Path of the home route, which is also the launch location.
  ///
  /// It stays the launch location so the guard chain still decides on it
  /// first (spec 003's `AuthGuard`); a route-level redirect then sends it to
  /// [explorePath] (research R10).
  static const String homePath = '/';

  /// Name of the Explore tab's root route (branch 0).
  static const String explore = 'explore';

  /// Path of the Explore tab's root route.
  static const String explorePath = '/explore';

  /// Name of the Saved tab's root route (branch 1).
  static const String saved = 'saved';

  /// Path of the Saved tab's root route.
  static const String savedPath = '/saved';

  /// Name of the Applications tab's root route (branch 2).
  static const String applications = 'applications';

  /// Path of the Applications tab's root route.
  static const String applicationsPath = '/applications';

  /// Name of the Profile tab's root route (branch 3).
  static const String profile = 'profile';

  /// Path of the Profile tab's root route.
  static const String profilePath = '/profile';

  /// Name of the Welcome screen (A.1).
  static const String welcome = 'welcome';

  /// Path of the Welcome screen, on the root navigator.
  static const String welcomePath = '/welcome';

  /// Name of the How it works screen (A.2).
  static const String howItWorks = 'howItWorks';

  /// Path of the How it works screen, on the root navigator.
  static const String howItWorksPath = '/welcome/how-it-works';

  /// Name of the Create account screen (A.3).
  static const String signUp = 'signUp';

  /// Path of the Create account screen, on the root navigator. Takes
  /// [fromQuery] and [stepQuery].
  static const String signUpPath = '/sign-up';

  /// Name of the Account created screen (A.4).
  static const String accountCreated = 'accountCreated';

  /// Path of the Account created screen, on the root navigator. Takes
  /// [fromQuery].
  static const String accountCreatedPath = '/account-created';

  /// Name of the Sign in screen (A.5, A.10).
  static const String signIn = 'signIn';

  /// Path of the Sign in screen, on the root navigator. Takes [fromQuery]
  /// and [reasonQuery].
  static const String signInPath = '/sign-in';

  /// Name of the first password-reset step, the email (A.6, spec 004).
  static const String forgotPassword = 'forgotPassword';

  /// Path of the first password-reset step, on the root navigator. Takes
  /// [fromQuery].
  static const String forgotPasswordPath = '/forgot-password';

  /// Name of the password-reset code step (A.7).
  static const String forgotPasswordCode = 'forgotPasswordCode';

  /// Path of the password-reset code step.
  static const String forgotPasswordCodePath = '/forgot-password/code';

  /// Name of the password-reset new-password step (A.8).
  static const String forgotPasswordNew = 'forgotPasswordNew';

  /// Path of the password-reset new-password step.
  static const String forgotPasswordNewPath = '/forgot-password/new-password';

  /// Name of the password-updated screen (A.9).
  static const String forgotPasswordDone = 'forgotPasswordDone';

  /// Path of the password-updated screen.
  static const String forgotPasswordDonePath = '/forgot-password/done';

  /// Name of Change password (A.15, spec 004).
  static const String changePassword = 'changePassword';

  /// Path of Change password, on the root navigator so it covers the tab
  /// bar. Account-only.
  static const String changePasswordPath = '/profile/change-password';

  /// Name of the own-account reset's email step (FR-027).
  static const String changePasswordReset = 'changePasswordReset';

  /// Path of the own-account reset's email step. Account-only.
  static const String changePasswordResetPath =
      '/profile/change-password/reset';

  /// Name of the own-account reset's code step.
  static const String changePasswordResetCode = 'changePasswordResetCode';

  /// Path of the own-account reset's code step.
  static const String changePasswordResetCodePath =
      '/profile/change-password/reset/code';

  /// Name of the own-account reset's new-password step.
  static const String changePasswordResetNew = 'changePasswordResetNew';

  /// Path of the own-account reset's new-password step.
  static const String changePasswordResetNewPath =
      '/profile/change-password/reset/new-password';

  /// Name of Complete your account (A.17, A.18; spec 009).
  static const String completeAccount = 'completeAccount';

  /// Path of Complete your account, on the root navigator. In-flow only: it
  /// needs a pending social sign-in that asks for an account.
  static const String completeAccountPath = '/complete-account';

  /// Name of "You already have an account" (A.19, A.20; spec 009).
  static const String linkAccount = 'linkAccount';

  /// Path of "You already have an account", on the root navigator. In-flow
  /// only: it needs a pending social sign-in that asks for a link.
  static const String linkAccountPath = '/link-account';

  /// Name of "Link your existing account" (A.23; spec 009).
  static const String linkExisting = 'linkExisting';

  /// Path of "Link your existing account", on the root navigator. In-flow
  /// only: it is the "Link it instead" step after a taken phone number.
  static const String linkExistingPath = '/link-existing';

  /// The three in-flow social sign-in paths (spec 009 R17).
  ///
  /// They are public, so a signed-out student opens them, but no sign-in can
  /// return to one: each needs the pending sign-in in memory, which a new
  /// session no longer has. They are not in [authPaths], which tells the
  /// auth screens a signed-in student leaves.
  static const Set<String> socialFlowPaths = {
    completeAccountPath,
    linkAccountPath,
    linkExistingPath,
  };

  /// Name of Profile details (PR.3, spec 009).
  static const String profileDetails = 'profileDetails';

  /// Path of Profile details, on the root navigator. Account-only.
  static const String profileDetailsPath = '/profile/details';

  /// Name of Connected accounts (ST.4–ST.10, spec 009).
  static const String connectedAccounts = 'connectedAccounts';

  /// Path of Connected accounts, on the root navigator. Account-only.
  static const String connectedAccountsPath = '/profile/connected-accounts';

  /// Name of Delete account (AD.1, AD.2; spec 009).
  static const String deleteAccount = 'deleteAccount';

  /// Path of Delete account, on the root navigator. Account-only.
  static const String deleteAccountPath = '/profile/delete-account';

  /// Name of Confirm it's you for a deletion (AD.3–AD.7; spec 009).
  static const String deleteAccountConfirm = 'deleteAccountConfirm';

  /// Path of Confirm it's you for a deletion, on the root navigator.
  /// Account-only.
  static const String deleteAccountConfirmPath =
      '/profile/delete-account/confirm-identity';

  /// Name of Contact us (CT.1–CT.9, spec 009).
  static const String contact = 'contact';

  /// Path of Contact us, on the root navigator. Open to guests too.
  static const String contactPath = '/contact';

  /// Name of a field's programmes by university (U.2, spec 005).
  static const String exploreField = 'exploreField';

  /// Path of a field's results, inside the Explore branch so the tab bar
  /// stays. Takes [levelQuery]. Build it with [fieldLocation].
  static const String exploreFieldPath = '/explore/field/:$fieldIdParam';

  /// Name of All fields (U.17, spec 005 FR-041).
  static const String exploreFields = 'exploreFields';

  /// Path of All fields, inside the Explore branch so the tab bar stays.
  /// Takes [levelQuery]. Build it with [fieldsLocation].
  static const String exploreFieldsPath = '/explore/fields';

  /// Name of the universities list and its search (U.4).
  static const String universities = 'universities';

  /// Path of the universities list, on the root navigator. Takes
  /// [focusQuery] and [levelQuery]. Build it with [universitiesLocation].
  static const String universitiesPath = '/explore/universities';

  /// Name of a university's details (U.7).
  static const String university = 'university';

  /// Path of a university's details, on the root navigator. Takes
  /// [levelQuery]. Build it with [universityLocation].
  static const String universityPath =
      '/explore/university/:$universityIdParam';

  /// Name of a university's programmes list (P.2).
  static const String universityProgrammes = 'universityProgrammes';

  /// Path of a university's programmes, a child of [universityPath]. Takes
  /// [levelQuery]. Build it with [universityProgrammesLocation].
  static const String universityProgrammesPath = '$universityPath/programmes';

  /// Name of a programme's details (P.1).
  static const String programme = 'programme';

  /// Path of a programme's details, on the root navigator. Takes
  /// [levelQuery] and [saveQuery]. Build it with [programmeLocation].
  static const String programmePath = '/explore/programme/:$programmeIdParam';

  /// Path of Pick universities (AP.3 / AP.4; spec 006), on the root
  /// navigator. Guest-allowed; with no selection it goes to Explore.
  static const String pickUniversitiesPath = '/explore/pick-universities';

  /// Path of the comparison (C.1 – C.3, C.6; spec 006), on the root
  /// navigator. Guest-allowed.
  static const String comparePath = '/explore/compare';

  /// Path of the application form (AP.7 / AP.8; spec 006), on the root
  /// navigator. Account-only; with no selection it goes to Explore.
  static const String applyFormPath = '/apply';

  /// Path of the application's Review (AP.9 – AP.12; spec 006).
  /// Account-only.
  static const String applyReviewPath = '$applyFormPath/review';

  /// Path of "Application sent" (AP.13; spec 006), opened with `go` so
  /// back leaves the flow. Account-only.
  static const String applySentPath = '$applyFormPath/sent';

  /// Name of an application's details (MA.2, MA.7; spec 007).
  static const String applicationDetails = 'applicationDetails';

  /// Path pattern of an application's details, a child of the Applications
  /// tab's branch, shown on the root navigator so it covers the tab bar (the
  /// MA.2 frame draws none). Account-only. Build a location with
  /// [applicationDetailsPath].
  static const String applicationDetailsPattern =
      '$applicationsPath/:$applicationIdParam';

  /// The location of application [id]'s details (spec 007).
  static String applicationDetailsPath(int id) => '$applicationsPath/$id';

  /// Name of My documents (D.1, D.10 – D.13; spec 007).
  static const String documents = 'documents';

  /// Path of My documents, on the root navigator. Account-only.
  static const String documentsPath = '/documents';

  /// Name of a document's preview (D.15 – D.19; spec 007).
  static const String documentPreview = 'documentPreview';

  /// Path pattern of one file's preview, a full-screen dialog on the root
  /// navigator. Account-only. Build a location with [documentPreviewPath].
  static const String documentPreviewPattern =
      '$documentsPath/:$documentIdParam';

  /// The location of the preview of the file with the server id [id]:
  /// `/documents/18` (spec 007, research R13).
  static String documentPreviewPath(int id) => '$documentsPath/$id';

  /// Name of the notifications screen (G.6 for a guest, N.2 signed in).
  static const String notifications = 'notifications';

  /// Path of the notifications screen, on the root navigator.
  static const String notificationsPath = '/notifications';

  /// Query key of the notification to highlight on the list (spec 008).
  static const String highlightQuery = 'highlight';

  /// The location of the notifications list: `/notifications`, or
  /// `/notifications?highlight={id}` when [highlight] is given (spec 008, PR
  /// §2).
  static String notificationsLocation({int? highlight}) =>
      _location(notificationsPath, {highlightQuery: highlight});

  /// The notification id to highlight in [state]'s location: a positive
  /// integer, else `null` (a missing, non-numeric, zero or negative value is
  /// ignored, spec 008 PR §2).
  static int? highlightOf(GoRouterState state) {
    final id = int.tryParse(state.uri.queryParameters[highlightQuery] ?? '');
    return id != null && id > 0 ? id : null;
  }

  /// Path parameter of an application's id (spec 007).
  static const String applicationIdParam = 'id';

  /// Path parameter of a stored file's server id (spec 007).
  static const String documentIdParam = 'id';

  /// Path parameter of a field's id.
  static const String fieldIdParam = 'fieldId';

  /// Path parameter of a university's id.
  static const String universityIdParam = 'universityId';

  /// Path parameter of a programme's id.
  static const String programmeIdParam = 'programmeId';

  /// Query key of the study level (a degree id) a catalogue screen starts
  /// on, passed along from Explore (contracts/catalogue-routing.md §1).
  static const String levelQuery = 'level';

  /// Query key that focuses the universities search once, from Explore's
  /// search entry; its value is `1`.
  static const String focusQuery = 'focus';

  /// Query key on P.1 that saves the programme once it opens, after a
  /// guest signed in from F.9 (spec 006); its value is `1`.
  static const String saveQuery = 'save';

  /// The location of field [fieldId]'s results, at [levelId] if any.
  static String fieldLocation(int fieldId, {int? levelId}) =>
      _location('/explore/field/$fieldId', {levelQuery: levelId});

  /// The location of All fields, at Explore's [levelId] if any.
  static String fieldsLocation({int? levelId}) =>
      _location(exploreFieldsPath, {levelQuery: levelId});

  /// The location of the universities list, focusing its search when
  /// [focus] is true, carrying Explore's [levelId] if any.
  static String universitiesLocation({bool focus = false, int? levelId}) =>
      _location(universitiesPath, {
        focusQuery: focus ? 1 : null,
        levelQuery: levelId,
      });

  /// The location of university [id]'s details, at [levelId] if any.
  static String universityLocation(int id, {int? levelId}) =>
      _location('/explore/university/$id', {levelQuery: levelId});

  /// The location of university [id]'s programmes, at [levelId] if any.
  static String universityProgrammesLocation(int id, {int? levelId}) =>
      _location('/explore/university/$id/programmes', {levelQuery: levelId});

  /// The location of programme [id]'s details, at [levelId] if any.
  ///
  /// With [save] it carries [saveQuery]`=1`: P.1 saves the programme once
  /// when it opens (the pending save of a guest who signed in from F.9,
  /// spec 006 research R9).
  static String programmeLocation(
    int id, {
    int? levelId,
    bool save = false,
  }) => _location('/explore/programme/$id', {
    levelQuery: levelId,
    saveQuery: save ? 1 : null,
  });

  // [path] with the non-null [query] values; no `?` when there are none.
  static String _location(String path, Map<String, Object?> query) {
    final values = {
      for (final MapEntry(:key, :value) in query.entries)
        if (value != null) key: '$value',
    };
    return Uri(
      path: path,
      queryParameters: values.isEmpty ? null : values,
    ).toString();
  }

  /// The paths of the public auth screens, open with or without a session.
  ///
  /// [accountCreatedPath] isn't one: it needs a new account. The four
  /// password-reset steps are: signed-out students and guests reset from
  /// them (spec 004 contracts/recovery-routing.md §1).
  static const Set<String> authPaths = {
    welcomePath,
    howItWorksPath,
    signUpPath,
    signInPath,
    forgotPasswordPath,
    forgotPasswordCodePath,
    forgotPasswordNewPath,
    forgotPasswordDonePath,
  };

  /// Query key of the location to return to after signing in.
  static const String fromQuery = 'from';

  /// [path] with the return location [from] as its [fromQuery], or [path]
  /// alone when [from] is null.
  static String withFrom(String path, String? from) => Uri(
    path: path,
    queryParameters: from == null ? null : {fromQuery: from},
  ).toString();

  /// Query key of why Sign in opened; see [reasonExpired].
  static const String reasonQuery = 'reason';

  /// The [reasonQuery] value for an expired session.
  static const String reasonExpired = 'expired';

  /// Query key of the onboarding step Create account shows (`3` from How
  /// it works).
  static const String stepQuery = 'step';

  /// Name of the dev-only Dev tools page.
  ///
  /// The dev routes exist only when `main_dev.dart` passes them in
  /// (research R11); in prod these locations reach the not-found page.
  static const String devTools = 'devTools';

  /// Path of the dev-only Dev tools page, on the root navigator.
  static const String devToolsPath = '/dev';

  /// Name of the dev-only component gallery.
  static const String devGallery = 'devGallery';

  /// Path of the dev-only component gallery, on the root navigator.
  static const String devGalleryPath = '/dev/gallery';

  /// Name of the dev-only sample flow screen, which covers the tab bar.
  static const String devFlow = 'devFlow';

  /// Path of the dev-only sample flow screen, on the root navigator.
  static const String devFlowPath = '/dev/flow';

  /// Name of the dev-only Recovery screens (spec 004, T049).
  static const String devRecovery = 'devRecovery';

  /// Path of the dev-only Recovery screens, on the root navigator.
  static const String devRecoveryPath = '/dev/recovery';

  /// Name of the dev-only Catalogue screens (spec 005, T074).
  static const String devCatalogue = 'devCatalogue';

  /// Path of the dev-only Catalogue screens, on the root navigator.
  static const String devCataloguePath = '/dev/catalogue';

  /// Name of the dev-only Apply screens (spec 006, T079).
  static const String devApply = 'devApply';

  /// Path of the dev-only Apply screens, on the root navigator.
  static const String devApplyPath = '/dev/apply';

  /// Name of the dev-only Saved screens (spec 006, T079).
  static const String devSaved = 'devSaved';

  /// Path of the dev-only Saved screens, on the root navigator.
  static const String devSavedPath = '/dev/saved';

  /// Name of the dev-only Compare screens (spec 006, T079).
  static const String devCompare = 'devCompare';

  /// Path of the dev-only Compare screens, on the root navigator.
  static const String devComparePath = '/dev/compare';

  /// Name of the dev-only Applications screens (spec 007, T066).
  static const String devApplications = 'devApplications';

  /// Path of the dev-only Applications screens, on the root navigator.
  static const String devApplicationsPath = '/dev/applications';

  /// Name of the dev-only My documents screens (spec 007, T066).
  static const String devDocuments = 'devDocuments';

  /// Path of the dev-only My documents screens, on the root navigator.
  static const String devDocumentsPath = '/dev/documents';

  /// Name of the dev-only "Firebase sign-in token" action (spec 009, T010).
  static const String devFirebaseToken = 'devFirebaseToken';

  /// Path of the dev-only "Firebase sign-in token" action, on the root
  /// navigator.
  static const String devFirebaseTokenPath = '/dev/firebase-token';

  /// Name of the dev-only Notifications screens (spec 008, T029).
  static const String devNotifications = 'devNotifications';

  /// Path of the dev-only Notifications screens, on the root navigator.
  static const String devNotificationsPath = '/dev/notifications';

  /// Name stem of the dev-only sample sub-screen nested in each tab.
  ///
  /// go_router rejects two routes with the same name, and this sub-screen
  /// is nested once per tab, so each copy is named with [devTabSubOf].
  static const String devTabSub = 'devTabSub';

  /// Path of the dev-only tab sub-screen, relative to its tab's root
  /// (`/<tab>/dev-sub`), so it stays inside the branch and keeps the tab
  /// bar visible.
  static const String devTabSubPath = 'dev-sub';

  /// The unique route name of the dev sub-screen nested in the tab whose
  /// root route is named [tabName] (for example [explore]).
  ///
  /// It takes the name, not an `AppTab`, so this file depends on nothing
  /// and `AppTab` can depend on it.
  static String devTabSubOf(String tabName) => '$devTabSub-$tabName';
}
