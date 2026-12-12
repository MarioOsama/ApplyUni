# Implementation Plan: Profile, settings, contact us, account deletion & Google/Apple sign-in

**Branch**: `009-profile-settings-account` | **Date**: 2026-12-08 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/009-profile-settings-account/spec.md`

## Summary

Students can continue with Google (Android and iPhone) or Apple (iPhone) on Welcome, Sign in and
Create account:

- A known account signs straight in.
- A new one completes its account with a required phone number (A.17/A.18).
- An email that already has a password account links after that password (A.19/A.20, or A.23 from
  "Link it instead").
- Closing the provider's sheet does nothing.

The Profile tab becomes the hub. It shows:

- the profile card and details (read only, from the session);
- connected accounts (ST.4, Connect for password accounts);
- language;
- the notifications status;
- privacy and terms;
- reach us: WhatsApp, call and email sheets for every country;
- the version and Rate;
- Change password (password accounts only);
- Sign out;
- Delete account.

Contact us sends name, phone and message. Deletion re-verifies with the password, a fresh provider
sign-in, or both (AD.5b, Apple-linked password accounts). It then cleans the phone, withdraws
Apple's authorization and lands on Welcome. Guests get ST.2 with Sign in and Create account in place
of the account rows.

Approach:

- **New `core/auth/`**: the `SocialAuthService` contract and its Firebase + google_sign_in
  implementation, the only code that touches those packages
  ([contracts/social-auth-service.md](contracts/social-auth-service.md)).
- **Auth (003) extended**:
  - new endpoints: `social-login`, `social-link`, `create` with `idToken`, `remove-account`;
  - `hasPassword` in the session;
  - the known-sign-in-methods record (R4);
  - `SocialSignInCubit` on the three auth screens;
  - Complete account, Link account and A.23 behind an in-memory `SocialSignInSession`;
  - account deletion with `UnauthReason.accountDeleted`.
- **New features**: `profile` (tab hub, details, connected accounts), `settings` (rows, reach us,
  about), `contact` (form). They replace `ProfileSignOutPage` and `GuestProfilePage`.
- **008 touched**: the notification item and the push payload gain `contentType` and `value` for
  FR-059 (PROVISIONAL, R16).
- **Native**: the iOS Google URL scheme per flavor and the Sign in with Apple entitlement; Android
  `<queries>` for `tel` and `mailto`.

**Captured on 2026-12-08** (research R1):

- read-only on dev and prod: `social-login`, `social-link` and `remove-account` without a valid
  token;
- with throwaway S1 (each write approved by Maro): `login` with `hasPassword`, contact with and
  without a session (401), `remove-account` with a wrong and then the right password, and `login`
  after the deletion.

Every reply that needs a real Firebase ID token (G1–G10) waits for Maro to enable Google on the dev
Firebase project (R24). It is the **first implement task**, each write after his OK. Until then
those DTOs are PROVISIONAL (table below).

**Plan-time answers from Maro (2026-12-08)** (research R0):

- packages: the three packages, with no `sign_in_with_apple`;
- Firebase console changes: dev only, by Claude;
- the ID token is logged at debug level by a dev-only action;
- test accounts: new dev throwaways;
- sign-out keeps 003's routing (→ Sign in);
- CLAUDE.md: v1.18 proposed, then approved and applied (constitution 1.18.0);
- the spec ends 🟡;
- the provider code goes in `core/auth/`;
- reach-us values live in a committed config class;
- writes W1–W4 approved.

**Baseline**: branched from `dev` after spec 008's merge (PR #9). The PR targets `dev`.

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM)

**Primary Dependencies**: the approved set, plus (Maro, 2026-12-08; R5) `firebase_auth ^7.0.1`,
`google_sign_in ^7.2.0` and `package_info_plus ^9.0.1` (already transitive through
`sentry_flutter`). `url_launcher ^6.3.2` (003), `firebase_core` (008) and `phone_numbers_parser`
(003) are reused.
Resolved on 2026-12-08 (T001): firebase_auth 7.0.1, google_sign_in 7.2.0, package_info_plus 9.0.1
(now direct). New transitives: firebase_auth_platform_interface 9.1.2, firebase_auth_web 6.3.2,
google_sign_in_android 7.2.11, google_sign_in_ios 6.2.5, google_sign_in_platform_interface 3.1.0,
google_sign_in_web 1.1.3, google_identity_services_web 0.3.3+1.

**Storage**:

- The secure-storage `session_details` gains `hasPassword`; `phoneNumber` is already kept since 006
  (R3).
- New secure-storage key `known_sign_in_methods` (R4). It is kept across sign-out and expiry and
  is allowed by CLAUDE.md §7 since v1.18.
- No new preferences. The 5-failures / 30 s wait (clarify) reuses existing counters:
  - Link account and A.23 are password attempts before a session, so they share the sign-in counter
    (`SignInAttempts`).
  - Connect and deletion are checks inside a session, so they share 004's change-password counter
    (`ChangePasswordAttempts`), as 004 kept its in-session check apart.
  - Five failed deletions therefore never lock the student out of signing in.
- Provider hints, the pending sign-in and Apple's authorization code live in memory only.

**Testing**: `flutter_test`, `bloc_test` and `mocktail`.

- Fixtures in `test/fixtures/api/{social,account,contact,auth}/`.
- `SocialAuthService` is faked: tests never load Firebase or google_sign_in.
- Goldens for the new frames (EN/AR × 402 × 874 @ 1.0 and 360 × 640 @ 1.3), Linux only, tag
  `golden`.

**Target Platform**: Android (minSdk 24) and iOS 15+ phones. Apple sign-in is iOS only.

**Project Type**: mobile app (Flutter), feature-first Clean Architecture.

**Performance Goals**: SC-001–SC-011 of the spec. A provider sign-in adds at most 3 s for the push
address (008's limit). Settings rows open their targets in under 1 s.

**Constraints**:

- CLAUDE.md v1.18 (constitution 1.18.0; R22, approved and applied 2026-12-08).
- No token, password, name, email, phone or message in logs or Sentry (FR-062, R19).
- EN/AR RTL, text scale 1.3, 360 × 640.
- Dev builds reach the dev Firebase project only.
- iOS can't be checked on Linux.

**Scale/Scope**:

- About 45 frames (A.16–A.23, PR.*, ST.*, CT.*, AD.*), 5 of them drawn by Claude (R21).
- 3 new features (`profile`, `settings`, `contact`) and auth extended.
- `core/auth/` new; `core/config/app_contacts.dart` new.
- 2 shared components added (multi-line field, initials avatar).
- About 110 new strings (`social…`, `profile…`, `settings…`, `contact…`, `deleteAccount…`).

## Constitution Check

*Gate: checked before Phase 0 and again after Phase 1 (this plan).*

**Scope & workflow**

- [x] Roadmap order: 009 follows 008 (merged).
- [x] `spec.md` names no packages, classes or paths.
- [x] Nothing guessed:
  - the captured replies are fixtures;
  - every token-based reply is **PROVISIONAL**, a release blocker, and captured first in implement;
  - the "students only" text and every Apple item stay PROVISIONAL (not capturable on Linux).
- [x] **Endpoints**: `Auth/social-login`, `social-link`, `create` (+ `idToken`), `remove-account`,
      `ContactUs/PostContactUs` and `Application/{id}` are all in §15 row 009 (v1.17). `Auth/login`,
      `logout` and the notifications endpoints are reused. No back-office endpoint.
- [x] `userType: 2` on every creation.

**Stack & dependencies**

- [x] Three packages, each approved by Maro (Complexity Tracking). §3's wording is corrected in
      v1.18 (no `sign_in_with_apple`, `package_info_plus` direct).
- [x] Latest compatible versions, caret ranges, lock file committed.

**Architecture & state**

- [x] Feature-first: `features/profile`, `features/settings`, `features/contact`; auth extended.
- [x] `core/auth/` is listed in §4 since v1.18 (Maro chose it; approved 2026-12-08).
- [x] Domain pure Dart; DTOs in `data/`; repositories return `Future<Either<Failure, T>>`.
- [x] Cubits use use cases. Cross-feature needs go through domain contracts:
  - profile and settings read the session through auth's `GetSignedInStudentUseCase` and the
    known-methods use case;
  - settings reads notifications through 008's permission use cases;
  - nothing imports another feature's `data/` or `presentation/`.
- [x] Still exactly two global blocs. `SocialSignInSession` is an app-lifetime in-memory holder (as
      008's store), not a bloc.
- [x] DI: `app/di/{profile,settings,contact}_dependencies.dart`; auth's file extended.

**API contract & networking**

- [x] Captures first (R1); fixture parsing tests are the first data-layer tasks.
- [x] Envelope and problem details through `core/network/`; constants in `api_endpoints.dart`
      (`contactUs` exists).
- [x] 401 on a signed-in screen follows 003. A guest's contact 401 is an outcome, not an expiry
      (R11).
- [x] Server text is read only to tell outcomes apart, never shown (R2, FR-061).

**Security & privacy**

- [x] The ID token is never stored and never logged, except by the dev-only action (R20).
- [x] `Redactor` gains `message`. Sensitive requests use `logBody: false`. Firebase errors are
      logged by code only (R19).
- [x] Provider names and emails stay in memory only (R3, R4).
- [x] The known-methods record survives sign-out, as §7 allows since v1.18 (R22).
- [x] Logout and deletion sign out of Firebase and Google, release the push address, and clear the
      per-user caches (R10, R18).
- [x] Firebase config per flavor. The dev change was made by Claude within Maro's OK; prod and Apple
      are Maro's (R24).

**UI & localization**

- [x] Frames linked (spec Design Sources). The 5 Claude-drawn frames are reviewed by Maro (§8
      v1.12).
- [x] Every data screen has loading, error, offline and the guest variant. The profile is offline
      readable.
- [x] Tokens and `core/widgets/`. New: a multi-line field and an initials avatar, both from §8's
      "no design yet" list, now covered by the contact and profile designs.
- [x] ARB EN + AR. Provider labels follow Google's and Apple's naming in each language (FR-002).
- [x] 48 × 48 targets; text scale 1.3; long names and emails ellipsize.

**Testing & delivery**

- [x] Tests per quickstart "Automated checks"; ≥ 80% domain/data/blocs.
- [x] One branch, Conventional Commits, one PR into `dev`. §15 → 🟡 at the end (Maro).

Re-check after Phase 1: **pass**. v1.18 was approved and applied on 2026-12-08 (R22); the other
exceptions are in Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/009-profile-settings-account/
├── spec.md
├── plan.md               # this file
├── research.md           # R0–R24
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── account-api.md          # social-login, social-link, create+idToken, remove-account, contact
│   ├── social-auth-service.md  # core/auth contract
│   └── ui-routes.md            # routes, in-flow guard, outcomes → screens
├── checklists/requirements.md
└── tasks.md              # /speckit-tasks
```

### Source Code (repository root)

```text
lib/
  core/
    auth/                                   # NEW (v1.18 §4)
      social_auth_service.dart              # contract, SocialProvider, SocialSignInResult, ProviderHints
      firebase_social_auth_service.dart     # firebase_auth + google_sign_in; codes only in logs
    config/app_contacts.dart                # NEW: WhatsApp/call points, support email, store ids (R12, R14)
    logging/redactor.dart                   # + exact key `message`
    storage/secure_storage_service*.dart    # + known_sign_in_methods (excluded from clearAll)
    widgets/
      app_text_field.dart                   # + minLines/maxLines/counter (contact message)
      app_initials_avatar.dart              # NEW (PR.1, FR-034)
      widgets.dart                          # exports
  features/
    auth/
      data/
        datasources/auth_remote_data_source.dart   # + socialLogin, socialLink, create(idToken), removeAccount
        datasources/auth_local_data_source.dart    # + hasPassword; known-methods record
        models/social_login_request_model.dart     # NEW
        models/social_login_response_model.dart    # NEW (PROVISIONAL)
        models/social_link_request_model.dart      # NEW
        models/remove_account_request_model.dart   # NEW
        models/create_account_request_model.dart   # password optional, + idToken
        models/login_response_model.dart           # + hasPassword
        repositories/social_auth_repository_impl.dart   # NEW (R2 outcome mapping)
        repositories/auth_repository_impl.dart     # signOut + SocialAuthService.signOut; deleteAccount (R10)
      domain/
        entities/student.dart                      # + hasPassword
        entities/social_outcomes.dart              # NEW: SocialLoginOutcome, CompleteAccountOutcome, LinkOutcome
        entities/sign_in_methods.dart              # NEW
        entities/delete_account.dart               # NEW: proof + outcome
        repositories/social_auth_repository.dart   # NEW
        repositories/known_sign_in_methods_repository.dart  # NEW
        usecases/social_sign_in_usecase.dart, complete_social_account_usecase.dart,
                 link_social_account_usecase.dart, connect_provider_usecase.dart,
                 delete_account_usecase.dart, get_sign_in_methods_usecase.dart   # NEW
      presentation/
        bloc/auth_state.dart                       # UnauthReason + accountDeleted
        bloc/social_sign_in_cubit.dart (+state)    # NEW
        bloc/complete_account_cubit.dart, link_account_cubit.dart, link_existing_cubit.dart  # NEW
        bloc/delete_account_cubit.dart             # NEW (uses SignInAttempts' wait)
        social_sign_in_session.dart                # NEW: PendingSocialSignIn holder (memory)
        pages/complete_account_page.dart, link_account_page.dart, link_existing_page.dart   # NEW
        pages/delete_account_page.dart, confirm_identity_page.dart   # NEW (AD.*)
        pages/welcome_page.dart, sign_in_page.dart, sign_up_page.dart   # + provider buttons (A.1/A.3/A.5)
        pages/profile_sign_out_page.dart           # REMOVED (replaced by features/profile)
        widgets/social_buttons.dart, social_error_banner.dart   # NEW
    profile/                                  # NEW
      domain/usecases/…                       # read session + methods (through auth's contracts)
      presentation/pages/profile_page.dart    # PR.1 (tab root, signed in) + settings sections
      presentation/pages/profile_details_page.dart      # PR.3
      presentation/pages/connected_accounts_page.dart   # ST.4–ST.10
      presentation/bloc/profile_cubit.dart, connected_accounts_cubit.dart
      presentation/widgets/…                  # card, method chips, account rows
    settings/                                 # NEW
      domain/usecases/get_app_version_usecase.dart, open_contact_point_usecase.dart, …
      data/…                                  # PackageInfo + url_launcher adapters
      presentation/bloc/settings_cubit.dart   # language, notifications status, version, rate visibility
      presentation/widgets/settings_sections.dart, reach_us_sheet.dart, …
    contact/                                  # NEW
      data/datasources/contact_remote_data_source.dart, models/contact_request_model.dart,
           repositories/contact_repository_impl.dart
      domain/…                                # ContactOutcome {sent, needsAccount}
      presentation/bloc/contact_cubit.dart, inputs (ContactName, ContactMessage)
      presentation/pages/contact_page.dart    # CT.1–CT.9
    notifications/
      data/models/notification_model.dart     # + contentType, value (PROVISIONAL, R16)
      domain/entities/app_notification.dart   # + target
      data/…/push_message_mapper.dart         # + contentType/value
  app/
    di/auth_dependencies.dart                 # + SocialAuthService, SocialSignInSession, new use cases/cubits
    di/profile_dependencies.dart, settings_dependencies.dart, contact_dependencies.dart   # NEW
    router/app_routes.dart                    # + profileDetails, connectedAccounts, deleteAccount(+confirm),
                                              #   contact, completeAccount, linkAccount, linkExisting
    router/route_access.dart                  # /contact guest-allowed; in-flow paths public
    router/auth_routes.dart, account_routes.dart, profile_routes.dart (NEW)
    router/auth_guard.dart                    # in-flow guard; accountDeleted → Welcome + AD.8
    router/tab_root_page.dart                 # Profile tab → features/profile (signed in) / ST.2 (guest)
    router/guest_profile_page.dart            # REPLACED by the guest variant of ST.2
    push_tap_router.dart                      # application-status target (R16)
    dev/dev_tools_page.dart, dev/firebase_token_page.dart (NEW), router/dev_routes.dart (DevServices + social)
  l10n/app_en.arb, app_ar.arb
android/app/src/main/AndroidManifest.xml     # <queries> tel, mailto
android/app/src/{dev,prod}/google-services.json   # new files after R24
ios/Runner/Info.plist                        # REVERSED_CLIENT_ID scheme via build setting
ios/Runner/Runner.entitlements               # com.apple.developer.applesignin
ios/Flutter/*.xcconfig / per-flavor config  # GOOGLE_REVERSED_CLIENT_ID per configuration
test/
  fixtures/api/{social,account,contact}/ (+ auth/login_has_password_200.json)
  core/auth/…, features/{auth,profile,settings,contact}/…, app/router/…
  privacy_test.dart                          # + new requests
  goldens/{auth_social,profile,settings,contact,account_deletion}/
docs/design/{auth,settings,account-deletion,contact}/   # A.23, ST.9, ST.10, AD.5b, CT.9 frames (R21)
```

**Structure Decision**:

- Profile, settings and contact are separate features (as the brief asks), each with its own DI
  file.
- Deletion and every provider flow stay in `auth`, because they change the session. `profile`
  only reads it.
- The Profile tab page composes settings sections from `features/settings` through the app layer
  (`tab_root_page.dart`), so the two features don't import each other's presentation.

## As built (T081, 2026-12-10)

The source tree above is the plan. Where the build differs, the reason is a row in
`decisions-for-maro.md` (Phase 15, P15-*). In short:

- **Router and DI**: `SettingsCubit` is built by hand in `app/router/settings_cubit_factory.dart`,
  not registered in get_it, because it follows the global `LocaleCubit`; its use cases are in
  `settings_dependencies.dart` (P8-5, P13-6). The tab pages are composed in
  `app/router/profile_tab_page.dart` and `guest_profile_tab_page.dart` (P6-9, P9-3). Routes live in
  `profile_routes.dart` and `social_flow_routes.dart`; the "coming soon" `RoutePlaceholderPage`
  was removed when its last story landed (T075).
- **Auth data**: `SessionWriter` (with `readCurrent()`, P12-6), `SignInPushAddress`,
  `auth_repository_delete.dart` and `known_sign_in_methods_repository_impl.dart` are new files the
  plan folded into `auth_repository_impl.dart`; `RecoveryEmailHandoff` carries the email to 004's
  reset (P5-11).
- **Contact**: the typed text survives a sign-in through `ContactDraftStore` (P10-4); the reach-us
  use case answers with an outcome, not `Either` (P11-1).
- **Notifications**: `NotificationTarget` (sealed) and `PushTapIntent` carry the status target
  (P14-1); `NotificationsPage` takes `onOpenApplication` (P14-2).
- **Core**: `AppButton.destructive`, `busyLabel` and `AppProviderButton.compact` were added
  (P7-5, P12-9); `AppOptionCardSheet` (ST.3) replaced G.8 for the language (P8-1).
- **Removed in T075**: the ARB keys `profileComingSoon`, `profileSignedInAs`, `settingsTitle`,
  `contactCounter` and `contactSending`, and `RoutePlaceholderPage` (P15-1).

## Complexity Tracking

| Exception | Why needed | Approved |
| --- | --- | --- |
| **`firebase_auth ^7.0.1`, `google_sign_in ^7.2.0`, `package_info_plus ^9.0.1`** | Provider ID tokens, Google's native chooser, Apple's sheet and withdrawal; the app version (R5) | Maro, 2026-12-08 (plan): "Approve all three" |
| **`core/auth/`**, a new `core/` folder §4 doesn't list | The provider contract is used by auth, profile (Connect) and deletion; it holds no feature logic | Maro chose it (plan); §4 in v1.18, approved and applied (Maro, 2026-12-08 ("Approve all open items")) |
| **Known-methods record survives sign-out** (§7 says logout clears secure storage) | Clarify: "Remember per account" (FR-038) | Maro (clarify); §7 exception in v1.18, approved and applied (Maro, 2026-12-08 ("Approve all open items")) |
| **Dev Firebase changes by Claude** (debug SHA-1/SHA-256 added; enabling Google failed → Maro's console step) | Captures and device checks need Google sign-in on dev | Maro, 2026-12-08: "Claude, dev only (specify wins)"; prod and Apple: Maro (R24) |
| **Dev-only Dev tools action logs the Firebase ID token (debug)** | The only way to get a real token for captures (R20) | Maro, 2026-12-08: "Debug log, as briefed" |
| **Frames drawn by Claude**: A.23, ST.9, ST.10, AD.5b, CT.9 | No Claude Design export covers them (R21) | §8 v1.12; Maro reviews before release |
| **New shared components**: multi-line field (`AppTextField` gains lines and a counter) and `AppInitialsAvatar` | CT.1 and PR.1; both on §8's "no design yet" list, now covered by the contact and profile designs | §8 (first spec that needs them) |
| **`Redactor` masks `message`** | Brief: "Redactor covers … message". Side effect: server envelope messages are masked in debug logs too | Brief; side effect approved: Maro, 2026-12-08 ("Approve all open items") |
| **008's notification item and push payload read `contentType` and `value`** (008 left them unread on purpose) | FR-059: a status notification opens its application | Spec (clarify); PROVISIONAL (R16) |
| **Sign-out keeps 003's routing (Sign in), not the brief's "go to welcome"**; deletion → Welcome | Brief vs 003 | Maro, 2026-12-08: "Keep 003: Sign in" |
| **Notifications row opens settings through 008's `PushRepository.openSettings()`** (which wraps `AppSettingsOpener`; a settings use case sits between, P13-2), not `url_launcher` | 008 already opens the per-app notification settings on both platforms (R13) | Lead's decision; approved: Maro, 2026-12-08 ("Approve all open items") |
| **Deletion sends no `Auth/logout`** | The account is gone; the push address is released by 008's cancel (R10) | Lead's decision; approved: Maro, 2026-12-08 ("Approve all open items") |
| **Wrong-password waits share existing counters**: Link account and A.23 share sign-in's; Connect and deletion share change-password's | The clarify answer applies 003's wait to all four; keeping in-session checks apart follows 004 | Lead's decision; approved: Maro, 2026-12-08 ("Approve all open items") |
| **Kotlin Gradle plugin 2.1.0 → 2.3.21**, with `jvmTarget` moved to `kotlin { compilerOptions }` (T002) | `firebase_auth`'s Android SDK (firebase-auth 25.0.0) is compiled with Kotlin 2.4 metadata; Kotlin 2.1 can't read it, so the dev APK didn't build | A consequence of the approved package; approved: Maro, 2026-12-08 (Phase 2 questions) |
| **60 s receive timeout on `Auth/create`, `Auth/login`, `Auth/social-login` and `Auth/social-link`** (§5 default is 30 s) | Dev's create and login twice took over 30 s: the account was created but the app said "taking too long", and a retry is refused as already registered. §5 lets a named endpoint wait longer when approved (as 004 did for `forgot-password`, 90 s). Other endpoints keep 30 s | Maro, 2026-12-12 |
| **Patched copy of `firebase_auth` 7.0.1** (`third_party/firebase_auth/`, through `dependency_overrides`) with one iOS line removed | Its `extension FLTFirebaseAuthPlugin: FlutterSceneLifeCycleDelegate {}` needs Flutter 3.38; on the pinned 3.35.5 the iOS build fails (PR #10's CI). 6.3.0–7.0.1 all have it, 7.1.0 needs Flutter 3.44. Remove when the pin reaches 3.38 (`APPLY_UNI_PATCH.md`) | Maro, 2026-12-12: "Patched copy" |
| **Final status 🟡, not the brief's ✅** | Definition of done needs iOS, Apple and prod | Maro, 2026-12-08 |

No other violations.

## PROVISIONAL items and release blockers

Reconciled with `grep -rn PROVISIONAL lib test` on 2026-12-10 (T080). The G1-G9 replies were
captured on dev on 2026-12-09 (T011, `test/fixtures/api/social/`), so those rows are no longer
provisional. What is still PROVISIONAL is below.

| Item | Where in code | Why still open | Handling |
| --- | --- | --- | --- |
| **`social-link` with a session (Connect)**: the 200's body and the "already linked to this account" reply with a bearer (P12-1) | `social_auth_repository.dart`, `social_auth_repository_impl.dart` (R2) | The "linked to another user" 400 is captured (2026-12-10, T089, `social_link_linked_elsewhere_400.json`) and the 200 was seen on the device (ST.6), not saved; "already this account's" with a bearer is not seen | Tests pin the mapping; backend to confirm (backend-note.md item 2); **not a release blocker** (Maro, 2026-12-12) |
| **"Students only" refusal** | `social_auth_repository_impl.dart` (R1) | No staff Gmail; the text comes from the backend guide | Backend to confirm (R23); **blocks release** |
| **Everything Apple** (sign-in, hints, Hide My Email, authorization withdrawal, AD.5b) | `firebase_social_auth_service.dart`, `delete_account.dart` | No Apple Developer setup or iPhone (R7, R24) | Built and unit-tested against the fake; iOS run before release; **blocks release** |
| **FR-059 status notifications** (`contentType` 3, `value` = application id) | `notification_target.dart`, `push_tap_intent.dart`, `push_message.dart`, `notification_model.dart`, `push_tap_router.dart` (R16) | Only a dev check with a gcloud-sent push (P14-7); the server's own status notification was not seen | Backend to confirm (backend-note.md, R23); **blocks release** |
| **Google `serverClientId`** | `firebase_social_auth_service.dart` (R6) | Not passed on purpose; the plugin reads the flavor's config. Works on dev (Android); prod config not downloaded | Maro's prod console step (R24); confirm on prod; **blocks release** |
| **iOS URL scheme of prod** | `ios/Flutter/*-prod.xcconfig`, `Release.xcconfig` (R6) | `GOOGLE_REVERSED_CLIENT_ID` holds a placeholder until the prod Google OAuth client exists (dev has the real one) | Replace with the real value from the prod plist; **blocks release** |
| **Guest contact** | `ContactCubit` fallback | The server answers 401 to guests (R1 #4) | CT.9 fallback ships; not a blocker |
| **Prod**: Google enabled, Play signing fingerprints, prod configs; captures on prod | none | R24 | Maro; capture on prod with his approval; **blocks release** |
| **iOS**: URL scheme, entitlement, all QS on iOS | none | No Mac on Linux | **Blocks release** (as 001-008) |

Closed on 2026-12-12: the `remove-account` wrong-account reply was captured (P7-2,
`remove_account_wrong_account_400.json`), and Maro ruled that Connect's two unseen replies don't
block release (P12-1; they stay PROVISIONAL in the code and in backend-note.md item 2).

### Release blockers (PROVISIONAL), for the PR

1. 009's own: "students only" refusal; Apple (all of it); FR-059's status notification contract;
   prod Firebase/Google setup (`serverClientId`, prod URL scheme); iOS run.
2. Carried from earlier specs (still PROVISIONAL in the code, not changed by 009):
   - 008: notifications list reply and push payload shape (R2, R3, R4, R11), see
     `specs/008-notifications/backend-note.md`;
   - 007: applications and documents replies on prod (`Documents/*` captured on dev only);
   - 006: Wishlist `null`-programme item (dropped by the repository) and `Application/mine` on prod;
   - 003: the `api_response_parser` envelope guess (FR-015).

Every PROVISIONAL DTO and fixture carries a `PROVISIONAL` comment and is listed in the PR.
