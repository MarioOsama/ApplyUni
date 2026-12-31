# CLAUDE.md — Apply Uni Mobile App

This file is the constitution of the Apply Uni Flutter app. Every spec, plan, task and line of code
must comply with it. When this file and a spec disagree, this file wins until it is amended.
Amendments are made only by Maro (or with his explicit approval) and are recorded in the
changelog at the bottom.

> spec-kit keeps its own constitution at `.specify/memory/constitution.md`. That file must be
> generated **from** this one (see `/speckit.constitution` prompt in `docs/prompts/`) and kept in
> sync. If they ever differ, CLAUDE.md is the source of truth.

---

## 1. Product

**Apply Uni** is a mobile app (Android + iOS) for Abeer Education that lets students discover
universities, apply to programs, upload their own documents, and see the applications they sent.

V1 is for **students only**. Registration always sends `userType: 2` (student). Agent users
(`userType: 1`) and their features (referrals, points, withdrawals) are not supported in V1.

- Backend: existing .NET REST API (`Abeer System API v1`) — we do **not** own or change it.
- Swagger: https://system.abeereducation.com/swagger/index.html
  (OpenAPI JSON: `/swagger/v1/swagger.json`)
- Stores: Google Play and Apple App Store.
- Repo: https://github.com/MarioOsama/ApplyUni

### V1 scope

In: email/password auth, student registration, password recovery (OTP), university discovery,
saving programmes to a Saved list (favourites, stored on the student's account through the
`Wishlist` endpoints; spec 006), comparing programmes side by side, guest browsing (Explore without
an account; account-only areas ask the student to sign in or register), applying for one programme
at several universities in one application (`Application/apply`), my applications
(`Application/mine`, `Application/{id}`; no status in V1), uploading the student's own documents
(`Documents/upload` with a type, Passport or Attachment; list with `Documents/mine`; delete with
the endpoint the backend is adding), notifications (in-app list + push via FCM),
profile/settings, contact us, account deletion, Google sign-in (Android and iPhone) and Apple
sign-in (iPhone) through Firebase, linking them to a password account, and seeing an account's
sign-in methods (spec 009), EN/AR localization.

Out (V2+): Facebook sign-in, Apple sign-in on Android, agent user type and its features (referrals,
points, withdrawals), dark mode, anything that uses back-office/admin endpoints.

### Endpoints never used by the V1 app

- Back-office: `/api/User/*`, `Data/create`, `Data/get-all`, `Data/set-status`,
  `Data/change-user`, `Data/change-event`, `Data/delete`, `Data/status/{id}`,
  `/api/Dropdowns/Users|EmployeesUsers|Roles|Offices|Events|Platforms`.
- Agent-only (V2): `/api/Referral/*`, `/api/Withdraw/*`,
  `/api/Dropdowns/ReferralStatuses|PaymentMethods|WithdrawStatuses`.

If a spec seems to need any endpoint above, stop and ask.

---

## 2. Workflow: spec-driven development (GitHub spec-kit)

1. No feature code without an approved spec in `specs/NNN-feature-name/`.
2. Order per feature: `/speckit.specify` → `/speckit.clarify` → `/speckit.plan` →
   `/speckit.tasks` → `/speckit.analyze` → `/speckit.implement`.
3. `spec.md` describes **what and why** (user stories, acceptance criteria, edge cases). No
   packages, classes or file paths in it. `plan.md` holds the **how**.
4. Anything unknown is written as `[NEEDS CLARIFICATION: …]` — never guessed. API behaviour that
   Swagger does not document (response bodies, error shapes, enum meanings) is always unknown
   until confirmed with a real response.
5. One spec = one branch (`NNN-feature-name`, created by spec-kit) = one PR into `dev`. `main`
   only receives releases merged from `dev`.
6. Specs follow the roadmap order in §15 unless Maro says otherwise.
7. Implement tasks in order; check them off in `tasks.md` as they finish. If reality diverges from
   the plan, update the plan first, then the code.

---

## 3. Tech stack (pinned)

| Item                 | Version / choice                                                                          |
| -------------------- | ----------------------------------------------------------------------------------------- |
| Flutter              | **3.35.5** (pinned via FVM — `.fvmrc`; a global Flutter at exactly this version is allowed) |
| Dart                 | **3.9.2**                                                                                 |
| State management     | `flutter_bloc` (+ `equatable`)                                                            |
| DI                   | `get_it`                                                                                  |
| Networking           | `dio`                                                                                     |
| Routing              | `go_router`                                                                               |
| Models / codegen     | `freezed` + `freezed_annotation`, `json_serializable` + `json_annotation`, `build_runner` |
| Functional errors    | `fpdart` (`Either<Failure, T>`)                                                           |
| Forms                | `formz`                                                                                   |
| Storage              | `flutter_secure_storage` (secrets), `shared_preferences` (non-sensitive prefs)            |
| i18n                 | `flutter_localizations`, `intl`, gen-l10n (ARB)                                           |
| UI helpers           | `flutter_screenutil`, `shimmer`, `dotted_border` (upload drop zones)                      |
| Files                | `image_picker` (camera/gallery), `file_picker` (PDF/images), `path_provider` (temp files) |
| Push / notifications | `firebase_core`, `firebase_messaging`, `flutter_local_notifications`                      |
| Monitoring           | `sentry_flutter`, `logger`                                                                |
| Connectivity         | `connectivity_plus`                                                                       |
| Dev / test           | `bloc_test`, `mocktail`, `very_good_analysis`, `integration_test` (SDK; store screenshots) |
| UI/UX source         | Claude Design, frames at **402 × 874 pt** (exports in `docs/design/`)                     |

`firebase_auth` and `google_sign_in` come with spec 009 (pre-approved by Maro, 2026-12-07; Apple
sign-in goes through `firebase_auth`, so no `sign_in_with_apple`), and `package_info_plus` is a direct
dependency for the app version (spec 009). `postgrest`, `dartz` and `pdf` were removed.

Packages are added to `pubspec.yaml` by the spec that first uses them, not up front.

**Release tooling** (not app packages, approved for spec 010): fastlane (pinned by `Gemfile.lock`,
Ruby via CI) and `sentry_dart_plugin` (activated in the release workflow only). Changing them
follows the dependency policy.

### Dependency policy

- The approved list is what is in `pubspec.yaml`. **Adding, removing, or swapping any package
  requires Maro's explicit approval first.** Propose it in the plan with: what it is for, why the
  current set can't do it, and its maintenance status.
- Use the latest versions compatible with Dart 3.9.2 / Flutter 3.35.5; pin with caret ranges and
  commit `pubspec.lock`.
- Never add a package just to save a few lines of code.

---

## 4. Architecture

Clean Architecture, **feature-first**. Dependencies point inward only:
`presentation → domain ← data`.

```
lib/
  main_dev.dart, main_prod.dart     # flavor entry points → app/bootstrap.dart
  app/
    app.dart                        # MaterialApp.router, theme, l10n, ScreenUtilInit
    bootstrap.dart                  # Sentry, DI, error zones, logger
    di/                             # injection.dart (get_it setup) + one <feature>_dependencies.dart
                                    # per feature with its registerXDependencies fn
    router/                         # routes, guards, route names, tab shell, tab placeholders
    dev/                            # dev-flavor-only tools (component gallery, dev tools);
                                    # imported only by main_dev.dart, never compiled into prod
  core/
    auth/                           # Google/Apple sign-in contract + Firebase implementation (spec 009)
    config/                         # Env (base URL, Sentry DSN, flavor)
    network/                        # ApiClient, endpoints, interceptors, response parsing
    error/                          # Exceptions, Failures, mappers
    storage/                        # SecureStorageService, PreferencesService
    theme/                          # tokens: colors, typography, spacing, radii, shadows
    widgets/                        # shared design-system components
    usecase/                        # UseCase<Type, Params> base
    l10n/                           # LocaleCubit + locale use cases (app language)
    logging/ connectivity/ utils/ extensions/
  features/<feature>/
    data/
      datasources/                  # remote (and local cache when needed)
      models/                       # DTOs: freezed + json_serializable, toEntity()
      repositories/                 # *RepositoryImpl
    domain/
      entities/                     # pure Dart, Equatable
      repositories/                 # abstract contracts
      usecases/                     # one public call()
    presentation/
      bloc/                         # *_bloc.dart / *_cubit.dart, events, states
      pages/                        # route-level screens
      widgets/                      # feature-private widgets
  l10n/                             # app_en.arb, app_ar.arb
test/                               # mirrors lib/
  fixtures/api/                     # real captured API responses (JSON)
```

### Layer rules

- **domain** imports nothing from Flutter, `dio`, `json_*`, or `data/`. Pure Dart.
- **data** never leaks DTOs upward: repositories return entities.
- Repositories return `Future<Either<Failure, T>>`. They never throw.
- Datasources throw typed exceptions (`ServerException`, `NetworkException`, …); repositories
  catch and map them to `Failure`s.
- Blocs/Cubits depend on **use cases**, never on datasources or `dio`.
- Widgets never call `getIt` directly, except to create the bloc in the route/page builder.
- Features don't import each other's `data/` or `presentation/`. Shared needs go to `core/` or
  are exposed through a domain contract.

### State management

- **Cubit** for simple screen state; **Bloc** for event-driven flows (auth session, multi-step
  apply flow, paginated/searchable lists with debounce).
- States are `freezed` sealed classes (e.g. `initial / loading / success / failure`), or a single
  `freezed` state with a `FormzSubmissionStatus` for forms.
- Form inputs are `FormzInput` subclasses with validation in the domain or presentation layer —
  never inline in widgets.
- Exactly two global blocs, provided above the router: `AuthBloc` (session) and `LocaleCubit`
  (app language, which must sit above `MaterialApp`). Everything else is scoped to its route.

### DI (get_it)

- Each feature has a `registerXDependencies(GetIt sl)` in `app/di/<feature>_dependencies.dart`
  (e.g. `app/di/auth_dependencies.dart`), called from `app/di/injection.dart`. The app layer is
  the composition root: features never register themselves.
- Datasources, repositories, use cases → `registerLazySingleton`. Blocs/Cubits → `registerFactory`.

---

## 5. Networking & API contract

- Base URL comes from `Env` (per flavor, via `--dart-define-from-file`). Never hardcode it.
- All endpoints are constants in `core/network/api_endpoints.dart`.
- Auth: `Authorization: Bearer <jwt>` on every request except the public auth endpoints
  (login, create, forgot-password, verify-otp, reset-password).
- There is **no refresh-token endpoint**. On `401`: clear the session and route to login with a
  "session expired" message. No silent retry loops.
- `POST /api/Auth/login` accepts `deviceToken`: send the FCM token when one is available.
- Google/Apple sign-in sends a Firebase ID token to `Auth/social-login`, `Auth/social-link`,
  `Auth/create` (`idToken`) or `Auth/remove-account`. The app asks the provider for a fresh token
  right before each request (deletion: under 5 minutes). The token is never stored, and never
  logged except by the dev-only Dev tools action at debug level.
- Swagger documents request bodies but **not response bodies or error shapes**. Therefore:
  - Every DTO must be written from a real captured response saved in
    `test/fixtures/api/<feature>/<endpoint>.json`, with a parsing test.
  - When a spec starts, the first data-layer task is **"capture fixtures"**: Maro supplies
    responses, or they are captured from the dev environment with a test account. If no real
    response is available yet, build domain + presentation against fakes, mark the DTO and its
    fixture `PROVISIONAL` with a TODO, and list it in the PR as a blocker for release. Never ship
    a provisional DTO to the stores.
  - Response-envelope handling (if the API wraps data in `{ data, message, success }` or similar)
    lives in one place: `core/network/`.
  - Integer enums (`UserType`, `ClientStatus 1–22`, `RequestStatus`, `PaymentMethod`, …) are
    mapped to Dart enums only once their meanings are confirmed. Unknown values map to an
    `unknown` case — never crash.
- Timeouts: connect 15s, receive 30s; uploads use a longer send timeout. A named endpoint may
  use a longer receive timeout when its spec's plan records why (Complexity Tracking) and Maro
  approves it.
- Interceptors: auth header, logging (debug only, redacted, never logs multipart bodies), error
  mapping, connectivity check.
- Document uploads (`POST /api/Documents/upload`, multipart: `Type`, `File`): allowed types
  **PDF, JPG, PNG**; max size **15 MB** per file. Every photo or image (camera or library) is
  reduced on the device to under **5 MB** while staying readable; PDFs are sent as they are.
  Validate type (by content, not only extension) and size on the device before sending; show
  progress; support cancel and retry. The student's documents are listed with
  `GET Documents/mine` and removed with the student delete endpoint the backend is adding
  (confirm before deleting; its name and replies are confirmed by capture).

---

## 6. Errors, logging, monitoring

- `Failure` types: `NetworkFailure`, `TimeoutFailure`, `UnauthorizedFailure`,
  `ServerFailure(statusCode, message)`, `ValidationFailure(fieldErrors)`, `CacheFailure`,
  `UnknownFailure`.
- UI maps each `Failure` to a **localized** message. Raw server/exception text is never shown to
  users unless we've confirmed the server message is user-facing and localized.
- `logger` is wrapped in `AppLogger`. Release builds log `warning` and above only. `print` and
  `debugPrint` are banned.
- Sentry: initialized in `bootstrap.dart`, DSN from `Env`, enabled for prod only (V1 has no
  staging environment).
  `sendDefaultPii = false`. Scrub `Authorization` headers, passwords, OTPs, emails, phone
  numbers, FCM tokens, file names and file contents in `beforeSend`.
- Crash reports carry no install id and no location; automatic session tracking is off (spec 010).
- Uncaught errors: `FlutterError.onError` + `PlatformDispatcher.instance.onError` → Sentry.

---

## 7. Security & privacy

- JWT and any user identifiers live **only** in `flutter_secure_storage`. `shared_preferences`
  holds non-sensitive prefs only (locale, onboarding seen, theme).
- Names, phone numbers, emails, application details and uploaded documents (passports,
  certificates, transcripts) are personal data: never log them or send them to Sentry.
- Documents are read from the picker, uploaded, and not kept: any temp copy (compression,
  conversion) is deleted after upload or cancel. No document caching in V1.
- Logout clears secure storage, in-memory session, and per-user caches, except the record of each account's
  known sign-in methods (a hashed user id → provider ids; no name, email or token; spec 009), which
  sign-out keeps and account deletion removes.
- No secrets in the repo. `env/*.json` with real values is gitignored; commit `env/example.json`.
- Request only the permissions a spec needs (V1: notifications, camera, photo library).
  Request them at the moment of use, not on launch. Permission prompts and `Info.plist`
  strings must explain _why_.
- Firebase config files (`google-services.json`, `GoogleService-Info.plist`) are per flavor.
- Firebase Auth is used only to obtain provider ID tokens: the app signs out of Firebase and
  Google after each flow, at sign-out and at deletion, withdraws Apple's authorization when an
  Apple-linked account is deleted, and deletes the Firebase user when an account is deleted after a
  Google or Apple confirmation. Provider names and emails are never stored. Each flavor uses its
  own Firebase project.

---

## 8. UI / UX

- Source of truth: **Claude Design** exports in `docs/design/` (one folder per feature). Each
  spec links the screens it implements. If a screen has no design, ask before inventing one.
- All colors, text styles, spacing, radii and shadows come from `core/theme/` tokens. **No hardcoded
  colors, font sizes or magic numbers in widgets.**
- `flutter_screenutil` design size: **402 × 874** (the Claude Design frame). Scaling happens only
  inside `core/theme/` tokens; widgets never call `.w/.h/.r/.sp`. Text uses `.sp` floored at the
  design size, dimensions `.w`, radii `.r`; `.h` is not used. The 48 × 48 minimum tap target is
  unscaled.
- iPad: the iOS app also runs on iPad, because the live App Store app supports it. It uses the phone
  layout, portrait only and full screen; there are no tablet layouts in V1. On screens wider than a
  phone, the app shell lays the content out in a centred column about 600 pt wide (a `core/theme/`
  token), and scaling is measured from that column, so iPhones are unchanged.
- Reuse `core/widgets/` components (`widgets.dart`): buttons and icon buttons, chips and status
  chips, text and phone fields, banners, list rows and list cards, cards and university cards,
  field, stat and progress tiles, the tracker timeline, notification rows, empty/error/offline
  states, shimmer skeletons, the app bar (root, large, back, modal, hero), the tab bar, the action
  bar and the page scaffolds. Add a new shared component instead of duplicating one. Components with
  no design yet (password field, snackbar, search field, segment control, dropdown and picker,
  multi-line field, radio and switch rows, confirmation dialog, avatar header) are added by the
  first spec that needs them, once Claude Design covers them or Maro approves a frame drawn
  from the design tokens (recorded in that spec's plan and reviewed by him). The upload tile with `dotted_border`
  and the file row come with spec 007.
- Every data screen handles: **loading (shimmer)**, **empty**, **error with retry**, and
  **offline**.
- Accessibility: min tap target 48×48, semantic labels on icons/images, supports text scale up to
  1.3 without overflow, sufficient contrast.
- Light theme only in V1. No dark mode: force `ThemeMode.light`.

---

## 9. Localization (EN + AR, RTL)

- Languages: English (**default**) and Arabic. On first launch the app uses Arabic only if the
  device language is Arabic; otherwise English. The user can switch in settings; the choice is
  persisted.
- No hardcoded user-facing strings — everything through ARB + `context.l10n`.
- RTL-safe layouts only: `EdgeInsetsDirectional`, `AlignmentDirectional`,
  `start/end` (never `left/right`), directional icons mirrored.
- Dates, numbers and currency through `intl` with the active locale.

---

## 10. Testing

- Unit tests: use cases, repositories (success + each failure mapping), blocs (`bloc_test`),
  `FormzInput` validators.
- DTO parsing tests against every fixture in `test/fixtures/api/`.
- Widget tests for each page's loading / success / empty / error states and form validation.
- Mocks with `mocktail`. No real network in tests.
- Targets: domain + data ≥ 80% coverage, presentation logic (blocs) ≥ 80%.

---

## 11. Code style

- Lints: `very_good_analysis`. Zero analyzer warnings.
- `dart format` on every file. Prefer `const`. No `!` without a comment justifying it.
- Files: `snake_case.dart`; suffixes `_page`, `_view`, `_bloc`, `_cubit`, `_state`, `_event`,
  `_model` (DTO), `_entity` is optional (entities use plain names), `_repository`,
  `_repository_impl`, `_remote_data_source`, `_usecase`.
- One public widget per file; keep files under ~300 lines — split widgets out.
- Generated files (`*.g.dart`, `*.freezed.dart`) are committed.
- Comments explain _why_, not _what_. Public APIs in `core/` get doc comments.

---

## 12. Git

- Branch per spec: `NNN-feature-name`, merged into `dev` by PR. Never commit to `dev` or `main`
  directly; `main` changes only by merging `dev` for a release.
- Conventional Commits: `feat(auth): …`, `fix(apply): …`, `chore(deps): …`, `test(…)`, `docs(…)`.
- Small commits that each build and pass tests.
- PR description: spec link, what changed, screenshots (EN + AR) for UI, test notes.

---

## 13. Commands

`.fvmrc` is the version pin, and CI always reads it. Locally, use `fvm flutter …` / `fvm dart …`,
or plain `flutter …` / `dart …` if your global Flutter is exactly the `.fvmrc` version
(`flutter --version` to check).

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
fvm flutter analyze
fvm flutter test --coverage
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
# The two prod store builds below need the release signing keys (prod refuses the debug key).
fvm flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
fvm flutter build ipa       --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Releases: push a `vX.Y.Z` tag on a commit with a green CI run → signed builds to TestFlight and a
Play draft; `vX.Y.Z-review` also submits both for review. `vX.Y.Z-testflight` uploads only the iOS
build, with the App Store texts and screenshots, to TestFlight: no review information, never
submitted. `vX.Y.Z-play` builds and uploads only the Android app (Play internal draft with the Play
listing) and `vX.Y.Z-play-review` also submits it for review; neither builds iOS or sends anything to
App Store Connect.

---

## 14. Definition of done (per spec)

- [ ] All acceptance criteria in `spec.md` pass on a real Android and iOS device/simulator.
- [ ] EN and AR (RTL) both checked; no overflow at text scale 1.3.
- [ ] Loading / empty / error / offline states implemented.
- [ ] `flutter analyze` clean, all tests green, coverage targets met.
- [ ] No hardcoded strings, colors, sizes, URLs or secrets.
- [ ] API fixtures captured for every new endpoint used.
- [ ] `tasks.md` fully checked; roadmap status in §15 updated.

### Always ask Maro before

- Adding/removing/swapping a dependency.
- Assuming any undocumented API behaviour (response shape, enum meaning, error format).
- Using an endpoint not listed for the current spec, or any back-office endpoint.
- Changing architecture, folder structure, or this file.
- Touching signing, bundle IDs, store configuration, or Firebase projects.

---

## 15. V1 spec roadmap

| #   | Spec                                                       | Main endpoints                                                                     | Status |
| --- | ---------------------------------------------------------- | ---------------------------------------------------------------------------------- | ------ |
| 001 | Project foundation                                         | —                                                                                  | 🟡     |
| 002 | Design system & app shell                                  | —                                                                                  | 🟡     |
| 003 | Auth & session (login, student register, guest, logout)    | `Auth/login`, `Auth/create`, `Auth/logout`                                         | 🟡     |
| 004 | Password recovery & change password                        | `Auth/forgot-password`, `verify-otp`, `reset-password`, `change-password`          | 🟡     |
| 005 | University & programme discovery                           | `Universities`, `departments`, `degrees`, `programs`                               | 🟡     |
| 006 | Multi-select apply, favourite programmes & compare         | `Application/apply`, `Application/mine` (read only: duplicate warning), `Wishlist` (list, add, remove), `Dropdowns/Countries`; reuses 005's `programs` (with `q`), `programs/{id}`, `Universities` | 🟡     |
| 007 | My applications and my documents (upload, list, preview, delete) | `Application/mine`, `Application/{id}`, `Documents/upload`, `Documents/mine`, `DELETE Documents/{id}`, `Documents/file/{id}` (download); reuses 005's `Universities`, `programs/{id}` | 🟡     |
| 008 | Notifications (in-app list + FCM push)                     | `Notifications/GetNotifications`, `ReadNotification`, `Auth/login` (`deviceToken`), `Auth/logout` (body: the push address) | 🟡     |
| 009 | Profile, settings, contact us, account deletion & Google/Apple sign-in | `Auth/social-login`, `Auth/social-link`, `Auth/create` (+ `idToken`), `Auth/remove-account`, `ContactUs/PostContactUs`, `Application/{id}` (open a status notification) | 🟡     |
| 010 | Release readiness (stores)                                 | re-checks on prod the endpoints of 003–009 (no new ones)                           | ⬜     |

Status: ⬜ not started · 🟡 implemented, in review or waiting on an open check · ✅ done (Definition of
done met). 001 waits on its iOS simulator run (T075). 002 waits on Maro's gallery sign-off and
the real-device checks (T102, T103). 003 waits on its device checks (T076; no iOS simulator
on Windows) and Maro's design review of A.10–A.13 (T077).
004 waits on its iOS simulator run (T051; no iOS simulator on Windows or Linux) and Maro's
stopwatch timing of a real password change (SC-006).
005 waits on Maro's review of the Claude-drawn frames, the strings and the plan-time decisions
(T075) and its iOS simulator run (T076; no iOS simulator on Linux).
006 waits on its iOS simulator run (T084; the Android checks passed on 2026-11-12 and
2026-11-22; no iOS simulator on Linux) and the release blocker below; Maro reviewed its frames
and strings on 2026-11-23 (T085).
007 waits on its iOS simulator run (QS 5, QS 7's iOS lines and the screen-privacy Swift code; no iOS
simulator on Linux) and the release blockers below. The Android checks passed from 2026-11-25 to
2026-11-27, and again on 2026-11-30 with up to 10 attachments and the real delete and download
(T096). Maro reviewed its frames and strings on 2026-11-27 (T072) and those added on 2026-11-29 on
2026-12-01 (T097).
008 waits on its iOS run (T064, with the APNs key), captures of mark-read and of a real backend push
(T059, T060), and the backend's answers on `createdAt`'s time zone and whether `Auth/logout` forgets
the push address. The Android checks passed on dev on 2026-12-14 (T063); Maro approved its frames,
strings and decisions on 2026-12-14 (T062).
009 waits on its iOS run (T090: QS16's Apple sign-in and the iOS lines; no iOS simulator on Linux),
Maro's prod Firebase and Apple Developer setup with captures on prod (T088), a real application-status
notification from the backend (T087), a native reader's check of the Arabic, and the release blockers
below. The Android checks passed on dev from 2026-12-09 to 2026-12-12 (T089); Maro approved its frames,
strings and decisions on 2026-12-12 (T085).

003's guest-mode blocker is cleared: prod answers `GET Universities` without a session since at
least 2026-11-13 (read-only check; it answered `401` on 2026-11-05).

005's prod catalogue blocker is cleared: prod serves `departments`, `degrees` and `programs`
(read-only check, 2026-11-13).

Blocker for 006's prod release: capturing the new application contract on prod (dev, 2026-11-21/22:
one application per send, listed by `Application/mine`; the request takes a department and one
programme per university; `countryCode` is accepted, from `Dropdowns/Countries`). Prod's `Wishlist`
exists (`401` without a session) but is untested with an account. The one-department-per-application
rule is final for V1 (Maro, 2026-11-22).

Blocker for 007's prod release: prod must serve the documents endpoints (`Documents/upload`,
`Documents/mine`, `DELETE Documents/{id}` and `Documents/file/{id}`; dev only on 2026-11-29),
captured there. No switch hides My documents (Maro, 2026-11-25). Dev has both since 2026-11-29:
`DELETE Documents/{id}` (since 2026-11-27) and the download `GET Documents/file/{id}` (the file's
bytes); each answers `404` for another student's file. Dev's upload and `mine` replies changed on
2026-11-27 (each type lists its files with an `id`; up to 10 attachments). 007's code uses them since
2026-11-30 (Phase 14), checked on dev on Android (T096). Since 2026-11-25 the dev server refuses an
application until both documents are uploaded; 007's documents step (US10) handles it, and 006's
apply check passed with it on Android on 2026-11-27. 007 also ships on top of 006, so 006's blocker
applies to it.

Blocker for 009/010: Apple requires in-app account deletion for any app that allows sign-up.
`Auth/remove-account` (password or a fresh Google/Apple token) is on dev and prod (Swagger,
2026-12-07); 009 captured it on dev (password, own token, another account's token: 2026-12-08 to
2026-12-12); prod comes with T088. 010 can't ship without it.

Blockers for 009's prod release (PROVISIONAL in the code): the "students only" refusal text, everything
Apple, the status-notification push contract (FR-059), and prod's Firebase/Google values
(`serverClientId`, the prod iOS URL scheme). Connect's two unseen replies with a session are not
blockers (Maro, 2026-12-12).

---

## Changelog

- 2026-12-30 — one-off exception, no rule change (stays v1.22): the 2026-12-29 waiver for the Android release
  covers Android **2.0.1**, the build that fixes audit A-171 (the tag `v2.0.0-play` is taken and a tag must match
  `pubspec.yaml`); Maro's Android acceptances for 2.0.0 carry over to 2.0.1. iOS stays 2.0.0. Approved by Maro
  (A-171 decision, 2026-12-30).
- 2026-12-29 — one-off exception, no rule change (stays v1.22): the 2026-12-22 waiver of §5's "never ship a
  provisional DTO to the stores" is extended to the Android 2.0.0 release on Google Play. The same
  PROVISIONAL fallbacks named in `specs/010-release-readiness/release-audit.md` ship as known limitations;
  later releases follow §5 again. Approved by Maro (Android sign-off decision, 2026-12-28).
- 2026-12-28 — v1.22: §13 the Android-only release tags `vX.Y.Z-play` (Play internal draft with the
  listing) and `vX.Y.Z-play-review` (also submitted for review), so that Android can ship while an iOS
  version is in Apple review. Approved by Maro during spec 010 (Google Play launch).
- 2026-12-22 — one-off exception, no rule change (stays v1.21): §5's "never ship a provisional DTO to
  the stores" is waived for the iOS 2.0.0 release only. The PROVISIONAL fallbacks named in
  `specs/010-release-readiness/release-audit.md` ship as they are, as known limitations; the marks that
  the 2026-12-22 prod captures replaced are removed in spec 010's T015, and the Android release follows
  §5 again (A-170). Approved by Maro (publish-now decisions 2026-12-21; iOS sign-off 2026-12-22).
- 2026-12-20 — v1.21: §7 the app deletes the Firebase user when an account is deleted after a Google
  or Apple confirmation (a password-only deletion has no Firebase session, so a record from an
  earlier provider sign-in can remain; declared in the store answers). Approved by Maro during spec
  010 (audit A-150).
- 2026-12-18 — v1.20: §3 `integration_test` (Flutter SDK, dev only) for the App Store screenshots
  taken on GitHub's macOS simulators; §8 the iOS app runs on iPad with the phone layout (portrait,
  full screen, no tablet layouts) and wide screens get a centred column about 600 pt wide; §13 the
  `vX.Y.Z-testflight` tag (iOS only, TestFlight with texts and screenshots, never submitted).
  Approved by Maro during spec 010 (Apple first), after finding that the live 1.0.0 supports iPad.
- 2026-12-15 — v1.19: §3 release tooling (fastlane, `sentry_dart_plugin`; not app packages); §6
  crash reports carry no install id or location and automatic session tracking is off; §13 the
  release command (`vX.Y.Z` tag → TestFlight + Play draft; `-review` submits) and the note that
  local prod store builds need the signing keys; §15 row 010 re-checks on prod the endpoints of
  003–009 (no new ones). Approved by Maro during spec 010's plan.
- 2026-12-15 — status only, no rule change (stays v1.18): §15's 008 line asks whether `Auth/logout`
  forgets the push address, instead of naming its 302 (it answers 200 since 2026-12-14), and records
  that the Android checks passed on 2026-12-14 (T063). Approved by Maro.
- 2026-12-14 — status only, no rule change (stays v1.18): §15 row 008 → 🟡, with what it waits on.
  Spec 008, T065, approved by Maro.
- 2026-12-12 — status only, no rule change (stays v1.18): §15 row 009 → 🟡, with what it waits on;
  the 009/010 blocker notes the dev captures of `Auth/remove-account`, and 009's prod blockers are
  listed. Spec 009, T091, approved by Maro.
- 2026-12-08 — v1.18: §3: `firebase_auth` and `google_sign_in` come with spec 009 (Apple through
  `firebase_auth`; no `sign_in_with_apple`), and `package_info_plus` is a direct dependency; §4:
  `core/auth/` holds the Google/Apple sign-in contract and its Firebase implementation; §5: provider
  ID tokens (fresh per request, never stored or logged except by the dev-only action); §7: Firebase
  Auth only for provider tokens, sign-out of the providers, Apple's authorization withdrawn on
  deletion; logout keeps the per-account record of known sign-in methods. Approved by Maro during
  spec 009's plan.
- 2026-12-08 — v1.17: Google sign-in (Android and iPhone) and Apple sign-in (iPhone) through
  Firebase move into V1 with spec 009, with linking to a password account and the account's
  sign-in methods (§1 In); §1 Out lists Facebook sign-in and Apple sign-in on Android instead;
  §3: `firebase_auth`, `google_sign_in` and `sign_in_with_apple` come with 009; §15 row 009
  renamed, with its endpoints (`Auth/social-login`, `social-link`, `create` + `idToken`,
  `remove-account`, `ContactUs/PostContactUs`, `Application/{id}` for a status notification);
  the 009/010 blocker notes `Auth/remove-account` on dev and prod. Approved by Maro during spec
  009's specify.
- 2026-12-03 — status only, no rule change (stays v1.16): §15 row 008 adds `Auth/logout`, whose
  body carries the phone's push address at sign-out (spec 008 FR-029). Approved by Maro during
  spec 008's plan.
- 2026-12-01 — status only, no rule change (stays v1.16): §15's 007 line and blocker say that 007's
  code uses dev's new documents replies, the delete and the download since 2026-11-30 (Phase 14,
  checked on Android, T096); 007 now waits on its iOS run and the release blockers; Maro approved
  the frames and strings added on 2026-11-29 (T097). Approved by Maro.
- 2026-11-29 — status only, no rule change (stays v1.16): §15 row 007 names the delete
  (`DELETE Documents/{id}`) and the download (`Documents/file/{id}`), which dev serves since
  2026-11-27 and 2026-11-29; 007's line and blocker say what's left (switching the code to them
  and to dev's new upload and `mine` replies), and that both refuse another student's file.
  Approved by Maro.
- 2026-11-27 — status only, no rule change (stays v1.16): §15 row 007 → 🟡, with what it waits on;
  007's blocker notes that dev has no download or delete yet, that 006's apply check passed with
  the documents step, and that 006's blocker applies to 007 too. Spec 007, T073, approved by Maro.
- 2026-11-25 — status only, no rule change (stays v1.16): §15 row 007 lists the documents download
  (requested from the backend; spec 007's preview is built against it, PROVISIONAL); 007's prod
  blocker includes it; dev now refuses applications without both documents (007's US10; 006's
  remaining checks wait for it). Approved by Maro during spec 007's plan.
- 2026-11-25 — v1.16: documents use the student `Documents/*` endpoints (`Documents/upload` with a
  type, `Documents/mine`; the delete endpoint is being added by the backend) instead of
  `Data/upload`, `Data/files` and `Data/delete-file`; uploads allow 15 MB per file, with every
  photo or image reduced under 5 MB and PDFs sent as they are; no application status in V1 (§1,
  §15 row 007 drops `ClientStatuses` / `RequestStatuses` and adds `Application/{id}`); new 007
  prod blocker for the documents endpoints. Approved by Maro during spec 007's specify and
  clarify.
- 2026-11-23 — status only, no rule change (stays v1.15): §15's 006 line drops Maro's review
  (T085, done); 006 waits on its iOS run and the prod release blocker. Approved by Maro.
- 2026-11-22 — status only, no rule change (stays v1.15): §15's 006 blocker drops `countryCode`
  (dev accepts it since 2026-11-22, and `Dropdowns/Countries` lists the codes; the apply form gets
  a country field) and the one-department rule, which Maro made final for V1. Capturing the new
  contract on prod stays open. Approved by Maro.
- 2026-11-21 — status only, no rule change (stays v1.15): §15's 006 blocker updated after the
  backend's new application contract (one application per send, listed by `mine`); what stays
  open. Approved by Maro.
- 2026-11-13 — status only, no rule change (stays v1.15): §15 clears 003's guest blocker (prod
  answers `Universities` without a session) and 005's prod catalogue blocker (prod serves
  `departments`, `degrees`, `programs`), both checked read-only on prod; row 005 lists them
  without "dev only"; 006's blocker notes the dev recheck. Approved by Maro.
- 2026-11-12 — status only, no rule change (stays v1.15): §15 row 006 → 🟡, with what it waits on.
  Spec 006, T086, approved by Maro.
- 2026-11-10 — status only, no rule change (stays v1.15): §15 gains the 006 release blocker (one
  application per student on the server; `countryCode` fails). Maro chose "backend changes to
  one record per send" during spec 006's plan. Row 006 also lists the reuse of 005's `programs`
  (with `q`), `programs/{id}` and `Universities` (Maro, same day).
- 2026-11-10 — v1.15: roadmap renumbered (10 specs). Apply joins favourites and compare in spec
  006 (multi-select apply: one programme, up to 5 universities, one application); favourites are
  programmes only, stored on the account through `Wishlist`; 006 may read `Application/mine` to
  warn about applying twice. My applications and my documents merge into 007; notifications →
  008, profile/contact/deletion → 009, release → 010; the account-deletion blocker and §8's upload
  tile follow. Approved by Maro during spec 006's specify.
- 2026-11-10 — status only, no rule change (stays v1.14): §15 row 005 → 🟡, with what it waits
  on. Spec 005, T077, approved by Maro.
- 2026-11-05 — v1.14: roadmap renumbered. Saved (favourites) and comparing saved programmes move
  out of 005 into a new spec 006; apply → 007, my applications → 008, documents → 009,
  notifications → 010, profile/contact/deletion → 011, release → 012. 005 becomes University &
  programme discovery and may use the dev server's `departments`, `degrees` and `programs` (not
  on prod yet: new blocker in §15). Applying starts from a programme. Approved by Maro during
  spec 005's specify.
- 2026-11-05 — status only, no rule change (stays v1.13): §15 row 004 → 🟡, with what it waits
  on; the `Universities` and account-deletion blocker lines note what the new dev server
  answers. Spec 004, T052, approved by Maro.
- 2026-10-28 — v1.13: §5: a named endpoint may use a longer receive timeout when its plan
  records why and Maro approves it. First used by spec 004: `Auth/forgot-password` waits 90 s,
  because the server sends the email before it replies (52 s seen). Approved by Maro during
  spec 004's plan.
- 2026-10-27 — status only, no rule change (stays v1.12): §15 row 003 → 🟡, with what it waits
  on. Spec 003, T074.
- 2026-10-26 — v1.12: §8: a component with no Claude Design frame may also be built from a frame
  drawn from the design tokens when Maro approves it. The approval is recorded in the spec's plan
  (Complexity Tracking) and Maro reviews the frame. First used by spec 003 (A.10–A.13). Approved
  by Maro during spec 003's analyze.
- 2026-10-26 — v1.11: each feature's `registerXDependencies(GetIt sl)` lives in
  `app/di/<feature>_dependencies.dart` (the app layer composes the features), instead of being
  exposed by the feature itself. Approved by Maro during spec 003's analyze.
- 2026-10-26 — v1.10: guest browsing is in V1 (spec 003). Students can tap "Continue as guest" to
  browse Explore without an account; Saved, Applications, Profile, saving and applying ask them to
  sign in or register. Roadmap row 003 renamed, and a blocker added: `Universities` must answer
  without a session. Approved by Maro during spec 003's specify.
- 2026-10-26 — v1.9: §8 lists the components spec 002 built. Components with no design yet are
  added by the spec that first needs them; the upload tile and `dotted_border` move to spec 008.
  §8's scaling rule now matches 002's research R4: tokens scale, text `.sp` floored at the design
  size, no `.h`, an unscaled 48 tap target. Approved in Maro's spec 002 plan brief.
- 2026-10-24 — v1.8: `lib/app/dev/` added to §4 for dev-flavor-only code (component gallery, dev
  tools). Only `main_dev.dart` imports it, so prod never compiles it. Maro named the path in his
  spec 002 plan brief. `app/router/` also holds the tab shell and its placeholder pages.
- 2026-10-24 — v1.7: favourites are in V1. Students can save universities/programmes to a Saved
  list, the design's Saved tab. Folded into spec 005 (no renumbering). The API has no favourites
  endpoint, so storage is `[NEEDS CLARIFICATION]`.
- 2026-10-24 — v1.6: `dev` is the integration branch: spec PRs go into `dev`, and `main` only
  receives releases merged from `dev`. Roadmap status legend added (⬜ / 🟡 / ✅); 001 → 🟡.
- 2026-10-22 — v1.5: a global Flutter install is allowed locally when its version is exactly the
  `.fvmrc` version; `.fvmrc` stays the pin and CI reads it.
- 2026-10-22 — v1.4: `LocaleCubit` is the second global bloc (app language must sit above
  `MaterialApp`); `core/l10n/` added to the folder structure; Sentry enabled for prod only (no
  staging environment in V1).
- 2026-10-22 — v1.3: `Data/files` and `Data/delete-file` approved for students; uploads limited
  to PDF/JPG/PNG, 5 MB max; `pdf` package dropped.
- 2026-10-22 — v1.2: student `userType` = 2; document upload via `Data/upload` back in V1
  (new spec 008, file packages back in use); referrals & withdrawals are agent-only → V2;
  roadmap renumbered (11 specs).
- 2026-10-22 — v1.1: approved package changes (dio, go_router, fpdart, firebase_messaging, dev
  tooling; removed postgrest/dartz; firebase_auth → V2); Bearer auth; students-only V1;
  `Application/apply` (no uploads); English default, no dark mode; design frame 402×874;
  account deletion added; fixture-capture rule for undocumented responses.
- 2026-10-22 — v1.0 initial constitution.
