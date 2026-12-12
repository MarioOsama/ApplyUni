---

description: "Task list for spec 009: profile, settings, contact us, account deletion & Google/Apple sign-in"
---

# Tasks: Profile, settings, contact us, account deletion & Google/Apple sign-in

**Input**: Design documents from `specs/009-profile-settings-account/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/account-api.md](contracts/account-api.md),
[contracts/social-auth-service.md](contracts/social-auth-service.md),
[contracts/ui-routes.md](contracts/ui-routes.md), [quickstart.md](quickstart.md)

**Tests**: required (CLAUDE.md §10). Each task names its source file **and** its test file. The
test is part of the task.

**Organization**: tasks are grouped by user story.

- The P1 stories come first:
  - US1: sign in with a provider (MVP);
  - US2: complete your account;
  - US3: link;
  - US5: the Profile hub, which Delete account is reached from;
  - US4: delete my account.
- Then the P2 stories: US6 (language), US11 (guests), US7 (contact form), US8 (reach us), US9
  (connected accounts).
- Then the P3 stories: US10 (notifications status, legal and about) and US12 (status
  notifications).
- Each story ends with a checkpoint.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: the task can run in parallel with the other [P] tasks of its phase. It touches a
  different file and doesn't depend on an unfinished task.
- **[Story]**: the user story, US1–US12 as numbered in spec.md.
- Paths are relative to the repo root. `features/auth/` means `lib/features/auth/`. Tests mirror
  `lib/` under `test/`.
- References:
  - `R<n>` → research.md
  - `DM` → data-model.md
  - `API` → contracts/account-api.md
  - `SAS` → contracts/social-auth-service.md
  - `UR` → contracts/ui-routes.md
  - `QS<n>` → quickstart.md's manual check n

## Rules every task must meet (definition of a finished task)

A task is checked off only when all of these hold. They are not repeated per task.

1. `fvm flutter analyze --fatal-infos --fatal-warnings` is clean (`very_good_analysis`, doc
   comments on public members, comments that explain *why*).
2. `fvm dart format --output=none --set-exit-if-changed lib test tool` passes.
3. `fvm dart run tool/check_design_tokens.dart` reports `0 violations`.
4. `fvm flutter test --exclude-tags golden` is green on the whole suite.
5. **Structure and imports**:
   - One public widget per file, ~300 lines at most.
   - Domain files import no Flutter, `dio`, `json_*`, Firebase or `data/`.
   - Repositories never throw.
   - **`firebase_auth` and `google_sign_in` are imported only by
     `lib/core/auth/firebase_social_auth_service.dart`**. Tests never load either plugin; they use
     `test/helpers/fake_social_auth_service.dart` (T009).
   - **No feature imports another feature's `data/` or `presentation/`**:
     - `profile`, `settings` and `contact` may import `features/auth/domain/` and
       `features/notifications/domain/` (use cases and entities only);
     - `auth` imports nothing from them;
     - only `app/` composes pages from several features.
6. **Layout and text**:
   - RTL-safe, with all app text from `context.l10n`.
   - Phone numbers and emails are shown left to right in both languages (`core/utils/bidi.dart`).
   - Western digits.
7. **Privacy** (FR-062, R19):
   - ID tokens, passwords, names, emails, phone numbers and contact messages are never logged and
     never sent to Sentry. Entities and states that hold them override `toString`.
   - Firebase and Google errors are logged by **code only**.
   - The single exception is T010's dev-only action (R20).
8. Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) are
   regenerated and left in the working tree.
9. **No request to a real server from tests or tools.** Use
   `test/helpers/fake_http_client_adapter.dart` and the fixtures. Real requests happen only in T011
   (captures) and T089 (device checks), each write after **Maro's OK for that write** (plan brief),
   with throwaway accounts only and never the main test account.
10. **PROVISIONAL code and fixtures carry `PROVISIONAL (spec 009 R<n>)`** in a comment or a
    `_provisional` key, so that `grep -rn PROVISIONAL lib test` lists every release blocker.
11. **Packages**: no package beyond the three Maro approved (`firebase_auth`, `google_sign_in`,
    `package_info_plus`). Nothing is committed unless Maro asks.
12. **Implementation is delegated** to Sonnet 5.5 sub-agents (high effort), as the memory note
    `delegate-implementation-to-subagents` says. The lead reviews each phase and corrects it before
    checking it off.

## Page test standard (PTS)

005's PTS applies to every page, sheet and banner test here:

- `en` and `ar` at 360 × 640 and text scale 1.3;
- long texts (a 60-character name, a 64-character relay email);
- every state the frames draw;
- semantics labels on icons, logos and the avatar;
- every target ≥ `AppSizes.minTapTarget`;
- bloc tests with `bloc_test` and `mocktail` mocks of the use cases.

---

## Phase 1: Setup (packages, native setup, frames, strings)

**Purpose**: check in the approved packages, the native setup, the five missing frames and every
009 string. Nothing uses them yet.

- [X] T001 Add the approved packages with `fvm flutter pub add` (Maro, 2026-12-08; R5):
  `firebase_auth: ^7.0.1`, `google_sign_in: ^7.2.0`, `package_info_plus: ^9.0.1`. Commit
  `pubspec.lock`.
  - If resolution needs a newer Dart or Flutter, **stop and ask Maro**. Don't change the
    constraints.
  - Record the resolved versions in plan.md's Technical Context ("Resolved on …").
  - Check: `fvm flutter pub get`, `fvm flutter analyze`.
  *Notes (implement, 2026-12-08)*: resolved firebase_auth 7.0.1, google_sign_in 7.2.0,
  package_info_plus 9.0.1 (now direct), plus 7 transitives (plan.md, Technical Context). No
  constraint change was needed. `flutter analyze --fatal-infos --fatal-warnings` is clean.

- [X] T002 [P] Android: add `<intent>` entries for `DIAL tel` and `SENDTO mailto` to the
  `<queries>` block of `android/app/src/main/AndroidManifest.xml` (R12; `VIEW https` is there since
  003).
  - **After Maro's console step (R24, dev steps 1–2)**: download the new dev
    `google-services.json` with the Firebase CLI into `android/app/src/dev/` (and
    `~/Projects/apply_uni/firebase-config/dev/`). Check that it now lists an `oauth_client` of
    `client_type` 3.
  - Leave prod's file alone until Maro does R24's prod steps.
  - Check: the dev debug APK builds.
  *Notes (implement, 2026-12-08)*:
  - `tel` and `mailto` entries were added. The dev debug APK builds.
  - `firebase_auth`'s Android SDK (firebase-auth 25.0.0) carries Kotlin 2.4 metadata, so the Kotlin
    Gradle plugin was raised from 2.1.0 to 2.3.21 (`android/settings.gradle.kts`). Kotlin 2.3
    refuses `kotlinOptions.jvmTarget`, so `android/app/build.gradle.kts` sets JVM 11 through
    `kotlin { compilerOptions }`. This is listed in plan.md's Complexity Tracking for Maro.
  - **Open**: the new dev `google-services.json`. Firebase still lists no Google OAuth client for
    the dev app (checked 2026-12-08), so it waits on T083.
  - *Closed 2026-12-12 (Maro)*: the dev file has its `client_type` 3 client since T083, and Google
    sign-in works on dev (T011, T089). Prod's file comes with Maro's prod steps, tracked by T088.

- [X] T003 [P] iOS (R6, R7):
  - Add `com.apple.developer.applesignin = [Default]` to `ios/Runner/Runner.entitlements`, in both
    schemes.
  - Add a `CFBundleURLTypes` entry in `ios/Runner/Info.plist` whose scheme is
    `$(GOOGLE_REVERSED_CLIENT_ID)`, set per configuration in `ios/Flutter/*.xcconfig`
    (Debug-dev / Release-dev / Debug-prod / Release-prod) from each flavor's
    `GoogleService-Info.plist` `REVERSED_CLIENT_ID`.
  - Download the new dev `GoogleService-Info.plist` after R24.
  - Prod gets its value when Maro has done R24's prod steps. Until then, prod's build setting holds
    a placeholder that a comment marks `PROVISIONAL (spec 009 R6)`.
  - Check: `plutil -lint` on both plists. The iOS build itself is checked on a Mac later (T090).
  *Notes (implement, 2026-12-08)*:
  - Both entitlements files have `com.apple.developer.applesignin`.
  - `Info.plist` has `CFBundleURLTypes` with `$(GOOGLE_REVERSED_CLIENT_ID)`.
  - All 8 `ios/Flutter/*.xcconfig` files set a `PROVISIONAL (spec 009 R6)` placeholder, because
    neither flavor's `GoogleService-Info.plist` has a `CLIENT_ID` yet.
  - Python's `plistlib` parses all three files (no `plutil` on Linux).
  - **Open**: the real values and the new dev plist wait on T083; prod's wait on T088.
  - *Closed 2026-12-12 (Maro)*: dev's `GOOGLE_REVERSED_CLIENT_ID` holds the real value in the three
    dev xcconfigs. Prod's placeholder (`PROVISIONAL (spec 009 R6)`) is replaced with Maro's prod
    steps, tracked by T088; the iOS build is checked at T090.

- [X] T004 [P] Draw the five missing frames in Claude Design's format from the design tokens
  (R21):
  - **A.23**: in `docs/design/auth/Auth Social.dc.html`, from A.19;
  - **ST.9 and ST.10**: in `docs/design/settings/Settings screens.dc.html`, from ST.3;
  - **AD.5b**: in `docs/design/account-deletion/Account deletion screens.dc.html`, from AD.5;
  - **CT.9**: in `docs/design/contact/Contact screens.dc.html`, from CT.2 and ST.2's sign-in card.

  Also:
  - Export EN and AR PNGs (402 × 874) next to the others.
  - Correct `docs/design/account-deletion/README.md`: re-verification goes with the delete request.
  - Add each frame to the folder READMEs.
  - The country list in ST.9/ST.10 comes from `AppContacts` (T019).
  *Notes (implement, 2026-12-08)*:
  - The frames were drawn in the four `.dc.html` files. There are 10 PNGs, 804 × 1748, exported
    with headless Chrome at 2× (the helper scripts are outside the repo, in the job tmp folder).
    The READMEs were updated, and the account-deletion README now says re-verification goes with
    the request.
  - Left for Maro's review (T085):
    - ST.9/ST.10 have a close button that ST.3 lacks, and their hint lines were written by Claude.
    - CT.9's message box is shorter, so the frame fits.
    - Arabic writes WhatsApp as "واتساب", as the existing frames do.
    - A.16–A.22 were exported earlier in a fallback font, not Cairo, and could be re-exported for
      consistency.

- [X] T005 Add every 009 string to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, with
  `@`-descriptions and placeholders. Use prefixes `social…`, `completeAccount…`, `linkAccount…`,
  `profile…`, `settings…`, `connected…`, `reachUs…`, `contact…`, `deleteAccount…`, about 110 keys.
  - Provider labels follow each provider's naming rules in each language (FR-002): "Continue with
    Google" / "المتابعة باستخدام Google" and "Continue with Apple" / "المتابعة باستخدام Apple".
    Brand names stay in Latin script.
  - Every message of the R2 tables has its own key (FR-061).
  - Write `specs/009-profile-settings-account/strings-for-review.md`: a key / EN / AR table for
    Maro, as in 008.
  - Run `fvm flutter gen-l10n`.
  - Test: `test/l10n/arb_parity_test.dart` (existing) passes with the new keys.
  *Notes (implement, 2026-12-08)*:
  - 134 new keys: social 11, completeAccount 12, link 8, profile 8, settings 15, connected 16,
    reachUs 12, contact 25, deleteAccount 29, and a shared `actionCancel`.
  - Existing 003/004 keys are reused where the text is the same.
  - Provider labels take a `{provider}` placeholder, so the brand name stays in Latin script.
  - `contactCounter` and `profileDetailsPhoneUnknown` were added to the parity test's
    same-on-purpose list.
  - `strings-for-review.md` lists 9 open wording questions for Maro (T085), among them
    `signOutSheetBody` still saying "email and password" for provider accounts.
  - gen-l10n, analyze, format and `test/l10n` (87) pass. The full suite passes (10,258 tests,
    goldens excluded).

**Checkpoint**: the packages resolve, the native files lint, the frames and strings are in place.

---

## Phase 2: Foundational (core/auth, captures, DTOs, session, shared widgets, routes, DI)

**Purpose**: everything two or more stories need. **The captures (T011) come before any DTO
(T012–T014).** No user story starts before this phase is checked.

### Provider sign-in contract and the dev token action

- [X] T006 Create the contract `lib/core/auth/social_auth_service.dart` (SAS):
  - `SocialProvider { google, apple }`, with `id` `google.com` / `apple.com`;
  - `ProviderHints(firstName?, lastName?, email?)`, with a `toString` that hides the values;
  - the sealed `SocialSignInResult`: `SocialSignedIn(provider, idToken, hints,
    appleAuthorizationCode?)`, `SocialCancelled`, `SocialFailed(reason)`;
  - `SocialFailureReason { network, otherAccountExists, unavailable, unknown }`;
  - the interface `available` / `signIn` / `revokeApple` / `signOut`;
  - doc comments.

  Pure Dart.
  Test: `test/core/auth/social_auth_service_test.dart` checks the `toString`s hide the token and
  hints, and the provider ids.

- [X] T007 Implement `lib/core/auth/firebase_social_auth_service.dart` (R6, R7, R8, SAS rules).
  - **Google**:
    1. `GoogleSignIn.instance.initialize(serverClientId: …)` once per run, with
       `serverClientId` from the flavor's config. First verify whether `google_sign_in_android`
       7.2 reads `default_web_client_id` by itself. If not, read it from the native resource
       through the existing settings channel. **Never hard-code it.** Record which way in R6.
    2. `authenticate()`.
    3. `GoogleAuthProvider.credential(idToken:)` → `signInWithCredential`.
    4. `getIdToken(true)`.
  - **Apple**: `signInWithProvider(AppleAuthProvider()..addScope('email')..addScope('name'))`.
    Return `additionalUserInfo.authorizationCode`.
  - Split `displayName` into first and last name at the first space.
  - Map errors:
    - Google `canceled` / Apple `canceled` → `SocialCancelled`;
    - `network-request-failed` → `network`;
    - `account-exists-with-different-credential` → `otherAccountExists`;
    - missing Play services or Apple → `unavailable`;
    - else `unknown`.
  - Log the **code only**, at warning level, through `AppLogger`.
  - `available` is `[google]` on Android and `[google, apple]` on iOS (`defaultTargetPlatform`).
  - `revokeApple` → `revokeTokenWithAuthorizationCode`. `signOut` → Firebase `signOut()` +
    `GoogleSignIn.instance.signOut()`. Neither throws.
  - Test: `test/core/auth/firebase_social_auth_service_test.dart`. Wrap the two plugins in thin
    private adapters injected through the constructor, then test with mocktail fakes of the
    adapters:
    - cancel, network, other account, unknown;
    - the name split;
    - `signOut` / `revokeApple` swallow errors;
    - no `e.message` reaches the logger (a capturing `AppLogger` fake).
  Done 2026-12-08: `google_sign_in_android` 7.2.11 reads the web client id from
  `google-services.json` by itself, so `initialize` gets no `serverClientId` (R6); plugin errors are
  reduced to their code; the device check is T011.

- [X] T008 Register `SocialAuthService` as a lazy singleton in `lib/app/di/auth_dependencies.dart`.
  Firebase is already initialized in `app/bootstrap.dart` (008).
  Test: new `test/app/di/auth_dependencies_test.dart` (as `notifications_dependencies_test.dart`) resolves it.

- [X] T009 [P] Add `test/helpers/fake_social_auth_service.dart`, a scriptable fake that queues
  results per call, records `signOut` and `revokeApple` calls with their order, and exposes
  `available`. Self-test in `test/helpers/fake_social_auth_service_test.dart`.

- [X] T010 Add the dev-only "Firebase sign-in token" action (R20):
  - `lib/app/dev/firebase_token_page.dart`: a Google button, plus an Apple button when
    `available` has it.
  - A row in `lib/app/dev/dev_tools_page.dart`, the route in `lib/app/dev/dev_routes_factory.dart`
    and `AppRoutes.devFirebaseTokenPath`.
  - `DevServices` (`lib/app/router/dev_routes.dart`) gains `socialAuth`, built in
    `app/bootstrap.dart` for the dev flavor only.
  - On `SocialSignedIn`, log **once at debug** `DEV_FIREBASE_ID_TOKEN <token>`, then call
    `signOut()`. The page itself shows only "Token logged" / "Cancelled" / the failure reason,
    never the token.
  - Test: `test/app/dev/firebase_token_page_test.dart` (fake service, capturing logger: one debug
    line, then `signOut`).
  - Add a check that `lib/main_prod.dart`'s import graph doesn't reach `firebase_token_page.dart`
    to the existing dev-import test in `test/app/dev/`.
  Done 2026-12-09: the line goes through the dev-only `lib/app/dev/dev_token_log.dart`, not
  `AppLogger`, whose Redactor masks JWTs (R20, Maro's "Dev-only raw line"). The import-graph check is
  the new `test/app/dev/dev_import_graph_test.dart` (no dev-import test existed before).

### Captures (Claude, first, before any DTO)

- [X] T011 **Capture G1–G10 on the dev server** (R1's "still to capture" table). It needs **Maro's
  console step (R24) and T002/T003's new dev config first**, plus **his OK before each write**:
  tell him exactly what each request creates, links or deletes.
  - **Accounts**: a new Gmail account created on the emulator, and one password throwaway S2 with
    the same email (for G5–G7). Stay within R0's budget. Never use #31 or the main test account.
  - **Tokens**: from T010's action, read with `adb logcat -d` through a filter into a mode-600
    file outside the repo, never printed, shredded after the run.
  - **Saving**: save each reply masked to `test/fixtures/api/social/` (G1–G8, G10) and
    `test/fixtures/api/account/` (G9), with the README tables updated. Raw replies go to
    `~/Projects/apply_uni/api-captures/<date>/`.
  - **Recording**:
    - In research R1/R2: the real `status` values, the registration-needed fields, the
      link-needed body, the create and link messages, the deletion with a token, and whether a
      deletion removes the provider link.
    - In API: turn each PROVISIONAL row into **C**.
    - If a reply differs from R2, update R2 and data-model.md **before** T012–T014.
  - **G9 runs last**: it deletes the Gmail throwaway's account. Delete S2 too (W-type write, ask
    first).
  - **If Maro's console step isn't done when Phase 2 starts**: build T012–T014 from the backend
    guide with `PROVISIONAL (spec 009 R2)` marks, and keep this task open as a release blocker.
  Blocked 2026-12-09: the dev server refuses a valid `abeer-applyuni-dev` Google token with 400
  "Social sign-in failed" (research R1). Maro chose to wait for the backend before T012–T014 and
  T026; he sends the backend team the request and reply.
  Done 2026-12-09 (19:17–19:19 UTC). The 400s came from our side: logcat cut T010's one-line token
  at ~1 KB, so the signature was incomplete. T010 now logs numbered pieces, and the script verifies
  the signature before sending. A second fix: dev's account linking was switched to "one account
  per email" (Maro), because "multiple accounts per provider" left `email` out of the token (R8
  revised). Captured G1–G10 except G7's "linked to another user"; G4 used #31's phone (Maro's
  choice, nothing on #31 changed); G10 lives in `auth/` with 008's sign-out fixtures. A and S2 were
  deleted. Replies differing from the plan: a repeated link answers `LoggedIn` (G7); A.23's other
  email answers "Invalid Email or Password" (G8); sign-out answers 200, not 302 (G10). R1, R2,
  data-model and the API contract are updated. Budget: provider sign-ins 7/12 (raised by Maro),
  deletions 4/4.

### DTOs and remote data source

- [X] T012 [P] Add the request DTOs in `features/auth/data/models/` (DM "Requests"):
  - `social_login_request_model.dart` `{idToken, deviceToken?}`;
  - `social_link_request_model.dart` `{idToken, password, email?, deviceToken?}`;
  - `remove_account_request_model.dart` (`password` **or** `idToken`, exactly one key: two
    factories, `includeIfNull: false`);
  - `create_account_request_model.dart` gains `idToken?`, and `password` becomes optional
    ("password **xor** idToken", asserted).

  Each `toString` hides its values.
  Test: `test/features/auth/data/models/social_requests_model_test.dart` checks the JSON keys,
  that nulls are left out, and the asserts.

- [X] T013 [P] Add the reply DTOs:
  - `features/auth/data/models/login_response_model.dart` gains `hasPassword` (bool, missing →
    `true`, R3);
  - new `features/auth/data/models/social_login_response_model.dart`
    `{status, provider, email?, firstName?, lastName?, login?}`. `status` is matched
    case-insensitively; an unknown one maps to `refused` (R2). Written from T011's captures, so
    not PROVISIONAL.

  Test: `test/features/auth/data/models/social_login_response_model_test.dart` parses every
  `test/fixtures/api/social/*.json` and `auth/login_has_password_200.json`. It also covers an
  unknown status and a missing `hasPassword`.
  *Notes* (2026-12-09): built after T011, from the captured replies; no provisional folder. The
  model is hand-written (freezed refuses its custom `fromJson`), like `acknowledged_model.dart`.
  `SocialLoginStatus` is `loggedIn | registrationRequired | linkRequired | unknown`; a `LoggedIn`
  without `login` reads as `unknown`, which the repository (T028) maps to `refused`. `hasPassword`
  was already in the login reply (T015).

- [X] T014 Extend `features/auth/data/datasources/auth_remote_data_source.dart`, adding the
  constants to `core/network/api_endpoints.dart`:
  - `socialLogin(req)`, `socialLink(req, {String? bearer})` and `removeAccount(req, bearer)`;
  - `create(req)` accepts the token variant.

  Every call sends `logBody: false` (R19).
  Test: `test/features/auth/data/datasources/auth_remote_social_test.dart`, with
  `fake_http_client_adapter.dart` replaying every API fixture:
  - captured replies → models or the typed exceptions;
  - 401 → `UnauthorizedException`;
  - the request bodies are checked.

  *Notes* (2026-12-09): `createWithToken` is a separate method (its reply is a sign-in), and the
  token variant of the create request also carries `deviceToken` (API contract). Every new call
  and the password `create` send `logBody: false`. `social-login`, `social-link` and
  `remove-account` are **not** public paths (§5's list stays the five): signed-out calls carry no
  token, and the error interceptor only signals an expiry when a 401 answers the stored session,
  so a sign-in can't log anyone out; Connect can send its bearer. T012's create request gained a
  `withIdToken` factory.

### Session, known methods, redaction

- [X] T015 Session `hasPassword` (R3, DM "Session"):
  - `features/auth/domain/entities/student.dart` gains `hasPassword` (default `true`);
  - `auth_local_data_source.dart` writes and reads it in `session_details` (missing → `true`);
  - `LoginResponseModel.toEntity` passes it on.

  Test: extend `test/features/auth/data/datasources/auth_local_data_source_test.dart` (pre-009
  JSON → `true`; round-trip `false`).

- [X] T016 Known sign-in methods record (R4, DM "KnownSignInMethods"):
  - `core/storage/secure_storage_service*.dart` gains the key `known_sign_in_methods`, left out of
    `clear()` and `clearAll()`.
  - New `features/auth/domain/repositories/known_sign_in_methods_repository.dart` with `add`,
    `forget(provider)`, `forgetAll` and `read`, implemented in
    `features/auth/data/repositories/known_sign_in_methods_repository_impl.dart`. It is keyed by
    `studentMarker(userId)` (003's FNV-1a).
  - New `features/auth/domain/entities/sign_in_methods.dart` (`password`, `google`, `apple`).
  - New `get_sign_in_methods_usecase.dart` (session `hasPassword` + record).
  Done 2026-12-08: the domain uses its own `KnownProvider { google, apple }` (ids `google.com`,
  `apple.com`), so it imports nothing from `core/auth`; presentation maps `SocialProvider` to it.
  Repository and use case registered in `auth_dependencies.dart` (lazy singletons).

  Test: `test/features/auth/data/repositories/known_sign_in_methods_repository_impl_test.dart`:
  - add, forget and read per account;
  - two accounts kept apart;
  - corrupt JSON → empty;
  - survives `clearAll`.

- [X] T017 [P] `core/logging/redactor.dart` gains the exact key `message` (R19).
  Test: extend `test/core/logging/redactor_test.dart` (`message` masked; `messages` and
  `messageId` untouched).

### Shared widgets and config

- [X] T018 [P] Add the multi-line mode to `core/widgets/app_text_field.dart`: `minLines`,
  `maxLines`, `maxLength`, and a counter drawn as CT.1 draws it ("123/500", end-aligned, Western
  digits). Use tokens only.
  Test: extend `test/core/widgets/app_text_field_test.dart` (PTS: wraps at 1.3, the counter in AR,
  `maxLength` enforced).
  Done 2026-12-08: the counter sits on the start side, as CT.1 draws it (EN left, AR right).

- [X] T019 [P] Add `lib/core/config/app_contacts.dart` (R12, R14):
  - `ContactPoint(countryCode, e164)` lists for WhatsApp and call, with the values from
    applyuni.com/contact read on 2026-12-08 (Malaysia's call number is "+60 11-2800 8596");
  - `supportEmail = 'contact@applyuni.com'`;
  - `appStoreId = ''` and `playPackage = ''` (spec 010 fills them).
  Done 2026-12-08: `AppContacts.standard` holds the values; the contact and settings stories
  register it (T025).

  Doc comment: public numbers, the same in both flavors.
  Test: `test/core/config/app_contacts_test.dart` checks each number parses as valid for its
  country (003's parser) and the codes are ISO.

- [X] T020 [P] Add `core/widgets/app_initials_avatar.dart` (PR.1, FR-034): two letters for Latin
  names, the first letter of each Arabic name part, "?" when empty, with the semantic label "Profile
  picture of <name>". Export it from `widgets.dart`.
  Test: `test/core/widgets/app_initials_avatar_test.dart` (Latin, Arabic, mixed, empty, PTS).
  Done 2026-12-08: the Arabic article "ال" at the start of a part is skipped (PR.1's `ل س`) and
  Arabic takes at most two letters (more don't fit the 56 circle): Maro to confirm in T085. New
  string `profileAvatarLabel` (in strings-for-review.md).

- [X] T021 [P] Add a provider button pair, `features/auth/presentation/widgets/social_buttons.dart`
  (A.1/A.3/A.5, FR-002):
  - Google (white, outline) and Apple (black), built from `available`;
  - busy spinner on the tapped one; all disabled while busy or offline;
  - logos as assets per each provider's guidelines (SVG from the frames' `assets/`).
  Done 2026-12-08: logos drawn as vectors from the frames' SVG paths (`core/utils/svg_path_data.dart`,
  `core/widgets/src/provider_logo.dart`; no package); the shared `AppProviderButton` in `core/widgets`;
  brand colours in `AppProviderBrand`. Labels use Cairo, not the system font the README names, and
  the Apple logo's 3 px nudge is not applied: Maro to confirm in T085.

  Test: `test/features/auth/presentation/widgets/social_buttons_test.dart` (Android: Google only,
  iOS: both; busy; disabled; PTS).

### Session holder, routes, DI

- [X] T022 `features/auth/presentation/social_sign_in_session.dart` (UR "In-flow guard", DM
  `PendingSocialSignIn`): an app-lifetime, memory-only holder with `set`, `take`, `peek` and
  `clear`. It clears on sign-out through `UserDataCleaner` (a `UserDataScope`).
  Register it in `auth_dependencies.dart`.
  Test: `test/features/auth/presentation/social_sign_in_session_test.dart` (`toString` hides the
  token; cleared by the scope).
  Done 2026-12-08: the pending outcome is a local sealed class (`PendingNeedsAccount`,
  `PendingNeedsLink(email)`) until T012 adds the domain outcome.

- [X] T023 Routes (UR, R17):
  - `app/router/app_routes.dart` gains `completeAccountPath '/complete-account'`,
    `linkAccountPath '/link-account'`, `linkExistingPath '/link-existing'`,
    `profileDetailsPath '/profile/details'`, `connectedAccountsPath '/profile/connected-accounts'`,
    `deleteAccountPath '/profile/delete-account'`,
    `deleteAccountConfirmPath '/profile/delete-account/confirm-identity'` and
    `contactPath '/contact'`.
  - `route_access.dart`:
    - `/contact` is guest-allowed;
    - the three in-flow paths are public, but `isValidReturnPath` refuses them (like
      `_isOwnAccountReset`);
    - the `/profile/…` paths are account-only.
  - The pages are placeholders until their story.
  Done 2026-12-08: `AppRoutes.socialFlowPaths` keeps the three in-flow paths out of `authPaths`; a
  signed-in student on them goes to Explore (guard's public-path rule).

  Test: extend `test/app/router/route_access_test.dart`.

- [X] T024 `features/auth/presentation/bloc/auth_state.dart`: `UnauthReason` gains
  `accountDeleted`. `app/router/auth_guard.dart` sends `accountDeleted` to Welcome (not Sign in).
  Welcome shows the AD.8 toast once through the existing notice mechanism
  (`signInNoticeShown`-style).
  Test: extend `test/app/router/auth_guard_test.dart` and
  `test/features/auth/presentation/bloc/auth_bloc_test.dart`.
  Done 2026-12-08: `AccountDeletedNotice` wraps Welcome and reuses `signInNoticeShown` to clear the
  reason; `deleteAccountDone` is the toast.

- [X] T025 Add the DI files `app/di/profile_dependencies.dart`, `settings_dependencies.dart` and
  `contact_dependencies.dart` (empty registrations for now), called from `app/di/injection.dart`
  after Notifications.
  Test: extend `test/app/di/injection_test.dart`.
  Done 2026-12-08: `AppContacts.standard` registered in `registerCoreDependencies`.

- [X] T026 Privacy test scaffold: create `test/features/auth/social_privacy_test.dart` in the
  style of 008's `privacy_test.dart`, with sentinel values for the token, password, name, email,
  phone and message. It covers T012–T016's `toString`s and a real-stack log of each new request
  (bodies hidden). Each story adds its cases to it.

**Checkpoint**: the provider contract with its fake, the DTOs (captured or marked), the session
with `hasPassword`, the record, the routes and DI are in place, and the suite is green.

---

## Phase 3: User Story 1 — Sign in with Google or Apple (Priority: P1) 🎯 MVP

**Goal**: Welcome, Sign in and Create account offer the provider buttons. A known account signs
straight in to its return path; cancel does nothing; a refusal shows A.21 and signs out of the
provider.

**Independent test**: QS1, QS3, QS6, QS7 (Welcome), plus the bloc and page tests below.

- [X] T027 [US1] `features/auth/domain/entities/social_outcomes.dart`: the sealed
  `SocialLoginOutcome` (`signedIn(Session)`, `needsAccount(ProviderHints)`, `needsLink(String
  email)`, `refused`, `studentsOnly`), plus `CompleteAccountOutcome` and `LinkOutcome` (DM).
  New `features/auth/domain/repositories/social_auth_repository.dart` with `socialLogin`,
  `completeAccount`, `link` and `connect`.
  Test: `test/features/auth/domain/entities/social_outcomes_test.dart` (equality, `toString`).
  *Notes* (2026-12-09): outcome names avoid a clash with core's `SocialSignedIn`
  (`SocialLoginSignedIn`, `SocialLoginNeedsAccount`, … ; `AccountCompleted`, `Complete*`; `Link*`).
  `CompleteAccountOutcome` and `LinkOutcome` gained `refused` (T036/T039 need it).
  `PendingSocialSignIn` moved to `domain/entities/` behind a `PendingSocialSignInStore` contract
  (a use case can't import presentation); `social_sign_in_session.dart` re-exports it.
  `completeAccount`, `link` and `connect` are declared and stubbed (`TODO(T034/T039/T065)`).

- [X] T028 [US1] `features/auth/data/repositories/social_auth_repository_impl.dart`,
  `socialLogin`:
  1. Get the push address through `PushAddressSource.addressForSignIn` (3 s, R9).
  2. Call the remote.
  3. Map the reply per R2's first table.
  4. On `signedIn`: `markAddressInUse`, then save the session as `_signInAndSave` does (with
     `hasPassword`), then add the provider to the known-methods record.
  5. On `needsLink`: `forget(provider)` for the account, when the phone knows it (R4).

  Network, timeout and 5xx → the core `Failure`s. It never throws.
  Test: `test/features/auth/data/repositories/social_auth_repository_impl_test.dart`, one case per
  R2 row plus the failures:
  - the push address is sent, absent after the timeout, and marked only after a 200;
  - the record is written.
  *Notes* (2026-12-09): the session save and the push-address step are shared with 003's
  repository (`session_writer.dart`, `sign_in_push_address.dart`; 003's tests unchanged). Only
  "social sign-in failed" (→ refused) and "only available for client" (→ studentsOnly) are read;
  other 400s stay `ServerFailure`. Step 5 (forget on link-needed) is not built: the reply names no
  account to key the record by (decisions-for-maro P3-1).

- [X] T029 [US1] `features/auth/domain/usecases/social_sign_in_usecase.dart`:
  1. `SocialAuthService.signIn`.
  2. On `SocialSignedIn`: `repository.socialLogin(token)`.
  3. On any outcome other than `needsAccount` / `needsLink`: `SocialAuthService.signOut()`
     (FR-008).
  4. For `needsAccount` / `needsLink`: store the `PendingSocialSignIn` (T022).
  `failed(reason)`. A sign-in leaves guest mode like 003's; the password attempt count is untouched.

  It returns a presentation-neutral result: `signedIn`, `cancelled`, `needsAccount`, `needsLink`,
  `failed(reason)`.
  Test: `test/features/auth/domain/usecases/social_sign_in_usecase_test.dart` (fake service and
  repository mock; signOut order; cancel → no request).
  *Notes* (2026-12-09): returns `ProviderSignInResult` (not `Either`): every failure folds into

- [X] T030 [US1] `features/auth/presentation/bloc/social_sign_in_cubit.dart` (+ freezed state),
  following DM's state diagram:
  - `idle → providerSheet(provider) → sending → done / pending / error`;
  - cancelled → back to `idle` and nothing emitted for the UI;
  - offline (connectivity use case) → `disabled`;
  - one flow at a time.

  `done` carries the session for the page to add `AuthEvent.signedIn`. A guest keeps `from`, and
  006's `SelectionStore` is untouched.
  Test: `test/features/auth/presentation/bloc/social_sign_in_cubit_test.dart`:
  - signed in;
  - cancelled;
  - needs account / link;
  - refused → A.21 + signOut;
  - students only;
  - network → A.22;
  - otherAccountExists names the known method (R4);
  - a guest signing in keeps the selection and `from`;
  - a double tap is ignored.
  *Notes* (2026-12-09): `providerSheet` and `sending` are one `inProgress(provider)` state
  (decisions-for-maro P3-3); `done` carries only the session (the page keeps `from`);
  otherAccountExists names the other provider when offered (P3-2).

- [X] T031 [US1] Put the provider buttons on `welcome_page.dart`, `sign_in_page.dart` and
  `sign_up_page.dart` (A.1/A.3/A.5), with `auth_or_divider.dart` between them and the form as the
  frames draw it:
  - A.16: the busy state disables the form fields and the other buttons;
  - A.21: a banner (`social_error_banner.dart`, from `AppBanner.error`) with the R2 messages
    (students only: "Use your email and password");
  - A.22: the offline banner.

  On `done`, the page adds `AuthEvent.signedIn` / `accountCreated`, and `AuthScreenExit` re-applies
  the guard's rule 3, so `from` is honoured. `needsAccount` / `needsLink` push their routes
  (US2/US3).
  Test: extend `test/features/auth/presentation/pages/{welcome,sign_in,sign_up}_page_test.dart`
  (PTS, each state, Android without Apple) and `test/app/router/auth_guard_test.dart` (guest from
  the apply form → back to the form with the selection).
  *Notes* (2026-12-09): shared pieces in `features/auth/presentation/widgets/`
  (`social_sign_in_section.dart`, `social_sign_in_host.dart`, `social_sign_in_status.dart`,
  `social_error_banner.dart`); the cubit is created in the route builders, and pending pushes
  complete-account / link-account with `from`. `done` adds `AuthEvent.signedIn` on all three pages
  (`accountCreated` would send a known student to Account created). Followed the frames where they
  differ from 003's layout (decisions-for-maro P3-4..P3-6). New string `signInNewHere`. The auth
  screens' tap-target audit uses `sizeGuideline: false` (the forms now scroll), as
  `auth_screens_audit_test.dart` already did.

- [X] T032 [US1] Sign-out adds the provider sign-out (R18, FR-037):
  `AuthRepositoryImpl.signOut` calls `SocialAuthService.signOut()` after `UserDataCleaner` and
  before the logout request, fire-and-forget. The known-methods record is kept.
  Test: extend `test/features/auth/data/repositories/auth_repository_impl_test.dart` (the order
  read → clear → cleaner → provider signOut → logout; the record survives).
  *Notes* (2026-12-09): order tests in `auth_repository_sign_out_test.dart`.

- [X] T033 [US1] Add US1's cases to `social_privacy_test.dart` (the social-login body hidden, a
  Firebase error code only), and goldens `test/goldens/auth_social/` for A.1, A.3, A.5, A.16, A.21
  and A.22 (EN/AR × 402 × 874 @ 1.0 and 360 × 640 @ 1.3, tag `golden`).
  *Notes* (2026-12-09): 24 goldens in `test/goldens/auth_social/goldens/` (the file names use the
  design's numbers: A.3 = Create account, A.5 = Sign in). Privacy cases on the real stack for
  signed in, registration, link and refusal, plus a Firebase failure logged as its code only.

**Checkpoint**: US1 works against fakes, and on the emulator once T011 is done (QS1, QS3).

---

## Phase 4: User Story 2 — Complete your account (Priority: P1)

**Goal**: A.17/A.18 create a student account from the provider sign-in with names and a required
phone, then go through A.4 to the return path.

**Independent test**: QS2, QS5 (first half).

- [X] T034 [US2] `SocialAuthRepositoryImpl.completeAccount`: `create` with `{email (provider's,
  lower-cased), userName = email, firstName, lastName, phoneNumber (E.164), userType: 2, idToken,
  deviceToken}` and no password (API).
  - Map the create table: `created(session)` (+ record), `phoneTaken`, `emailTaken`,
    `alreadyRegistered` → run `socialLogin` again with the same token. Failures → `Failure`s.
  - `ValidationFailure` uses 003's `messagesFor`.

  Test: extend `social_auth_repository_impl_test.dart` (every row; the body; `userType` 2).
  *Notes* (2026-12-10): a 200 without `login` is logged and returns `CompleteRefused`; the push
  address is marked and the record written only after a 200 with a login.

- [X] T035 [US2] `complete_social_account_usecase.dart`: reads the pending sign-in and calls the
  repository. On `created`, clear the pending sign-in and `signOut()`. On `emailTaken`, turn the
  pending sign-in into `needsLink(email)`.
  Test: `test/features/auth/domain/usecases/complete_social_account_usecase_test.dart`.
  *Notes* (2026-12-10): also added `get_pending_social_sign_in_usecase.dart`,
  `discard_social_sign_in_usecase.dart` and `start_social_link_usecase.dart`;
  `SocialSignInParams.chooseAnother` signs out of the provider first so the chooser shows again.

- [X] T036 [US2] `features/auth/presentation/bloc/complete_account_cubit.dart` (+ state), built on
  `NameInput` ×2, `EmailInput` (only when the provider shared no email, FR-017) and
  `PhoneInput`/`PhoneValue` (+20 default):
  - prefilled from `ProviderHints`;
  - `phoneTaken` → a phone field error with a "Link it instead" action;
  - "Not you? Use another account" (FR-015) → `signOut()`, then `SocialSignInUseCase` again with
    the same provider;
  - back (FR-016) → `signOut()` and clear;
  - an expired token (any `refused`) → "continue with <provider> again", with the fields kept
    (spec edge case "Waiting too long").

  Test: `test/features/auth/presentation/bloc/complete_account_cubit_test.dart`.
  *Notes* (2026-12-10): "Not you?" reruns the chooser (`chooseAnother`); if cancelled, the old
  pending sign-in stays usable (decisions-for-maro P4-3). Back signs out and clears before the pop.

- [X] T037 [US2] `features/auth/presentation/pages/complete_account_page.dart` (A.17, A.18):
  - the provider email locked with "From your Google account" / "From your Apple account", or the
    relay email shown as is;
  - the consent line (`consent_line.dart`, FR-014);
  - Continue busy and offline states.

  The route `completeAccountPath` (in `app/router/auth_routes.dart`) redirects to `/sign-in` when
  the pending sign-in is missing or is not `needsAccount` (UR). On `created` it adds
  `AuthEvent.accountCreated` → A.4 → `from` or Explore.
  Test: `test/features/auth/presentation/pages/complete_account_page_test.dart` (PTS, A.17, A.18,
  the field errors, phone taken, offline) and `test/app/router/social_flow_routes_test.dart`
  (in-flow guard; not a `from` target).
  *Notes* (2026-12-10): "Link it instead" (phone taken and the footer line) opens `/link-existing`
  (A.23); email taken opens `/link-account` (A.19); both placeholders until Phase 5 (P4-2). The
  footer line follows the README and strings, not the PNG (P4-1). New shared pieces: `AppTextField`
  `locked`, `AppProviderPill`, `ConsentLine.whenContinuing`, tokens `providerPillLogo` and
  `providerPillHeight`. `profile_routes_test.dart` updated (the route now redirects).

- [X] T038 [US2] Add US2's privacy cases (the create-with-token body hidden) and goldens for A.17
  and A.18.
  *Notes* (2026-12-10): 8 goldens (`a17_complete_account`, `a18_complete_account_apple`). No new
  strings.

**Checkpoint**: a new provider user gets an account (fakes; QS2 after T011).

---

## Phase 5: User Story 3 — Link the accounts (Priority: P1)

**Goal**: A.19/A.20 link a provider to a password account with its password. A.23 links with an
email and password typed by the student.

**Independent test**: QS4, QS5 (second half).

- [X] T039 [US3] `SocialAuthRepositoryImpl.link({idToken, password, email?})` → `social-link`
  without a bearer. Map the link table (R2):
  - `signedIn(session)` (+ record);
  - `wrongPassword`, `linkedElsewhere`, `alreadyLinked` → treated as signed in when the reply
    signs in, otherwise `general`;
  - `refused`.

  Test: extend `social_auth_repository_impl_test.dart`.

  *Notes* (2026-12-10): `link` sends the token, password, the typed or pending email (lower-cased)
  and the push address, with no bearer; a 200 `LoggedIn` is saved like Sign in (`LinkSignedIn`).
  A 400 is read by its text, case-insensitive: "invalid email or password" → `LinkWrongPassword`;
  "social sign-in failed" → `LinkRefused`; "already linked … another" → `LinkLinkedElsewhere`
  (PROVISIONAL (spec 009 research R2): no capture of that reply). Any other 400 stays a
  `ServerFailure`/`ValidationFailure`, never a wrong password. A repeated link answers 200
  `LoggedIn`, so it signs in. Device check deferred to T089.
- [X] T040 [US3] `link_social_account_usecase.dart`: the pending sign-in plus the password (and
  the email for A.23). On success, clear the pending sign-in and `signOut()`.
  Test: `test/features/auth/domain/usecases/link_social_account_usecase_test.dart`.

  *Notes* (2026-12-10): `LinkSocialAccountUseCase(repository, preferences, pending, service, {now})`
  keeps the counter bookkeeping: `recordFailure` on a wrong password, `clearAttempts` on success.
  The typed email wins; otherwise the pending `PendingNeedsLink` email is sent when it differs from
  the provider's own (or the provider shared none). With no `PendingNeedsLink` it sends nothing
  (`Failure.unknown`). On success: leave guest mode, clear the pending sign-in, `signOut()`.
- [X] T041 [US3] `link_account_cubit.dart` (A.19/A.20) and `link_existing_cubit.dart` (A.23),
  with `RequiredPasswordInput` (+ `EmailInput` for A.23).
  - A wrong password clears the password and keeps the email. **5 failures / 30 s through the
    sign-in counter** (`SignInAttempts` keys, plan Storage), with `Ticker` for the countdown.
  - Cancel / back → `signOut()` and clear.
  - Forgot password? → 004's recovery with the email (FR spec US3 #5).
  - `linkedElsewhere` → its own message (FR-023).

  Tests: `test/features/auth/presentation/bloc/link_account_cubit_test.dart` and
  `link_existing_cubit_test.dart`.

  *Notes* (2026-12-10): one abstract `LinkFormCubit` (`link_form_cubit.dart`) over one freezed
  `LinkAccountState` (with `LinkField`, `LinkError`, `LinkExit` and `emailLocked`); `LinkAccountCubit`
  and `LinkExistingCubit` only set what they start with. The countdown uses `Ticker` as
  `ChangePasswordCubit` does, reading the clock each tick. An expired token shows "Continue with X"
  (as Complete your account); the provider's answer then signs in, opens Complete your account, or
  (another account's email) swaps the email and clears the password. Forgot password discards the
  pending sign-in and leaves with the email. Test helper: `test/features/auth/link_account_test_setup.dart`
  (`FakeLinkAccount`). Device check deferred to T089.
- [X] T042 [US3] `link_account_page.dart` (A.19/A.20: both logos, the email locked) and
  `link_existing_page.dart` (A.23, from T004's frame), on their in-flow routes (UR). "Link it
  instead" from A.17 opens A.23.
  Tests: `test/features/auth/presentation/pages/link_account_page_test.dart` and
  `link_existing_page_test.dart` (PTS; the wait countdown; offline). Extend
  `social_flow_routes_test.dart`.

  *Notes* (2026-12-10): `LinkFormView` (shared body), `LinkAccountPage`, `LinkExistingPage`,
  `LinkSubmit`, and `AppProviderLinkLogos` in `core/widgets/` (new `link2` icon, tokens
  `providerLinkTile/Mark/Logo/Icon`). The routes redirect to `/sign-in` without a `PendingNeedsLink`.
  `RecoveryEmailHandoff` is now created once in `app_router.dart` and shared by the sign-in routes
  and these. Route tests also check that a guest's `?from=/saved` survives a link
  (`social_link_landing_test.dart`): it does, the global guard runs first. Device check deferred to T089.
- [X] T043 [US3] Own-account password reset (004) forgets the providers for that account (R4,
  spec edge case): call `KnownSignInMethodsRepository.forgetAll` on `PasswordResetAndSignedIn`
  for the signed-in account.
  Test: extend `test/features/auth/data/repositories/auth_repository_recovery_test.dart`.

  *Notes* (2026-12-10): `AuthRepositoryImpl` takes an optional `knownMethods`
  (`KnownSignInMethodsRepository`); `_resetPassword` calls `forgetAll(session.userId)` after the
  sign-in saved, ignoring a failed write. `PasswordResetButSignInFailed` has no user id, so nothing is
  forgotten there (decision P5-9).
- [X] T044 [US3] Add US3's privacy cases (the social-link body hidden) and goldens for A.19, A.20
  and A.23.

  *Notes* (2026-12-10): privacy cases in `social_privacy_test.dart` ("US3, Link account on the real
  stack": token, password and email out of states and log, body `<hidden>`, params and cubits).
  Goldens in `test/goldens/auth_social/link_account_golden_test.dart`: `a19_link_account`,
  `a20_link_wrong_password`, `a23_link_existing_account`, EN/AR × 402×874 @1.0 and 360×640 @1.3.
**Checkpoint**: linking works (fakes; QS4/QS5 after T011).

---

## Phase 6: User Story 5 — Profile and settings in one place (Priority: P1)

**Goal**: the signed-in Profile tab (PR.1/ST.1) with the card, every section, Sign out and Delete
account; Profile details (PR.3/PR.4). This replaces `profile_sign_out_page.dart`.

**Independent test**: QS15 (Profile parts), plus the page tests.

- [X] T045 [US5] `features/profile/presentation/bloc/profile_cubit.dart` (+ state): reads
  `GetSignedInStudentUseCase` and `GetSignInMethodsUseCase` (auth domain) and connectivity.
  - States: loading → ready(student, methods) or offline-ready.
  - No network call (FR-032).

  Test: `test/features/profile/presentation/bloc/profile_cubit_test.dart` (password, provider-only,
  pre-009 session → `hasPassword` true and phone "—").
  *Notes* (2026-12-10): `profile_cubit.dart` and `profile_state.dart` (freezed `loading`, `ready(student, methods, {offline})`, `noSession`) in `features/profile/presentation/bloc/`. It takes `GetSignedInStudentUseCase`, `GetSignInMethodsUseCase` and `WatchConnectivityUseCase` (core), and `load()` reads both, then follows the connectivity, which only flips `offline` (PR.7's banner); nothing is read twice and no request is made. A failed read or a missing session is `noSession`. Registered as a factory in `app/di/profile_dependencies.dart`. Tests also hide the data in `toString` (`Student`'s own override). `test/helpers/fake_profile.dart` (`fakeProfileCubit`, `registerFakeProfile`) lets tests that boot the real router register the cubit without the auth stack; `registerAuthApp` registers the real one. Decisions P6-1, P6-2.

- [X] T046 [US5] Profile card and method chips: `features/profile/presentation/widgets/
  profile_card.dart` (avatar T020, name, email, chips "Email", "Google", "Apple") and
  `sign_in_method_chips.dart`.
  Test: `test/features/profile/presentation/widgets/profile_card_test.dart` (PTS, a long relay
  email wraps, PR.4).
  *Notes* (2026-12-10): `profile_card.dart` (the whole card is one button; name 2 lines, email 1 line with an ellipsis, as ST.1 draws the relay address; `ProfileCard.displayName`) and `sign_in_method_chips.dart`. The chips reuse `AppProviderPill` for Google/Apple and draw Password as a neutral pill with a key. `AppInitialsAvatar` gained `large` (80, `AppSizes.avatarLarge`) for Profile details. Decisions P6-3, P6-4.

- [X] T047 [US5] `features/profile/presentation/pages/profile_details_page.dart` (PR.3/PR.4):
  name, email, phone ("—" when unknown), methods, and the "To change your details, contact us"
  note with a button to `/contact`. Route `profileDetailsPath` in the new
  `app/router/profile_routes.dart`.
  Test: `test/features/profile/presentation/pages/profile_details_page_test.dart` (PTS, offline
  banner PR.7).
  *Notes* (2026-12-10): `profile_details_page.dart` (+ `profile_offline_banner.dart`, shared with the tab). Name, email, phone ("—" when unknown), methods, the note (`AppBanner.info`) and an outline Contact us button (to `/contact`). The route is in `profile_routes.dart` with its own `ProfileCubit` (no connectivity cubit needed: the banner comes from the cubit). A long relay email wraps (PR.4). Back goes to `/profile` when there is nothing to pop.

- [X] T048 [US5] `features/settings/presentation/widgets/` section widgets, one public widget per
  file: `account_section.dart` (My documents through 007's `DocumentsEntryRow`, passed in by the
  app layer; Connected accounts; Change password **only when `hasPassword`**, FR-036),
  `preferences_section.dart`, `reach_us_section.dart`, `legal_section.dart`,
  `about_section.dart`, `session_actions.dart` (Sign out with A.12, Delete account). Rows are
  `AppListCard` / `AppListRow`. Rows whose stories come later call no-op callbacks until their
  phase.
  Test: `test/features/settings/presentation/widgets/settings_sections_test.dart` (visibility
  rules: password vs provider-only; PTS).
  *Notes* (2026-12-10): `settings_section.dart` (heading + `AppListCard`, shared), `account_section.dart`, `preferences_section.dart`, `reach_us_section.dart`, `legal_section.dart`, `about_section.dart`, `session_actions.dart`. They take their values and callbacks as parameters so the later stories only change the app layer: `notificationsOn` (bool?, T069), `version` and `showRate` (T071), and the Reach us and Legal callbacks (T063, T064, T070) are no-ops with `TODO(T0xx)` in `app/router/profile_tab_page.dart`. Core additions for the frames: `AppRowTrailing.external`, `.externalValue(value, {alert})` and `.note(value)`; icons `folder-open`, `message-square-text`, `phone`, `external-link`, `shield-check`, `scroll-text`, `star` (tokens test updated). `DocumentsEntryRow` now implements `AppListCardRow` (`inCard: true` makes it the first row of the Account card, with the open folder; standalone it is unchanged). `connectedValue` joins the known providers ("Google, Apple"). Decisions P6-5 to P6-8.

- [X] T049 [US5] `features/profile/presentation/pages/profile_page.dart` (PR.1/PR.2/ST.1): the
  card, then the section widgets **received as builders from the app layer**, so `profile` doesn't
  import `settings` presentation. `app/router/tab_root_page.dart` composes it for `Authenticated`,
  and `profile_sign_out_page.dart` is **deleted** along with its test. Sign out keeps 003's
  confirmation and routing (→ Sign in).
  Tests: `test/features/profile/presentation/pages/profile_page_test.dart` (PTS, offline PR.7,
  loading PR.6-style skeleton if the frames draw one) and `test/app/router/tab_root_page_test.dart`
  (signed in → profile page; sign out → Sign in).
  *Notes* (2026-12-10): `profile_page.dart` (card + `ProfileSectionsBuilder` from the app layer, offline banner, spec 001's `TestErrorButton` kept for prod debug builds) and `app/router/profile_tab_page.dart`, which `tab_root_page.dart` builds for `Authenticated` on Profile (it makes the keyed `ProfileCubit` and composes the sections; `_changePassword` moved there). `profile_sign_out_page.dart` and its test are deleted; the `find.byType(ProfileSignOutPage)` checks in the other tests now look for `ProfilePage`, and the sign-out taps scroll the row into view first. The language picker moved to `app/router/language_picker.dart` (`appLanguageName`, `pickAppLanguage`), shared by the guest page and the Language row; T057 may replace it with the settings cubit. `documents_preview_profile.dart` (dev) now shows the Account section and the session actions. No skeleton or error state (FR-033; PR.5/PR.6 unused): decision P6-9. The sign-out sheet keeps `signOutSheetBody`: decision P6-10. Device check deferred to T089.

- [X] T050 [US5] Goldens `test/goldens/profile/` for PR.1, PR.2, PR.3, PR.4, PR.7 and ST.1.
  *Notes* (2026-12-10): 24 PNGs in `test/goldens/profile/goldens/` (PR.1, PR.2 at 402×1429, PR.3, PR.4, PR.7, ST.1 at 402×1388; EN and AR; 402×874 @1.0 or the tall size, and 360×640 @1.3). The Arabic goldens use the Arabic frames' name ("ليلى السيد"). The goldens set Rate, the version and the notification status as the frames draw them.

**Checkpoint**: the Profile hub replaces 003's temporary page, and the account rows are visible.

---

## Phase 7: User Story 4 — Delete my account (Priority: P1)

**Goal**: AD.1 → AD.2 → re-verify (AD.3/AD.4 password, AD.5 provider, AD.5b password + Apple) →
AD.6 → Welcome + AD.8. Failures change nothing (AD.7); offline is AD.9.

**Independent test**: QS13, QS14 (QS16 for Apple on iOS later).

- [X] T051 [US4] `features/auth/domain/entities/delete_account.dart`: the sealed
  `DeleteAccountProof` (`password(String)`, `provider(SocialProvider, idToken, appleCode?)`,
  `passwordAndApple(String password, appleCode)`) and `DeleteAccountOutcome` (`deleted`,
  `wrongPassword`, `wrongAccount` — PROVISIONAL R10 until G9).
  Test: `test/features/auth/domain/entities/delete_account_test.dart` (`toString` hides the values).
  *Notes* (2026-12-10): `delete_account.dart` holds the proofs and the outcome as written, and every `toString` hides the password, the token and the code. The result type the use case returns (`DeleteAccountResult`: done, wrongPassword, wrongAccount, cancelled, providerFailed(reason)) is in `delete_account_result.dart`. Device check: see quickstart Phase 7 checkpoint.

- [X] T052 [US4] `AuthRepositoryImpl.deleteAccount(proof)` (R10). Send `remove-account` with the
  bearer token (`{password}` or `{idToken}`). On 200, run these steps in this order:
  1. read the push address;
  2. `clearEverything`;
  3. `UserDataCleaner.signedOut()`, which starts 008's address release;
  4. **no `Auth/logout`**;
  5. `revokeApple(code)` when the proof carries a code (a failure is logged, code only, and
     doesn't undo the deletion);
  6. `SocialAuthService.signOut()`;
  7. `KnownSignInMethodsRepository.forgetAll` for the account.
  *Notes* (2026-12-10): `auth_repository_delete.dart` is a `part` of `auth_repository_impl.dart` (an extension, to keep the impl under 300 lines). Order after the 200: `clearEverything`, `UserDataCleaner.signedOut()`, `revokeApple` (only with a code), `SocialAuthService.signOut()`, `forgetAll(userId)`; each step's failure is logged by type only and never undoes the deletion. Step 1 (read the push address) is dropped: `signedOut()` already does the release (decision P7-1). No `Auth/logout` (tested). A 401 sends nothing here: the interceptor signals the expiry when the request carried the stored token. **PROVISIONAL (spec 009 R10, wrong-account reply):** the reply to a token from another account is uncaptured (Maro skipped the capture on 2026-12-10), so `_wrongAccountOfTokenProof` reads any 400 to a token proof as `wrongAccount`; the fixture `remove_account_wrong_account_400.json` is invented and marked PROVISIONAL in `test/fixtures/api/account/README.md`. **Release blocker until the real reply is captured** (decision P7-2). Device check: see quickstart Phase 7 checkpoint.

  Failure mapping:
  - 400 "Incorrect password." → `wrongPassword`;
  - token refused → `wrongAccount`;
  - 401 → 003's expiry;
  - else → `Failure`, with nothing cleared.

  Test: `test/features/auth/data/repositories/auth_repository_delete_test.dart` with the
  `account/` fixtures:
  - the exact order, through one recorder shared by every fake;
  - no logout request;
  - failure → nothing touched;
  - Apple revoke failure → still deleted.

- [X] T053 [US4] `delete_account_usecase.dart`. For a provider proof it first calls
  `SocialAuthService.signIn(provider)`, so the token is fresh (< 5 min, FR-026). For AD.5b it calls
  `signIn(apple)` **after** the password was entered and **before** the request (R7 order). A
  cancelled sheet → `cancelled` with nothing sent. A wrong account → `signOut()` (US4 5a). On
  success, `AuthBloc` gets `accountDeleted` (an event added by the page).
  Test: `test/features/auth/domain/usecases/delete_account_usecase_test.dart`.
  *Notes* (2026-12-10): `DeleteAccountUseCase(repository, preferences, service, {now})` with `DeleteAccountParams` (`password`, `provider`, `passwordAndApple`). After a deletion it clears 004's change-password count; a wrong password records one failure on that counter (never sign-in's). After a result that is not a deletion, and after a failure, it signs out of the provider session it opened (after a deletion the repository does). `AuthEvent.accountDeleted` is added in `auth_bloc.dart` (state `Unauthenticated(accountDeleted)`, no clear and no logout, ignored unless signed in); the page sends it. Device check: see quickstart Phase 7 checkpoint.

- [X] T054 [US4] `features/auth/presentation/bloc/delete_account_cubit.dart` (+ state):
  - mode from `hasPassword` + the known methods: password / password+Apple / provider-only
    (which provider);
  - `RequiredPasswordInput`;
  - **5 failures / 30 s through 004's change-password counter** (`ChangePasswordAttempts` keys,
    plan Storage);
  - one request in flight (FR-028);
  - offline → disabled (AD.9);
  - failure → AD.7 with retry.
  *Notes* (2026-12-10): `delete_account_cubit.dart` and `delete_account_state.dart` (freezed). Modes `password`, `passwordAndApple` (the phone knows Apple is linked and offers Apple) and `provider` (Apple first when known, then Google; Google when the phone knows nothing). The wait (5 failures, 30 s) is read from `GetChangePasswordAttemptsUseCase` after load and after each wrong password, and counted down from the clock on every tick. One request at a time (`_submitting`), offline sends nothing, a 401 shows nothing (the expiry flow leaves). Decisions P7-3, P7-4, P7-9. Device check: see quickstart Phase 7 checkpoint.

  Test: `test/features/auth/presentation/bloc/delete_account_cubit_test.dart` (every mode and
  outcome; the counter is shared with change password and not with sign-in).

- [X] T055 [US4] Pages `features/auth/presentation/pages/delete_account_page.dart` (AD.1 with
  "Keep my account", AD.2 via `showAppConfirmSheet`) and `confirm_identity_page.dart`
  (AD.3/AD.4/AD.5/AD.5b/AD.6/AD.7/AD.9; AD.6 locks the whole screen and back), on
  `deleteAccountPath` / `deleteAccountConfirmPath` (account-only, in `profile_routes.dart`). Wire
  the Delete account row (T048). On deletion, add `AuthEvent.accountDeleted` → T024's Welcome +
  AD.8.
  Tests: `test/features/auth/presentation/pages/delete_account_page_test.dart`,
  `confirm_identity_page_test.dart` (PTS, each frame) and an end-to-end
  `test/app/router/delete_account_flow_test.dart` (fake HTTP: password → Welcome with AD.8,
  language and onboarding-seen kept).
  *Notes* (2026-12-10): `delete_account_page.dart` (AD.1, AD.2 through `showAppConfirmSheet`) and `confirm_identity_page.dart`, with widgets in `features/auth/presentation/widgets/` (`delete_account_header`, `delete_account_list`, `delete_account_actions`, `delete_account_offline_banner`, `confirm_identity_password_body`, `confirm_identity_provider_body`). The routes are real in `profile_routes.dart`; the Delete account row was already wired. Shared components: `AppButton.destructive` and a `busyLabel` on every `AppButton` constructor; `AppConfirmSheet` takes a null icon and `destructive`; icon `user-x`; size tokens `heroBubble`, `listItemBubble` and icon size `heroBubble`. Tests: `delete_account_page_test.dart` covers both pages (so there is no separate `confirm_identity_page_test.dart`), `delete_account_flow_test.dart` runs the real router and session over a mocked use case (not fake HTTP): it checks Welcome with AD.8 once and that an onboarding-seen student lands on Welcome, not onboarding; keeping the language and the onboarding flag is the cleaner's job and is covered by its own tests. `profile_routes_test.dart` now asserts the real pages. No new strings. Decisions P7-5 to P7-8, P7-10. Device check: see quickstart Phase 7 checkpoint.

- [X] T056 [US4] Add US4's privacy cases (the remove-account body hidden in both variants) and
  goldens `test/goldens/account_deletion/` for AD.1–AD.9 and AD.5b.
  *Notes* (2026-12-10): privacy cases are in `social_privacy_test.dart` ("US4, Delete account on the real stack": the three proofs through a deletion, a refusal and a failure with the real logger, and the params, cubit and state printing). The request body is hidden by the logging interceptor, which that file's existing remove-account tests already cover for both bodies. Goldens: 52 PNGs in `test/goldens/account_deletion/goldens/` (AD.1, AD.2, AD.3, AD.4 wrong and empty and with the wait, AD.5 and its wrong-account state, AD.5b, AD.6, AD.7, AD.9 on both pages; EN and AR; 402×874 @1.0 and 360×640 @1.3). AD.8 is Welcome's toast (spec 003's page), covered by the flow test. Device check: see quickstart Phase 7 checkpoint.

**Checkpoint**: deletion works with a password (fakes, then QS13), with a provider (fakes; QS14
after T011), and with Apple against the fake.

---

## Phase 8: User Story 6 — Choose the language (Priority: P2)

**Goal**: ST.3 switches the app's language at once and keeps it.

**Independent test**: QS9.

- [X] T057 [US6] `features/settings/presentation/bloc/settings_cubit.dart` (+ state): to start,
  the current `AppLanguage` from `LocaleCubit` (passed in, not read through `getIt` in widgets).
  The language row opens `showAppPickerSheet` (as `guest_profile_page.dart` does today) →
  `LocaleCubit.setLanguage`. Picking the current one just closes (R15). If ST.3's frame differs
  from the picker sheet, adjust the sheet in `core/widgets/` for both uses.
  Tests: `test/features/settings/presentation/bloc/settings_cubit_test.dart` and
  `test/features/settings/presentation/widgets/preferences_section_test.dart` (switch → AR, RTL,
  the row label; PTS). Golden ST.3.
  *Notes* (2026-12-10): ST.3 differs from the picker sheet (option cards with a radio mark, the language's English name under its own, a note under the cards; G.8 drew plain rows), so there is a new core component `core/widgets/app_option_card_sheet.dart` (`showAppOptionCardSheet`, `AppOptionCardSheet`, `AppOptionCardItem`; exported by `widgets.dart`) and `AppPickerSheet` is unchanged for the level and document sheets. `app/router/language_picker.dart` (`pickAppLanguage`, `appLanguageName`) now opens that sheet for both the guest page and the Language row, and applies the pick through `SettingsCubit`, which it reads from the context. `features/settings/presentation/bloc/settings_cubit.dart` and `settings_state.dart` (freezed `SettingsState(language)`): takes the global `LocaleCubit` as a constructor argument, follows its stream, and `selectLanguage` ignores the current language (R15) or calls `LocaleCubit.setLanguage`. It has no use case yet, so it is built in the app layer, not registered in get_it: `ProfileTabPage` provides it next to `ProfileCubit` (keyed by the student) and `GuestProfilePage` provides it itself; later settings stories (T069 notification status, T071 version) add their fields to the same state and then register it as a factory. Strings: `settingsLanguageSheetNote` (T005) is now the note for both uses, and `languageArabicEnglishName` ("Arabic" in both languages) is new; `languageSheetBody` stays for the dev gallery. Tests: `settings_cubit_test.dart`, `preferences_section_test.dart`, `test/core/widgets/app_option_card_sheet_test.dart`, `guest_profile_page_test.dart` (now checks the option-card sheet), the audit's G.8 step and the ARB parity allow-list. Goldens: `test/goldens/profile/settings_language_golden_test.dart` (ST.3, 4 PNGs; `pumpProfileGolden` gained `languageSheet`, which scrolls the Language row in and taps it). Decisions P8-1 to P8-5. Device check: see quickstart Phase 8 checkpoint.

**Checkpoint**: the language switch works from Profile.

---

## Phase 9: User Story 11 — Guests in settings (Priority: P2)

**Goal**: the guest Profile tab is ST.2: the sign-in card plus Language, Reach us, Legal and About.

**Independent test**: quickstart US11 test (switch language, sign in, back on Profile).

- [X] T058 [US11] `features/settings/presentation/pages/guest_settings_page.dart` (ST.2): reuses
  `GuestAccountCard` (moved from `app/router/` into `features/settings/presentation/widgets/`
  only if no other route uses it; otherwise passed in by the app layer) and the sections allowed
  for guests. `tab_root_page.dart` uses it for `Guest`, and `app/router/guest_profile_page.dart` is
  **deleted** with its test. Sign in / Create account return to `/profile` (FR-058).
  Tests: `test/features/settings/presentation/pages/guest_settings_page_test.dart` (only the
  allowed sections; PTS) and extend `tab_root_page_test.dart`. Golden ST.2.
  *Notes* (2026-12-10): `features/settings/presentation/pages/guest_settings_page.dart` (ST.2) takes only the values and actions the kept sections need (it cannot show Account, Notifications, Sign out or Delete account); `app/router/guest_profile_tab_page.dart` wires it (the `SettingsCubit` from `LocaleCubit`, `pickAppLanguage`, Sign in / Create an account pushed with `from=/profile`, Contact us to `/contact`) and `tab_root_page.dart` builds it for `Guest` on Profile. `GuestAccountCard` moved to `features/settings/presentation/widgets/guest_account_card.dart` (nothing else used it); `PreferencesSection.languageOnly` leaves Notifications out. `app/router/guest_profile_page.dart` is deleted and its test is now `test/app/router/guest_profile_tab_page_test.dart` (language flow, return from Sign in / Create account); the other tests and the audit's G.7/G.8 steps (renamed ST.2) look for `GuestSettingsPage`. New tests: `guest_settings_page_test.dart`, the guest case in `settings_sections_test.dart`, `tab_root_page_test.dart` (ST.2 rows, Contact us), and the router-level return in `guest_tabs_flow_test.dart` (ST.2 → Sign in → signed in → `/profile` with `ProfilePage`). Golden: `test/goldens/profile/settings_guest_golden_test.dart` (ST.2, 4 PNGs). T063, T070 and T071 must wire the no-op rows in both `profile_tab_page.dart` and `guest_profile_tab_page.dart`. Decisions P9-1 to P9-8. Device check: see quickstart Phase 9 checkpoint.

**Checkpoint**: guests see ST.2.

---

## Phase 10: User Story 7 — Contact form (Priority: P2)

**Goal**: CT.1–CT.7 and CT.9: send name, phone and message. A student's fields are prefilled. The
text is kept on failure, and a guest's 401 leads to CT.9.

**Independent test**: QS12, QS7 (Contact).

- [X] T059 [P] [US7] `features/contact/data/models/contact_request_model.dart` `{name, phone,
  message}` (`toString` hidden) and `features/contact/data/datasources/
  contact_remote_data_source.dart` → `ApiEndpoints.contactUs` with `logBody: false`. It sends the
  bearer token when there is a session, and none for a guest.
  Test: `test/features/contact/data/datasources/contact_remote_data_source_test.dart` with the
  `contact/` fixtures.
  *Notes* (2026-12-10): `ContactRequestModel` (`toJson` gives `{name, phone, message}`, `toString` hidden) and `ContactRemoteDataSource` (`RequestExtras.logBody: false`). `ApiEndpoints.contactUs` is not public, so the auth interceptor sends the bearer token only when a session is stored and none for a guest. Fixtures `test/fixtures/api/contact/contact_success_200.json` and `contact_no_session_401.json` (captured). The redactor already masks `name`, `phone` and `message`. Decisions P10-1, P10-2.

- [X] T060 [US7] `features/contact/domain/` (`ContactOutcome { sent, needsAccount }`,
  `contact_repository.dart`, `send_contact_message_usecase.dart`) and
  `features/contact/data/repositories/contact_repository_impl.dart`. A 200 with `success:true` →
  `sent`. **401 without a session → `needsAccount`** (R11), never the expiry flow. A 401 with a
  session → 003's expiry. Anything else → `Failure`.
  Test: `test/features/contact/data/repositories/contact_repository_impl_test.dart`.
  *Notes* (2026-12-10): `ContactMessage` (name, E.164 phone, message; `toString` hidden), `ContactOutcome { sent, needsAccount }`, `ContactRepository`, `SendContactMessageUseCase`, `ContactRepositoryImpl`. The repository reads the stored token BEFORE the request, because 003's error interceptor clears it when it expires a session: no token and a 401 is `needsAccount` (the interceptor never fires the expiry for a request that carried no token, checked end to end in `contact_flow_test.dart` with the real interceptors); a token and a 401 is `Failure.unauthorized` and 003's expiry; a 200 with `success:true` and `data:true` is `sent`; everything else is a `Failure`. 27 data-layer tests. Decision P10-1.

- [X] T061 [US7] Inputs `features/contact/presentation/bloc/contact_name_input.dart`
  ("trimmed 1–100") and `contact_message_input.dart` ("trimmed 1–500, counter"), plus
  `contact_cubit.dart` (+ state):
  - prefill from `GetSignedInStudentUseCase` (name and phone; an unknown phone stays empty);
  - Send is enabled only when all three fields are filled;
  - the phone is validated for its country (003's `PhoneInput`);
  - busy locks the form (CT.4);
  - `sent` → CT.5;
  - failure keeps the text (CT.6);
  - offline → disabled (CT.7);
  - `needsAccount` → CT.9, with the text held in the route's cubit so that Sign in returns to the
    form with it.

  Tests: `test/features/contact/presentation/bloc/contact_cubit_test.dart` and
  `contact_inputs_test.dart` (the limits: 100/101, 500/501, whitespace only).
  *Notes* (2026-12-10): `ContactNameInput` (trimmed 1 to 100), `ContactMessageInput` (trimmed 1 to 500), core `PhoneInput` for the phone, `ContactState` (freezed) and `ContactCubit`. Send is enabled when the three raw values are non-empty (FR-050); the messages show when a field is left or on tap, so a message of spaces gives "Write a message". `init` prefills the empty fields from the profile (an unknown phone stays empty) and loads the countries. **Signing in replaces the router's stack (`AuthScreenExit` does `go`, then guard rule 3 redirects to `from`), which builds the form again, so a cubit held by the route alone would lose the text**; the new `ContactDraftStore` (an app singleton in `contact_dependencies.dart`, in memory only, 10 minutes, taken once) carries it: `keepForSignIn()` before Sign in or Create account opens, `init` restores it and then fills only the fields still empty, `discardKept()` when the student comes back without a session. `sessionStarted()` (a `BlocListener<AuthBloc>` in the route) covers the case where the same cubit is still there. `AppEmptyTone.success` (new, for CT.5's green bubble) and the icon `user-check` were added to core; `phone_prefill.dart` moved from `features/apply` to `core/utils` so both features share it. Tests: `contact_inputs_test.dart`, `contact_cubit_test.dart` (incl. the draft). Decisions P10-4, P10-5, P10-8.

- [X] T062 [US7] `features/contact/presentation/pages/contact_page.dart` (CT.1–CT.7, CT.9; CT.9
  from T004's frame), with the multi-line field (T018) and "Or reach us directly" (filled in by
  US8). The `contactPath` route is guest-allowed, and the Contact us rows (T048, T058) and PR.3's
  button open it.
  Test: `test/features/contact/presentation/pages/contact_page_test.dart` (PTS, every frame,
  guest → CT.9 → sign in → back with the text). Register in `contact_dependencies.dart`. Goldens
  `test/goldens/contact/` CT.1–CT.7, CT.9. Add privacy cases (the contact body and `message`).
  *Notes* (2026-12-10): `contact_page.dart` plus `contact_fields.dart`, `contact_field_controls.dart`, `contact_needs_account_card.dart`, `contact_sent_view.dart` and `contact_reach_directly.dart` (the multi-line field is `AppTextField` with `minLines`/`maxLines`/`maxLength` and the counter, from T018). `app/router/profile_routes.dart` builds the route (`_contact`): the cubit, the `ConnectivityCubit`, the `AuthBloc` listener and the Sign in / Create account pushes with `from=/contact`. The signed-in Profile row, ST.2's row and PR.3's button already push `contactPath`; the old placeholder expectations in `profile_routes_test.dart` and `tab_root_page_test.dart` now build the real page over `registerFakeContact()`. "Or reach us directly" is left as a seam: `ContactPage` takes optional `onWhatsApp`, `onCall`, `onEmail` and draws the block only when all three are given; `_contact` passes none (`TODO(T063)`), so there are no dead buttons (P10-3). Tests: `contact_page_test.dart` (PTS, every frame, EN and AR), `test/app/router/contact_flow_test.dart` (guest: ST.2 → Contact us → Send refused → CT.9 → Sign in → signed in → back on `/contact` with the same text and Send in place of the card; back out of Sign in or Create account keeps CT.9 and the text; the guest 401 over the real API stack is CT.9 and never the session-expired flow, then a real send with the token; a signed-in student's 401 is 003's expiry), goldens `test/goldens/contact/` (CT.1 to CT.7 and CT.9, EN and AR at 402 × 874 @1.0 and 360 × 640 @1.3, 32 PNGs), and the privacy cases in `test/features/auth/social_privacy_test.dart` ("US7": body, states, logs, `message` and the phone for an accepted, refused, failed and guest-401 send). No new strings. Decisions P10-1 to P10-9. Device check: see quickstart Phase 10 checkpoint.

**Checkpoint**: students and guests can use the form (QS12 needs Maro's new send allowance).

---

## Phase 11: User Story 8 — Reach Abeer Education directly (Priority: P2)

**Goal**: WhatsApp and Call sheets (ST.9/ST.10) and Email us, with the CT.8 toast when the target
can't open.

**Independent test**: QS11 (WhatsApp, Call, Email).

- [X] T063 [US8] `features/settings/domain/usecases/open_contact_point_usecase.dart` and its
  adapter `features/settings/data/contact_launcher.dart` over `url_launcher`:
  - WhatsApp: `https://wa.me/<digits>` with `LaunchMode.externalNonBrowserApplication`;
  - Call: `tel:<e164>`;
  - Email: `mailto:contact@applyuni.com`;
  - a `false` result or an exception → `couldNotOpen(target)`.

  Test: `test/features/settings/domain/usecases/open_contact_point_usecase_test.dart` with
  `test/helpers/fake_url_launcher.dart` (the URIs and modes; false and throw).
  *Notes* (2026-12-10): domain `features/settings/domain/{entities/contact_target.dart (ContactChannel, ContactTarget, ContactOpenOutcome = ContactOpened | ContactCouldNotOpen(target)), repositories/contact_launcher.dart (ContactLauncher), usecases/open_contact_point_usecase.dart}`; data `features/settings/data/contact_launcher.dart` (`UrlContactLauncher`). The use case returns the outcome, not an `Either`: opening an app has no server `Failure`, and the core `Failure` stays unchanged; a `false` answer or a throw is `ContactCouldNotOpen(target)`. The adapter calls `launchUrl` only (never `canLaunchUrl`) and logs only the channel and the exception's type. Registered in `app/di/settings_dependencies.dart` (`ContactLauncher`, `OpenContactPointUseCase`); `test/app/di/settings_dependencies_test.dart`. Tests assert the platform's `PreferredLaunchMode` (not `LaunchMode`) through `FakeUrlLauncher`. Platform config: no change. `AndroidManifest.xml` already has `<queries>` for `VIEW https`, `DIAL tel` and `SENDTO mailto` (added earlier in 009), and `launchUrl` needs neither them nor iOS's `LSApplicationQueriesSchemes` (only `canLaunchUrl` does), so `Info.plist` is untouched. Android's `FLAG_ACTIVITY_REQUIRE_NON_BROWSER` is API 30+ and `minSdk` is 24 (decision P11-2). Device check: see quickstart Phase 11 checkpoint. Decisions P11-1 to P11-3.

- [X] T064 [US8] Sheets `features/settings/presentation/widgets/reach_us_sheet.dart` (ST.9/ST.10
  from T004: country name from 003's CLDR asset in the active language, numbers shown left to
  right, `AppContacts` lists) and the CT.8 toast through `showAppSnackbar(tone: failed)`. Wire them
  to the Reach us section (T048), ST.2 (T058) and Contact's "Or reach us directly" (T062).
  Tests: `test/features/settings/presentation/widgets/reach_us_sheet_test.dart` (PTS, AR order,
  long country names) and extend `contact_page_test.dart`. Goldens ST.9, ST.10, CT.8.
  *Notes* (2026-12-10): `features/settings/presentation/widgets/reach_us_sheet.dart` (`showReachUsSheet`, `ReachUsSheet`, `ReachUsKind`) and `reach_us_groups.dart` (`groupContactPoints`, `contactNumberLabel`); the sheet takes plain country names (`countryName(iso)`) so it waits for nothing. The app layer is `app/router/reach_us_actions.dart` (`ReachUs.whatsApp/call/email(context)`): it reads `AppContacts`, `LoadCountriesUseCase` and `OpenContactPointUseCase` from get_it at the tap (not at build, so pages that show the rows need nothing registered), shows the sheet, and launches after the sheet has closed, so CT.8's `showAppSnackbar(tone: failed)` shows on the screen and not behind the barrier. Wired in `profile_tab_page.dart`, `guest_profile_tab_page.dart` and the Contact route in `profile_routes.dart` (no `TODO(T063)` is left). Core additions: `AppListRow.semanticLabel` (reads "country, number" for a row; copyWith keeps it; tested) and `ContactPoint.display` (the shown text where the parser's grouping reads badly: Egypt and the main line). `ContactReachDirectly` now stacks its three buttons when a label would not fit in a third (Decision P11-5). Tests: `reach_us_groups_test.dart`, `reach_us_sheet_test.dart` (PTS 1 and 2, AR order), `test/app/router/reach_us_actions_test.dart` (sheet, launch after the pick, CT.8 for each target, dismissal, ISO fallback), `contact_reach_directly_test.dart`, extended `profile_routes_test.dart` (Contact route), `tab_root_page_test.dart` (signed-in and guest Profile), `app_list_row_test.dart`, `app_contacts_test.dart`; helper `test/helpers/fake_reach_us.dart` (`registerFakeReachUs(sl)`). Goldens: `test/goldens/profile/settings_reach_us_golden_test.dart` (ST.9, ST.10; 8 PNGs), `ct8_app_missing` in `contact_golden_test.dart` (4 PNGs), and every Contact golden is regenerated because the route now draws "Or reach us directly" (the frames all draw it). The sheets are not in `test/audit` (the language sheet is not either). Device check: see quickstart Phase 11 checkpoint. Decisions P11-1 to P11-8.

**Checkpoint**: every reach-us target opens or explains itself.

---

## Phase 12: User Story 9 — Connected accounts (Priority: P2)

**Goal**: ST.4 lists the methods. On a password account, Connect runs the provider sign-in and
then asks for the password in ST.5 → ST.6. ST.7 covers "linked elsewhere" and ST.8 offline. A
provider-only account gets no Connect and a note.

**Independent test**: QS8.

- [X] T065 [US9] `SocialAuthRepositoryImpl.connect({idToken, password})` → `social-link` **with
  the session's bearer token** (API), mapped as `link`. On success, add the provider to the record
  and keep the current session (a new token in the reply replaces it, as 003 saves).
  Test: extend `social_auth_repository_impl_test.dart`.
  *Notes* (2026-12-10): `SocialAuthRepositoryImpl.connect({provider, idToken, password, providerEmail})` reads the session through the new `SessionWriter.readCurrent()` (so the constructor, and its five call sites, did not change) and sends `social-link` with `bearer: session.token`; no stored session is `Failure.unauthorized`. `link` and `connect` share two private helpers, `_linkOutcomeOf` and `_linkRefusalOf`, so the mapping is written once. **PROVISIONAL (spec 009 R2, Connect with a session):** the bearer variant is not captured, so it is built on Phase 5's `link` mapping and marked in `social_auth_repository.dart`, `social_auth_repository_impl.dart`, `contracts/account-api.md` and `test/fixtures/api/social/README.md`; the lead captures the real "linked elsewhere" reply on the device (decision P12-1). Differences from `link`: the body email is the account's own when it differs from the provider's or none was shared (P12-3); no push address is sent (P12-4); a 200 `LoggedIn` for another user id is never saved and is `LinkLinkedElsewhere`, and a 200 without `login` is `LinkRefused` (P12-5); "already linked" without "another" is `LinkAlreadyLinked` and teaches the phone's record. Test: the `connect` group in `social_auth_repository_impl_test.dart`. Decisions P12-1, P12-3 to P12-5.

- [X] T066 [US9] `connect_provider_usecase.dart`:
  1. `SocialAuthService.signIn`; cancel → nothing.
  2. Hand the token to the sheet's password step.
  3. On submit → `connect`.
  4. `signOut()` after any end.

  Test: `test/features/auth/domain/usecases/connect_provider_usecase_test.dart`.
  *Notes* (2026-12-10): domain `entities/connect_provider.dart` (`ConnectGrant`, `ConnectStartResult` = Ready, Cancelled or Failed) and two use cases: `StartConnectProviderUseCase` (the provider's sheet; a cancel or a failure signs the phone out of the provider; `available` = Google, plus Apple on iPhone) and `ConnectProviderUseCase` (`ConnectProviderParams(grant, password)`). The second counts a wrong password through Change password's counter (`recordChangeFailure`; `clearChangeAttempts` on a connection), signs out of the provider after a connection, an already-connected reply, another account's provider and a refused token, and does not after a wrong password or a failure, because the sheet stays open and uses the same token (the cubit signs out when the sheet closes). It never touches guest mode. Registered in `app/di/auth_dependencies.dart`. Tests: `connect_provider_usecase_test.dart` (11). Decision P12-2.

- [X] T067 [US9] `features/profile/presentation/bloc/connected_accounts_cubit.dart` (+ state):
  - rows from `GetSignInMethodsUseCase` (Apple on iOS only);
  - a provider's email only while this session has seen it (memory);
  - Connect hidden for provider-only accounts, with the note (FR-042);
  - ST.5's password sheet with **5 failures / 30 s through the change-password counter**;
  - `linkedElsewhere` → ST.7, `alreadyLinked` → Connected (FR-043);
  - offline → ST.8.

  Test: `test/features/profile/presentation/bloc/connected_accounts_cubit_test.dart`.
  *Notes* (2026-12-10): `connected_accounts_cubit.dart`, `connected_accounts_state.dart` (+ `.freezed.dart`) and `connect_password_input.dart` (a formz input local to profile, so no cross-feature presentation import). Steps `idle`, `signingIn`, `password`, `connecting`; notices `offline` (ST.8), `linkedElsewhere` (ST.7), `failed`; sheet errors `wrongPassword`, `offline`, `failed`. The provider's token lives only in the cubit's private `_grant` (never in state, storage or the printed state); the printed state has no email or password. The rows come from `GetSignInMethodsUseCase`; Apple is offered on iPhone only (`available`); a provider's email shows only while this screen lives (`emails`); a provider-only account gets no Email row, no Connect and the note (FR-042). Five wrong passwords start a 30 s wait read from Change password's counter, with the `Ticker` countdown. An `alreadyLinked` reply is Connected without an error (FR-043). A 401 ends quietly (spec 003's expiry flow owns it). Registered as a factory in `app/di/profile_dependencies.dart` (`profile_dependencies_test.dart`). Tests: `connected_accounts_cubit_test.dart` (28), helper `test/features/profile/connected_accounts_test_setup.dart` (`FakeConnectedAccounts`, `registerFakeConnectedAccounts`). Decisions P12-2, P12-6, P12-7, P12-8.

- [X] T068 [US9] `features/profile/presentation/pages/connected_accounts_page.dart` (ST.4–ST.8),
  with the password sheet `connect_password_sheet.dart` and the ST.6 toast. Route
  `connectedAccountsPath`. Profile chips update when the page returns.
  Tests: `test/features/profile/presentation/pages/connected_accounts_page_test.dart` (PTS, each
  frame, Android without Apple). Goldens ST.4–ST.8.
  *Notes* (2026-12-10): `connected_accounts_page.dart` with `connected_account_row.dart`, `connected_account_tile.dart`, `connected_label.dart`, `connected_accounts_note.dart`, `connected_accounts_banner.dart` and `connect_password_sheet.dart` (ST.5; built outside the route's providers, so it takes the cubit with `BlocProvider.value`; non-dismissible and `PopScope(canPop: !busy)` while the request runs; Cancel or the system back signs out of the provider). The ST.6 toast is `showAppSnackbar`. Core addition: `AppProviderButton.compact` (the row's small pill, 48 tall to tap; `app_provider_button_test.dart`). Route `connectedAccountsPath` is built by `_connectedAccounts` in `app/router/profile_routes.dart` (cubit through get_it plus `load()`, `ConnectivityCubit`, the student from `AuthBloc`); the Profile row and Profile details open it, and `profile_tab_page.dart` reloads `ProfileCubit` when the page returns, so the chips update (ProfileCubit reads once, P6-1). Tests: `connected_accounts_page_test.dart` (38; PTS, every frame, Android without Apple, provider-only, long email, the sheet, the keyboard, the wait), `tab_root_page_test.dart` (a Connect then back shows the new chip) and `profile_routes_test.dart`; privacy cases in `test/features/profile/connected_accounts_privacy_test.dart` (the real stack: body, bearer, states and log hold no token, password, email or message, for a connection, a wrong password, a 500 and a lost connection). Goldens: `test/goldens/profile/settings_connected_golden_test.dart` (ST.4 to ST.8; 20 PNGs). No new strings. Decisions P12-9 to P12-12. Device check: see quickstart Phase 12 checkpoint.
  *Fix after the device check* (2026-12-10, lead): a reply that came after a busy frame left the sheet open (its `maybePop` was refused by its own `PopScope`); `_onState` now closes it with `Navigator.pop` when it is the top route. Tests: `connected_accounts_page_test.dart`, "a slow reply still closes the sheet" (ST.6 and ST.7, en and ar). Decision P12-13.

**Checkpoint**: a password account can add Google (fakes; QS8 after T011).

---

## Phase 13: User Story 10 — Notifications status, legal pages, app info (Priority: P3)

**Goal**: the notifications row shows On or Off and opens the app's notification settings.
Privacy and Terms open in the in-app browser. The version shows; Rate is hidden while there is no
store id.

**Independent test**: QS10, QS11 (Privacy, Terms, Rate).

- [X] T069 [US10] Notifications row (R13): `settings_cubit.dart` reads 008's
  `GetNotificationPermissionUseCase` (On when `granted`). It re-reads on resume through an
  `AppLifecycleListener` in the section widget. A tap → `AppSettingsOpener.openNotificationSettings()`
  through a settings use case wrapping 008's opener. Off is highlighted with its hint (ST.1).
  Test: extend `settings_cubit_test.dart` and `preferences_section_test.dart` (On, Off, resume
  updates).
  *Notes* (2026-12-10): `SettingsState` gains `notificationsOn` (bool?) and `version` (String?). `SettingsCubit` takes `getAppVersion` (required), `getNotificationPermission` and `openNotificationSettings` (both optional: a guest's cubit passes none, so a guest never reads the phone's permission) and `ratePage` (Uri?). `refreshNotifications()` reads 008's `GetNotificationPermissionUseCase` (On when `granted`, Off for the other three; a failed read leaves the row as it was); `openNotificationSettings()` calls the new `features/settings/domain/usecases/open_notification_settings_usecase.dart`, which wraps 008's `PushRepository.openSettings()` (that already runs `AppSettingsOpener.openNotificationSettings()`), so the row and 008's banner go the same way. `PreferencesSection` is now a `StatefulWidget` with an `AppLifecycleListener` calling a new `onResume` callback (null for `.languageOnly`); the pages pass `cubit.refreshNotifications`. The cubit is built by `app/router/settings_cubit_factory.dart` (`createSettingsCubit(localeCubit, withNotifications:)`, get_it for the use cases; it reads the version and the status at once), used by `profile_tab_page.dart` and `guest_profile_tab_page.dart`. DI in `app/di/settings_dependencies.dart`. Tests: `settings_cubit_test.dart` (18), `preferences_section_test.dart` (resume On/Off, tap, Arabic, gone section, guest), `tab_root_page_test.dart` (signed-in Profile On, Off with hint, resume). Test helpers: `test/helpers/fake_settings.dart` (`registerFakeSettings`, called by `ApplyFlowHarness.setUp`), mocks in `mocks.dart`. No golden changes: the rows were already drawn with On/Off and the version in 009's earlier goldens. Decisions P13-1, P13-2. Device check: see quickstart Phase 13 checkpoint.

- [X] T070 [P] [US10] Legal rows: reuse 003's `openLink` (`launchUrl(..., inAppBrowserView)`) with
  `AppLinks.privacyPolicy` / `AppLinks.terms`. A failure shows 003's link-failed message as a
  toast.
  Test: extend `test/features/settings/presentation/widgets/legal_section_test.dart`.
  *Notes* (2026-12-10): `app/router/settings_links.dart` (`SettingsLinks.privacyPolicy`, `.terms`, `.rate`; the app layer, like `ReachUs`) runs the new `features/settings/domain/usecases/open_link_usecase.dart` (`OpenLinkUseCase`, never throws; `LinkTarget.inApp` / `.external`; contract `domain/repositories/link_launcher.dart`; adapter `data/link_launcher.dart` = `launchUrl` with `inAppBrowserView` or `externalApplication`). It reuses 003's launch mode and `AppLinks`, not 003's page code. A page that cannot open shows `showAppSnackbar` (failed tone) with 003's `linkOpenFailed`. Both Profile tabs wire it. Tests: new `test/features/settings/presentation/widgets/legal_section_test.dart` (en and ar: in-app mode and URL, a false answer, a throw, 360 x 640 @ 1.3), `open_link_usecase_test.dart`, `guest_profile_tab_page_test.dart` and `tab_root_page_test.dart`. Decision P13-3.

- [X] T071 [US10] About:
  - `features/settings/domain/usecases/get_app_version_usecase.dart` with the adapter
    `features/settings/data/app_version_reader.dart` (`PackageInfo.fromPlatform()` →
    `"${version} (${buildNumber})"`);
  - Rate is hidden while the running platform's store id in `AppContacts` is empty (FR-049);
  - Rate opens the store URL from R14 externally, and a failure shows the CT.8-style toast;
  - Version does nothing when tapped.
  *Notes* (2026-12-10): `domain/repositories/app_version_reader.dart`, `domain/usecases/get_app_version_usecase.dart` (`Either<Failure, String>`; a throw is `Failure.unknown()`) and the adapter `data/app_version_reader.dart` (`PackageInfoAppVersionReader`, `PackageInfo.fromPlatform()` -> `"1.0.0 (12)"`, or the version alone when the build number is empty). The cubit reads it once (`loadVersion()`, later calls do nothing); About shows it LTR-isolated and a tap does nothing (no `onTap`). Rate: `domain/entities/store_link.dart` (`StoreLink.ratePage(AppContacts, isIos:)`) answers null while the running platform's id is empty, so the row is hidden; otherwise R14's URL (`https://apps.apple.com/app/id<id>?action=write-review`, `https://play.google.com/store/apps/details?id=<package>`) opens externally; a failure shows the existing `reachUsStoreCouldNotOpen` toast (CT.8-style). The store page is resolved once in `createSettingsCubit` from `sl<AppContacts>()` and `defaultTargetPlatform`, and kept as `SettingsCubit.ratePage`. Tests: `get_app_version_usecase_test.dart` (use case and reader), `store_link_test.dart`, new `about_section_test.dart` (hidden with the real set and with only the other platform's id, shown with an injected `AppContacts`, Android and iPhone URLs and modes, the toast, Version LTR and inert, 360 x 640 @ 1.3), `guest_profile_tab_page_test.dart`, `tab_root_page_test.dart`. No new strings. Decisions P13-4, P13-5.

  Tests: `test/features/settings/domain/usecases/get_app_version_usecase_test.dart` and
  `about_section_test.dart` (hidden when empty, shown when set via an injected `AppContacts`).

**Checkpoint**: every settings row works.

---

## Phase 14: User Story 12 — Open an application from its status notification (Priority: P3)

**Goal**: a status notification (`contentType` 3, `value` = application id) opens AL.2 from the
list and from a push. **PROVISIONAL (R16).**

**Independent test**: needs a real status notification (Waiting on Maro); against fixtures until
then.

- [X] T072 [US12] `features/notifications/data/models/notification_model.dart` gains `contentType`
  (int?) and `value` (String?). `domain/entities/app_notification.dart` gains
  `target: NotificationTarget` (`applicationStatus(int id)` | `none`), set when
  `contentType == 3` and `value` parses as an int. Mark both `PROVISIONAL (spec 009 R16)`, and
  update the comment at `notification_model.dart:9`.
  Test: extend `test/features/notifications/data/models/notification_model_test.dart` (3 + int,
  3 + GUID → none, 6 + GUID → none, missing).
  *Notes* (2026-12-10): `domain/entities/notification_target.dart` is the new sealed `NotificationTarget` (`.applicationStatus(id)` as `ApplicationStatusTarget`, `.none()` as `NoNotificationTarget`, and `NotificationTarget.fromServer(contentType:, value:)`, the one place the rule lives: `contentType == 3` and `value` plain ASCII digits, positive, in an int; a GUID, a sign, a decimal, zero or a blank value gives `none`). `AppNotification.target` (default `none`, in `props` and kept by `copyWith`); `NotificationModel.contentType` (int?) and `value` (String?; a JSON number is read as its digits), all marked `PROVISIONAL (spec 009 R16)`, and the header comment of the model updated. `NotificationsListState.targetOf(id)` (not the cubit, so page tests over a mocked cubit keep working) finds the target of a row. Tests: `notification_model_test.dart` (3 + int, 3 + number, 3 + GUID, 6 + GUID, zero/negative/decimal/blank, missing, the real dev fixture), `notification_entities_test.dart`. The status items are built inline (no fixture invented). Device check: see quickstart Phase 14 checkpoint.

- [X] T073 [US12] List tap: after 008's mark-read, the page pushes
  `AppRoutes.applicationDetailsPath(id)` when the target is `applicationStatus`.
  `NotificationsListCubit` exposes the target; the page does the navigation.
  Test: extend `test/features/notifications/presentation/pages/notifications_page_test.dart`
  (status → AL.2; other → unchanged; not found → 007's state).
  *Notes* (2026-12-10): `NotificationsPage` gained a required `onOpenApplication(int)` callback (like `onBack`/`onExplore`); the route (`catalogue_routes.dart`) pushes `AppRoutes.applicationDetailsPath(id)` on the router, the dev preview host passes a no-op. A tap calls `cubit.tapRow(id)` first (the optimistic read look is emitted at once; the request is not awaited), then, when `state.targetOf(id)` is an application, `onOpenApplication`. A row that leads somewhere is tappable even when it is read (`NotificationsList` enables `onTap` for `unread || target != none`); `tapRow` ignores a read row as before (FR-010). Other rows behave exactly as before. Tests: `notifications_page_test.dart` (group US12: unread status marks then opens, read status opens, unread no-target only marks, read no-target not tappable, row read this visit still opens) and, on the app's real router, `test/app/router/applications_routes_test.dart` (tap opens MA.2 over the list and back returns to it; a not-found application shows 007's MA.7 state). Device check: see quickstart Phase 14 checkpoint.

- [X] T074 [US12] Push tap: `push_message_mapper.dart` and `PushTapIntent` gain `contentType` and
  `value` (PROVISIONAL). `app/push_tap_router.dart` opens the list and then pushes the details, so
  back leads to the list. A signed-out student goes through sign-in with that location as `from`.
  Test: extend `test/app/push_tap_router_test.dart` and the mapper test.
  *Notes* (2026-12-10): `PushMessage` and `PushTapIntent` gained `contentType` (int?) and `value` (String?) plus a `target` getter (both PROVISIONAL, spec 009 R16). `pushMessageFromMap` reads `data.contentType` and `data.value` as FCM strings (ints tolerated; a bad `contentType` becomes null). `PushRepositoryImpl._tapOf` and the banner's tap in `app.dart` copy the two fields into the intent, so warm (`onMessageOpenedApp`), cold (`getInitialMessage` through `launchTap`) and in-app-banner taps all carry them. `PushTapRouter._open`: signed in, the list is shown as 008 did (Explore, then the list when launched by the tap; the open list gets its highlight request instead of a second push) and the details are then pushed on top, so back goes details, list, previous screen; the same application already on top is not pushed again; a new account still on Account created goes to the details (`go`, so the guard carries them as the return location and "Start exploring" lands there; no list under them). Signed out: Sign in with `from` = `/applications/<id>` (the list location when there is no status target); `expired` still sets `reason`; the guard then lands on the details after sign-in. A guest still gets G.6 and no details. Taps held before the first frame, and the launch tap, use the same path. Payload keys (`data` map): `notificationId`, `contentType` = `"3"`, `value` = `"<application id>"`, plus a `notification` block (title, body): 008 registers no background handler, so a data-only push is not shown by the system when the app is in the background or closed. Tests: `push_message_mapper_test.dart`, `push_repository_impl_test.dart` (warm and cold), `test/app/push_tap_router_test.dart` (group: warm, banner, list already open, same application twice, cold launch, held tap, signed out, expired, launched signed out, guest, other kinds). Device check: see quickstart Phase 14 checkpoint.

**Checkpoint**: status notifications open their application (fixtures only).

---

## Phase 15: Polish & cross-cutting

- [X] T075 [P] Remove dead code: the old Profile strings (`profileComingSoon`, …) if unused, the
  `TestErrorButton` placement (keep it on prod debug builds in the new profile page if it was
  there), and old routes. Check with `fvm flutter analyze` and a grep.

  *Notes* (2026-12-10): Removed the ARB keys `profileComingSoon`, `profileSignedInAs`, `settingsTitle`, `contactCounter` and `contactSending` (both ARB files, gen-l10n rerun; `arb_parity_test` allow-list and the profile page test updated) and `lib/app/router/route_placeholder_page.dart` (no route left; its test reference went too). `TestErrorButton` kept. A scan of files, classes, route constants and public members of the 009 directories found nothing else unused. 007's `documentsKindPdf/Image/Unknown` are unused but belong to 007 and stay. Decisions P15-1, P15-2.

- [X] T076 [P] Audits: add the new screens to `test/audit/` (`small_screen_sweep_test.dart`,
  `tap_target_guideline_test.dart`, `semantics_labels_test.dart`, `rtl_direction_test.dart`,
  `contrast_test.dart`) in a new `test/audit/account_audit_screens.dart`.

  *Notes* (2026-12-10): `test/audit/account_audit_screens.dart` (49 screens) feeds the small-screen sweep (392 tests, green), the semantics audit (provider buttons, avatar, link logos, pills), the RTL audit (non-mirrored marks, logos on the start side) and the contrast audit (provider pairs, Google outline, "Off", success, locked values, avatar initials). No widget defect was found. The tap-target audit (lead, Maro's choice "Tall viewport, then exceptions"): the account screens run with every guideline on; A.21 "Create account, refusal", PR.1, "PR.1 long name and email", PR.7 and "ST.1 Apple only" are opened in a 402 x 2600 view (`_tallAccountScreens`), where nothing is cut by the scroll edge, and all pass, so no screen needed the guideline-off exception. AD.6 "Deleting" joins `_sectionsWithoutControls` (every control is locked while the deletion runs). Decisions P15-3 to P15-5.

- [X] T077 [P] Privacy pass: `social_privacy_test.dart` covers every request, entity, state and
  `toString` of this spec, plus `grep -rn "print(" lib`. The Sentry scrubber test gains `idToken`
  and `message`.

  *Notes* (2026-12-10): `social_privacy_test.dart` now also covers the Profile state and cubit, the Connect grant, params and state, the three deletion proofs, the Contact cubit and a status push intent, and scans `lib` (`print(` and `debugPrint(` found nowhere; the ID token is logged only in `lib/app/dev/`). The Sentry scrubber test gained `idToken`, `password`, `deviceToken`, names, phone and `message` in request data, contexts and breadcrumbs. Decision P15-6.

- [X] T078 [P] Run all goldens (`fvm flutter test --tags golden`) on Linux, and check the PNGs
  into `test/goldens/{auth_social,profile,settings,contact,account_deletion}/goldens/`.

  *Notes* (2026-12-10): `fvm flutter test --tags golden -j 6`: 262 golden tests, all pass, none regenerated. Decision P15-8.

- [X] T079 Coverage: `fvm flutter test --coverage` then `fvm dart run tool/check_coverage.dart`
  (domain + data ≥ 80%, blocs ≥ 80%).

  *Notes* (2026-12-10): `fvm flutter test -j 6 --coverage` (12,384 tests, all pass) then `tool/check_coverage.dart`: domain + data 96.8 % (4,737/4,891), blocs 99.5 % (2,847/2,859): PASS. Added `value_equality_test.dart`. Also fixed the one `check_design_tokens` violation (P15-7). Decision P15-9.

- [X] T080 `grep -rn PROVISIONAL lib test` matches plan.md's PROVISIONAL table. Update the table
  and the PR text.

  *Notes* (2026-12-10): plan.md's PROVISIONAL table now matches `grep -rn PROVISIONAL lib test` (the G1-G9 replies were captured on 2026-12-09, so those rows are gone; the wrong-account `remove-account`, Connect with a session, "students only", Apple, FR-059, prod Google and the prod iOS URL scheme are listed with the file that carries each mark). A "Release blockers (PROVISIONAL), for the PR" section follows, with the older specs' marks (008 R2/R3/R4/R11, 007, 006, 003 FR-015). Decision P15-10.

- [X] T081 Update plan.md, research.md, data-model.md, the contracts and quickstart.md to what was
  built. Where the build departs from the plan, add a row to
  `specs/009-profile-settings-account/decisions-for-maro.md`, giving the default built in the
  meantime.

  *Notes* (2026-12-10): plan.md gained an "As built" section and its table rows were corrected; research R4, R8, R10, R11 and R13, data-model, `contracts/account-api.md`, quickstart's prerequisites and `strings-for-review.md` follow what was built. Decision P15-11 lists them.

- [X] T082 Write `specs/009-profile-settings-account/backend-note.md` from R23, for Maro to send.

  *Notes* (2026-12-10): `backend-note.md` written (what we found on dev, and what we need: the slow `Auth/create`/login, the two replies still to confirm, the status-notification contract, dev's "Welcome" notification). No personal data, address or token. Decision P15-12.

### Waiting on Maro or the backend

- [X] T083 **Maro**: R24's dev console step (unblocks T002/T003's config downloads and T011).
  *Notes*: done by Claude at Maro's request: Google enabled on 2026-12-08 (new dev configs in the
  repo); account linking switched to "Link accounts that use the same email" on 2026-12-09 (R8).
- [X] T084 **Maro**: approve the CLAUDE.md v1.18 text (R22). Then Claude applies it to `CLAUDE.md`
  and regenerates `.specify/memory/constitution.md` (1.18.0).
  *Notes*: approved 2026-12-08 ("Approve all open items"); applied the same day.
- [X] T085 **Maro**: review the five Claude-drawn frames (T004), the strings
  (`strings-for-review.md`) and `decisions-for-maro.md`.
  *Notes*: the plan's four lead decisions (redacting `message`, 008's settings opener, no logout
  on deletion, shared wait counters) were approved on 2026-12-08. The frames, strings and any
  implement-time decisions don't exist yet, so this stays open until they do.
  *Closed 2026-12-12*: Maro approved the frames, strings and decisions as built, with his answers to
  the open items (strings-for-review.md "Unsure" 1–11, P6-10, P12-1, P12-14, P13-7; decisions
  P15-14 to P15-16). A native Arabic reader still checks the Arabic before release.
- [X] T086 **Maro**: a new contact-send allowance for QS12 (2 of 2 used on 2026-12-08).
  *Notes*: approved 2026-12-08. Taken as the same size as before: at most 2 sends (one as a
  student, one as a guest), each still announced before it is sent.
- [ ] T087 **Maro / backend**: a real application-status notification on a throwaway, to capture
  R16 (T072–T074 stay PROVISIONAL until then).
- [ ] T088 **Maro**: prod Firebase steps (R24 prod), and the Apple Developer setup (R24 Apple), then
  captures on prod with his approval.

### Device checks

- [x] T089 Android emulator checks QS1–QS15 on the dev flavor (memory `emulator-lifecycle`).
  - Use masked UI dumps where an email shows (memory `device-checks-without-exposing-pii`).
  - Each write needs Maro's OK.
  - Close the emulator afterwards.
  - Record the results in quickstart.md.
  *Notes* (2026-12-10): run in Maro's budget (P15-13); results in quickstart.md's Phase 15
  checkpoint. QS4, QS5, QS8 (ST.6 and ST.7), QS13, QS14, QS15 and the N.8 banner passed; the earlier
  QS passed at Phases 3–14. Only on widget tests: QS2's Profile part for a Google-only account and
  QS7 on A.19 and AD.3 (QS2's Profile part and QS7 on AD.3 passed on 2026-12-12, quickstart's
  close-out check; QS7 on A.19 stays covered by widget tests). The "linked to another user" reply with a bearer was captured
  (`social_link_linked_elsewhere_400.json`). Nothing from this run is left on dev; the emulator was
  closed.
- [ ] T090 iOS checks (QS16 and the iOS lines of the others): need a Mac, an iPhone and R24's Apple
  setup. They are left open, as with 001–008.
- [X] T091 After Maro's approval: CLAUDE.md §15 row 009 → 🟡, with what it waits on (status-only
  edit, changelog line).
  *Notes* (2026-12-12): approved by Maro; row 009 → 🟡 with its waits-on line, the 009/010 blocker
  and 009's prod blockers updated, and a status-only changelog line (stays v1.18).

---

## Dependencies & execution order

### Phases

- **Phase 1** (T001–T005): T001 first. T002–T004 are [P]. T005 can run alongside T002–T004.
- **Phase 2** (T006–T026) blocks every story:
  - T006 → T007 → T008. T009 needs T006. T010 needs T007 + T008.
  - **T011 needs T010 and Maro's T083.** T012–T014 follow T011, or start PROVISIONAL if T083 is
    late (T011's last bullet).
  - T015–T026 need T001. T022 needs T006.
- **US1** (Phase 3) needs Phase 2.
- **US2 and US3** need US1 (the cubit and the pending sign-in).
- **US5** needs Phase 2 only, so it can run alongside US1–US3.
- **US4** needs US5 (the entry row) and T007/T016.
- **P2**: US6, US11, US7, US8 and US9 need US5. US9 needs US3's link mapping. US8's sheets are
  also used by US7 and US11 (wire them last).
- **P3**: US10 needs US5. US12 is independent of the others (008's code only).
- **Polish** last. T089 needs T011.

### Within a story

Domain → data (repository + tests) → use case → cubit → page → goldens and privacy cases.

### Task-level ordering worth knowing

- T032 (the sign-out addition) and T052 (deletion) both edit `auth_repository_impl.dart`. Do T032
  first.
- T048 creates the section widgets that later stories fill in. Don't run it in parallel with
  T057, T064 or T069–T071.
- T049 and T058 both edit `tab_root_page.dart`, in that order.
- T041, T054 and T067 use different counters: sign-in for linking; change-password for deletion
  and Connect.

## Parallel examples

- **Phase 1**: T002, T003 and T004 together, after T001.
- **Phase 2**:
  - T009, T012, T013, T017, T018, T019, T020 and T021 together once T006 exists.
  - T012/T013 only after T011 (or PROVISIONAL).
- **After US5**: US6 (T057), US11 (T058) and US7's data layer (T059–T060) in parallel, by
  different sub-agents.
- **US12** (T072–T074) can run any time after Phase 2, by a separate sub-agent.

## Implementation strategy

### MVP: provider sign-in (US1 + US2 + US3)

1. Finish Phases 1–2, captured if T083 is done.
2. Build US1, then US2 and US3.
3. Stop and check QS1–QS5 on the emulator.

### Next: the Profile hub and deletion (US5 → US4)

Building US5 and US4 meets the store requirement for account deletion. Check QS13–QS14.

### Then: P2 settings (US6, US11, US7, US8, US9), and last P3 (US10, US12)

## Notes

- 91 tasks (T001–T091).
- Every phase is delegated to sub-agents and reviewed by the lead. Commits are made only when Maro
  asks.
