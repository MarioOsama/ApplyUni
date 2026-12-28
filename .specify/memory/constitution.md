# Apply Uni Mobile App Constitution

This constitution is generated **from** `CLAUDE.md` at the repository root. `CLAUDE.md` is the
source of truth: if the two ever differ, `CLAUDE.md` wins and this file MUST be regenerated.
Every spec, plan, task and line of code MUST comply with it. When this constitution and a spec
disagree, the constitution wins until `CLAUDE.md` is amended.

## Core Principles

### I. Spec-Driven Development

- Feature code MUST NOT be written without an approved spec in `specs/NNN-feature-name/`.
- Each feature MUST follow, in order: `/speckit.specify` → `/speckit.clarify` → `/speckit.plan` →
  `/speckit.tasks` → `/speckit.analyze` → `/speckit.implement`.
- `spec.md` MUST describe only **what and why** (user stories, acceptance criteria, edge cases).
  It MUST NOT name packages, classes or file paths. The **how** belongs in `plan.md`.
- Anything unknown MUST be written as `[NEEDS CLARIFICATION: …]` and MUST NOT be guessed. API
  behaviour that Swagger does not document (response bodies, error shapes, enum meanings) is
  always unknown until confirmed with a real response.
- One spec = one branch (`NNN-feature-name`, created by spec-kit) = one PR into `dev`. `main`
  MUST only receive releases merged from `dev`.
- Specs MUST follow the roadmap order (see "V1 Product Scope & API Boundaries") unless Maro says
  otherwise.
- Tasks MUST be implemented in order and checked off in `tasks.md` as they finish. If reality
  diverges from the plan, the plan MUST be updated first, then the code.

Rationale: written, approved intent before code prevents guessed behaviour against an API we do
not own.

### II. Pinned Tech Stack

- Flutter **3.35.5** and Dart **3.9.2**, pinned via FVM (`.fvmrc`), which CI always reads.
  Locally, commands run through `fvm` (`fvm flutter …`, `fvm dart …`), or through a global
  Flutter whose version is exactly the `.fvmrc` version. No other Flutter version may be used.
- Approved choices: state `flutter_bloc` (+ `equatable`); DI `get_it`; networking `dio`; routing
  `go_router`; models `freezed` + `freezed_annotation`, `json_serializable` + `json_annotation`,
  `build_runner`; functional errors `fpdart` (`Either<Failure, T>`); forms `formz`; storage
  `flutter_secure_storage` (secrets) and `shared_preferences` (non-sensitive prefs); i18n
  `flutter_localizations`, `intl`, gen-l10n (ARB); UI helpers `flutter_screenutil`, `shimmer`,
  `dotted_border` (upload drop zones); files `image_picker` (camera/gallery), `file_picker`
  (PDF/images), `path_provider` (temp files); push `firebase_core`, `firebase_messaging`,
  `flutter_local_notifications`; monitoring `sentry_flutter`, `logger`; connectivity
  `connectivity_plus`; dev/test `bloc_test`, `mocktail`, `very_good_analysis`, `integration_test` (Flutter SDK; App Store
  screenshots only).
- UI/UX source: Claude Design, frames at **402 × 874 pt** (exports in `docs/design/`).
- `firebase_auth` and `google_sign_in` come with spec 009 (pre-approved by Maro, 2026-12-07; Apple
  sign-in goes through `firebase_auth`, so `sign_in_with_apple` MUST NOT be added), and
  `package_info_plus` is a direct dependency for the app version (spec 009). `postgrest`, `dartz` and
  `pdf` are removed and MUST NOT be used.
- Packages MUST be added to `pubspec.yaml` by the spec that first uses them, not up front.
- **Release tooling** (not app packages, approved for spec 010): fastlane (pinned by
  `Gemfile.lock`, Ruby via CI) and `sentry_dart_plugin` (activated in the release workflow only).
  Changing them follows Principle III.

Rationale: a pinned toolchain keeps builds reproducible across machines and CI.

### III. Dependency Approval

- The approved package list is what is in `pubspec.yaml`. **Adding, removing, or swapping any
  package requires Maro's explicit approval first.**
- A proposed package MUST be raised in the plan with: what it is for, why the current set can't
  do it, and its maintenance status.
- Versions MUST be the latest compatible with Dart 3.9.2 / Flutter 3.35.5, pinned with caret
  ranges, with `pubspec.lock` committed.
- A package MUST NOT be added just to save a few lines of code.

### IV. Clean Architecture, Feature-First

- Dependencies point inward only: `presentation → domain ← data`.
- Folder structure MUST follow `CLAUDE.md` §4: `lib/main_dev.dart`, `lib/main_prod.dart` →
  `app/bootstrap.dart`; `lib/app/` (`app.dart`, `bootstrap.dart`, `di/injection.dart`,
  `router/` (routes, guards, route names, tab shell and its placeholder pages), `dev/`
  (dev-flavor-only tools, imported only by `main_dev.dart` and never compiled into prod)); `lib/core/` (`auth/` (Google/Apple sign-in contract + Firebase implementation), `config/`, `network/`, `error/`, `storage/`, `theme/`, `widgets/`,
  `usecase/`, `l10n/`, `logging/`, `connectivity/`, `utils/`, `extensions/`);
  `lib/features/<feature>/{data/{datasources,models,repositories},
  domain/{entities,repositories,usecases},presentation/{bloc,pages,widgets}}`; `lib/l10n/`;
  `test/` mirrors `lib/`, with real captured API responses in `test/fixtures/api/`.
- **domain** MUST import nothing from Flutter, `dio`, `json_*`, or `data/`. Pure Dart.
- **data** MUST NOT leak DTOs upward: repositories return entities. DTOs expose `toEntity()`.
- Datasources throw typed exceptions (`ServerException`, `NetworkException`, …); repositories
  catch and map them to `Failure`s.
- Blocs/Cubits MUST depend on **use cases**, never on datasources or `dio`. Use cases expose one
  public `call()`.
- Widgets MUST NOT call `getIt` directly, except to create the bloc in the route/page builder.
- Features MUST NOT import each other's `data/` or `presentation/`. Shared needs go to `core/` or
  are exposed through a domain contract.

### V. State Management & Dependency Injection

- **Cubit** for simple screen state; **Bloc** for event-driven flows (auth session, multi-step
  apply flow, paginated/searchable lists with debounce).
- States MUST be `freezed` sealed classes (e.g. `initial / loading / success / failure`), or a
  single `freezed` state with a `FormzSubmissionStatus` for forms.
- Form inputs MUST be `FormzInput` subclasses with validation in the domain or presentation layer
  — never inline in widgets.
- Exactly two global blocs are provided above the router: `AuthBloc` (session) and `LocaleCubit`
  (app language, which must sit above `MaterialApp`; lives in `core/l10n/`). Every other
  bloc/cubit is scoped to its route.
- Each feature has a `registerXDependencies(GetIt sl)` in `app/di/<feature>_dependencies.dart`
  (e.g. `app/di/auth_dependencies.dart`), called from `app/di/injection.dart`. The app layer is
  the composition root: features never register themselves.
- Datasources, repositories and use cases → `registerLazySingleton`. Blocs/Cubits →
  `registerFactory`.

### VI. Functional Error Handling, Logging & Monitoring

- Repositories MUST return `Future<Either<Failure, T>>` (`fpdart`) and MUST NOT throw.
- `Failure` types: `NetworkFailure`, `TimeoutFailure`, `UnauthorizedFailure`,
  `ServerFailure(statusCode, message)`, `ValidationFailure(fieldErrors)`, `CacheFailure`,
  `UnknownFailure`.
- The UI MUST map each `Failure` to a **localized** message. Raw server/exception text MUST NOT be
  shown to users unless the server message has been confirmed user-facing and localized.
- `logger` is wrapped in `AppLogger`. Release builds log `warning` and above only. `print` and
  `debugPrint` are banned.
- Sentry is initialized in `bootstrap.dart`, DSN from `Env`, enabled for prod only (V1 has no
  staging environment), with
  `sendDefaultPii = false` and the scrubbing required by Principle VIII.
- Crash reports MUST carry no install id and no location; automatic session tracking MUST be off
  (spec 010).
- Uncaught errors: `FlutterError.onError` + `PlatformDispatcher.instance.onError` → Sentry.

### VII. API Contract & Networking

- The backend is the existing .NET REST API (`Abeer System API v1`); we do **not** own or change
  it. Swagger: https://system.abeereducation.com/swagger/index.html
  (OpenAPI JSON: `/swagger/v1/swagger.json`).
- Base URL MUST come from `Env` (per flavor, via `--dart-define-from-file`) and MUST NOT be
  hardcoded. All endpoints are constants in `core/network/api_endpoints.dart`.
- Auth: `Authorization: Bearer <jwt>` on every request except the public auth endpoints (login,
  create, forgot-password, verify-otp, reset-password).
- There is **no refresh-token endpoint**. On `401`: clear the session and route to login with a
  "session expired" message. No silent retry loops.
- `POST /api/Auth/login` accepts `deviceToken`: the FCM token MUST be sent when one is available.
- Google/Apple sign-in sends a Firebase ID token to `Auth/social-login`, `Auth/social-link`,
  `Auth/create` (`idToken`) or `Auth/remove-account`. A fresh token MUST be requested from the
  provider right before each request (deletion: under 5 minutes). The token MUST NOT be stored,
  and MUST NOT be logged except by the dev-only Dev tools action at debug level.
- **Real fixtures only.** Swagger documents request bodies but not response bodies or error
  shapes. Therefore:
  - Every DTO MUST be written from a real captured response saved in
    `test/fixtures/api/<feature>/<endpoint>.json`, with a parsing test.
  - When a spec starts, the first data-layer task is **"capture fixtures"**: Maro supplies
    responses, or they are captured from the dev environment with a test account.
  - If no real response is available yet, domain + presentation are built against fakes, the DTO
    and its fixture are marked `PROVISIONAL` with a TODO, and they are listed in the PR as a
    blocker for release. **A `PROVISIONAL` DTO MUST NEVER ship to the stores.**
  - Response-envelope handling (e.g. `{ data, message, success }`) lives in one place:
    `core/network/`.
  - Integer enums (`UserType`, `ClientStatus 1–22`, `RequestStatus`, `PaymentMethod`, …) are
    mapped to Dart enums only once their meanings are confirmed. Unknown values map to an
    `unknown` case — never crash.
- Timeouts: connect 15s, receive 30s; uploads use a longer send timeout. A named endpoint may
  use a longer receive timeout when its spec's plan records why (Complexity Tracking) and Maro
  approves it.
- Interceptors: auth header, logging (debug only, redacted, never logs multipart bodies), error
  mapping, connectivity check.
- Document uploads (`POST /api/Documents/upload`, multipart: `Type`, `File`): allowed types
  **PDF, JPG, PNG**; max **15 MB** per file. Every photo or image (camera or library) MUST be
  reduced on the device to under **5 MB** while staying readable; PDFs are sent as they are. Type
  (by content, not only extension) and size MUST be validated on the device before sending;
  uploads show progress and support cancel and retry. The student's documents are listed with
  `GET Documents/mine` and removed with the student delete endpoint the backend is adding
  (confirm before deleting; its name and replies are confirmed by capture).

### VIII. Security & Privacy

- The JWT and any user identifiers MUST live **only** in `flutter_secure_storage`.
  `shared_preferences` holds non-sensitive prefs only (locale, onboarding seen, theme).
- Names, phone numbers, emails, application details and uploaded documents (passports,
  certificates, transcripts) are personal data: they MUST NOT be logged or sent to Sentry.
- Sentry `beforeSend` MUST scrub `Authorization` headers, passwords, OTPs, emails, phone numbers,
  FCM tokens, file names and file contents.
- Documents are read from the picker, uploaded, and not kept: any temp copy (compression,
  conversion) MUST be deleted after upload or cancel. No document caching in V1.
- Logout MUST clear secure storage, in-memory session, and per-user caches, except the record of
  each account's known sign-in methods (a hashed user id → provider ids; no name, email or token;
  spec 009), which sign-out keeps and account deletion removes.
- No secrets in the repo. `env/*.json` with real values is gitignored; `env/example.json` is
  committed.
- The app MUST request only the permissions a spec needs (V1: notifications, camera, photo
  library), at the moment of use, not on launch. Permission prompts and `Info.plist` strings MUST explain
  _why_.
- Firebase config files (`google-services.json`, `GoogleService-Info.plist`) are per flavor.
- Firebase Auth MUST be used only to obtain provider ID tokens: the app signs out of Firebase and
  Google after each flow, at sign-out and at deletion, withdraws Apple's authorization when an
  Apple-linked account is deleted, and MUST delete the Firebase user when an account is deleted
  after a Google or Apple confirmation. Provider names and emails MUST NOT be stored. Each flavor
  uses its own Firebase project.

### IX. UI from Claude Design Tokens

- Source of truth: **Claude Design** exports in `docs/design/` (one folder per feature). Each spec
  MUST link the screens it implements. If a screen has no design, ask before inventing one.
- All colors, text styles, spacing, radii and shadows MUST come from `core/theme/` tokens. **No
  hardcoded colors, font sizes or magic numbers in widgets.**
- `flutter_screenutil` design size: **402 × 874** (the Claude Design frame). Scaling happens only
  inside `core/theme/` tokens; widgets MUST NOT call `.w/.h/.r/.sp`. Text uses `.sp` floored at the
  design size, dimensions `.w`, radii `.r`; `.h` is not used. The 48 × 48 minimum tap target is
  unscaled.
- The iOS app MUST also run on iPad (the live App Store app supports it), with the phone layout,
  portrait only and full screen; there are no tablet layouts in V1. On screens wider than a phone the
  app shell MUST lay the content out in a centred column about 600 pt wide (a `core/theme/` token),
  with scaling measured from that column, so iPhones are unchanged.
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
- Every data screen MUST handle: **loading (shimmer)**, **empty**, **error with retry**, and
  **offline**.
- Accessibility: min tap target 48×48, semantic labels on icons/images, supports text scale up to
  1.3 without overflow, sufficient contrast.
- Light theme only in V1. No dark mode: `ThemeMode.light` is forced.

### X. Localization (EN default / AR, RTL)

- Languages: English (**default**) and Arabic. On first launch the app uses Arabic only if the
  device language is Arabic; otherwise English. The user can switch in settings; the choice is
  persisted.
- No hardcoded user-facing strings — everything goes through ARB + `context.l10n`.
- Layouts MUST be RTL-safe: `EdgeInsetsDirectional`, `AlignmentDirectional`, `start/end` (never
  `left/right`), directional icons mirrored.
- Dates, numbers and currency are formatted through `intl` with the active locale.

### XI. Testing & Coverage

- Unit tests: use cases, repositories (success + each failure mapping), blocs (`bloc_test`),
  `FormzInput` validators.
- DTO parsing tests against every fixture in `test/fixtures/api/`.
- Widget tests for each page's loading / success / empty / error states and form validation.
- Mocks with `mocktail`. No real network in tests.
- Coverage targets (`fvm flutter test --coverage`): domain + data ≥ 80%; presentation logic
  (blocs) ≥ 80%.

### XII. Code Style

- Lints: `very_good_analysis`. Zero analyzer warnings (`fvm flutter analyze`).
- `dart format` on every file. Prefer `const`. No `!` without a comment justifying it.
- Files: `snake_case.dart`; suffixes `_page`, `_view`, `_bloc`, `_cubit`, `_state`, `_event`,
  `_model` (DTO), `_repository`, `_repository_impl`, `_remote_data_source`, `_usecase`;
  `_entity` is optional (entities use plain names).
- One public widget per file; keep files under ~300 lines — split widgets out.
- Generated files (`*.g.dart`, `*.freezed.dart`) are committed.
- Comments explain _why_, not _what_. Public APIs in `core/` get doc comments.

### XIII. Git Conventions

- Branch per spec: `NNN-feature-name`, merged into `dev` by PR. Never commit to `dev` or `main`
  directly; `main` changes only by merging `dev` for a release.
- Conventional Commits: `feat(auth): …`, `fix(apply): …`, `chore(deps): …`, `test(…)`,
  `docs(…)`.
- Small commits that each build and pass tests.
- PR description: spec link, what changed, screenshots (EN + AR) for UI, test notes, and any
  `PROVISIONAL` DTOs listed as release blockers.
- Releases: pushing a `vX.Y.Z` tag on a commit with a green CI run produces signed builds to
  TestFlight and a Play draft; `vX.Y.Z-review` also submits both for review; `vX.Y.Z-testflight`
  uploads only the iOS build, with the App Store texts and screenshots, to TestFlight (no review
  information, never submitted). `vX.Y.Z-play` builds and uploads only the Android app (Play internal draft with
  the Play listing) and `vX.Y.Z-play-review` also submits it for review; neither builds iOS or sends
  anything to App Store Connect. Local prod store
  builds (`build appbundle` / `build ipa --flavor prod`) need the release signing keys (prod
  refuses the debug key).

### XIV. Definition of Done

A spec is done only when all of the following hold:

- [ ] All acceptance criteria in `spec.md` pass on a real Android and iOS device/simulator.
- [ ] EN and AR (RTL) both checked; no overflow at text scale 1.3.
- [ ] Loading / empty / error / offline states implemented.
- [ ] `flutter analyze` clean, all tests green, coverage targets met.
- [ ] No hardcoded strings, colors, sizes, URLs or secrets.
- [ ] API fixtures captured for every new endpoint used.
- [ ] `tasks.md` fully checked; roadmap status in `CLAUDE.md` §15 updated.

**Always ask Maro before:**

- Adding/removing/swapping a dependency.
- Assuming any undocumented API behaviour (response shape, enum meaning, error format).
- Using an endpoint not listed for the current spec, or any back-office endpoint.
- Changing architecture, folder structure, or `CLAUDE.md`.
- Touching signing, bundle IDs, store configuration, or Firebase projects.

## V1 Product Scope & API Boundaries

**Apply Uni** is a mobile app (Android + iOS) for Abeer Education that lets students discover
universities, apply to programs, upload their own documents, and see the applications they sent.
Stores: Google Play and Apple App Store. Repo: https://github.com/MarioOsama/ApplyUni

- V1 is for **students only**. Registration MUST always send `userType: 2` (student). Agent users
  (`userType: 1`) and their features (referrals, points, withdrawals) are not supported in V1.
- **In V1:** email/password auth, student registration, password recovery (OTP), university
  discovery, saving programmes to a Saved list (favourites, stored on the student's account through
  the `Wishlist` endpoints; spec 006), comparing programmes side by side, guest browsing
  (Explore without an account; account-only areas ask the student to sign in or register),
  applying for one programme at several universities in one application
  (`Application/apply`), my applications (`Application/mine`, `Application/{id}`; no status in
  V1), uploading the student's own documents (`Documents/upload` with a type, Passport or
  Attachment; list with `Documents/mine`; delete with the endpoint the backend is adding),
  notifications (in-app list + push via FCM), profile/settings, contact us, account deletion,
  Google sign-in (Android and iPhone) and Apple sign-in (iPhone) through Firebase, linking them
  to a password account, and seeing an account's sign-in methods (spec 009), EN/AR localization.
- **Out (V2+):** Facebook sign-in, Apple sign-in on Android, agent user type and its features
  (referrals, points, withdrawals), dark mode, anything that uses back-office/admin endpoints.
- **Endpoints never used by the V1 app:**
  - Back-office: `/api/User/*`, `Data/create`, `Data/get-all`, `Data/set-status`,
    `Data/change-user`, `Data/change-event`, `Data/delete`, `Data/status/{id}`,
    `/api/Dropdowns/Users|EmployeesUsers|Roles|Offices|Events|Platforms`.
  - Agent-only (V2): `/api/Referral/*`, `/api/Withdraw/*`,
    `/api/Dropdowns/ReferralStatuses|PaymentMethods|WithdrawStatuses`.
  - If a spec seems to need any endpoint above, **stop and ask**.
- **Roadmap order** (status is tracked only in `CLAUDE.md` §15):

  | #   | Spec                                                       | Main endpoints                                                                     |
  | --- | ---------------------------------------------------------- | ---------------------------------------------------------------------------------- |
  | 001 | Project foundation                                         | —                                                                                  |
  | 002 | Design system & app shell                                  | —                                                                                  |
  | 003 | Auth & session (login, student register, guest, logout)    | `Auth/login`, `Auth/create`, `Auth/logout`                                         |
  | 004 | Password recovery & change password                        | `Auth/forgot-password`, `verify-otp`, `reset-password`, `change-password`          |
  | 005 | University & programme discovery                           | `Universities`, `departments`, `degrees`, `programs`                               |
  | 006 | Multi-select apply, favourite programmes & compare         | `Application/apply`, `Application/mine` (read only: duplicate warning), `Wishlist` (list, add, remove), `Dropdowns/Countries`; reuses 005's `programs` (with `q`), `programs/{id}`, `Universities` |
  | 007 | My applications and my documents (upload, list, preview, delete) | `Application/mine`, `Application/{id}`, `Documents/upload`, `Documents/mine`, `DELETE Documents/{id}`, `Documents/file/{id}` (download); reuses 005's `Universities`, `programs/{id}` |
  | 008 | Notifications (in-app list + FCM push)                     | `Notifications/GetNotifications`, `ReadNotification`, `Auth/login` (`deviceToken`), `Auth/logout` (body: the push address) |
  | 009 | Profile, settings, contact us, account deletion & Google/Apple sign-in | `Auth/social-login`, `Auth/social-link`, `Auth/create` (+ `idToken`), `Auth/remove-account`, `ContactUs/PostContactUs`, `Application/{id}` (open a status notification) |
  | 010 | Release readiness (stores)                                 | re-checks on prod the endpoints of 003–009 (no new ones)                           |

- 003's guest-mode blocker is cleared: prod answers `GET Universities` without a session since at
  least 2026-11-13 (read-only check; it answered `401` on 2026-11-05).
- 005's prod catalogue blocker is cleared: prod serves `departments`, `degrees` and `programs`
  (read-only check, 2026-11-13).
- Blocker for 006's prod release: capturing the new application contract on prod (dev,
  2026-11-21/22: one application per send, listed by `Application/mine`; the request takes a
  department and one programme per university; `countryCode` is accepted, from
  `Dropdowns/Countries`). 006 MUST NOT ship until it clears. Prod's `Wishlist` exists (`401`
  without a session) but is untested with an account. The one-department-per-application rule is
  final for V1 (Maro, 2026-11-22).
- Blocker for 007's prod release: prod MUST serve the documents endpoints (`Documents/upload`,
  `Documents/mine`, `DELETE Documents/{id}` and `Documents/file/{id}`; dev only on 2026-11-29),
  captured there. 007 MUST NOT ship until it clears. No switch hides My documents (Maro,
  2026-11-25). Dev has both since 2026-11-29: `DELETE Documents/{id}` (since 2026-11-27) and the
  download `GET Documents/file/{id}` (the file's bytes); each answers `404` for another student's
  file. Dev's upload and `mine` replies changed on 2026-11-27 (each type lists its files with an
  `id`; up to 10 attachments). 007's code uses them since 2026-11-30 (Phase 14), checked on dev on
  Android (T096). Since 2026-11-25 the dev server refuses an application until both documents are
  uploaded; 007's documents step (US10) handles it, and 006's apply check passed with it on
  Android on 2026-11-27. 007 also ships on top of 006, so 006's blocker applies to it.
- Blocker for 009/010: Apple requires in-app account deletion for any app that allows sign-up.
  `Auth/remove-account` (password or a fresh Google/Apple token) is on dev and prod (Swagger,
  2026-12-07); 009 captures it. 010 MUST NOT ship without it.

## Constitution Check

*Gate for `/speckit.plan`: every item MUST pass before Phase 0 research and again after Phase 1
design. Each item is answered yes/no from the plan itself. A "no" is a violation. A plan MUST NOT
justify its own violation: the plan's "Complexity Tracking" table may only record an approval
Maro actually gave (with a reference to it), and only for the cases Governance §4 allows. Any
other violation requires amending `CLAUDE.md` first.*

**Scope & workflow**

- [ ] The feature is the next spec in the roadmap order, or Maro approved the change of order.
- [ ] `spec.md` exists, is approved, and contains no packages, classes or file paths.
- [ ] No `[NEEDS CLARIFICATION]` is resolved by guessing; undocumented API behaviour is either
      confirmed by a real response or explicitly marked unknown/`PROVISIONAL`.
- [ ] Every endpoint used is listed for this spec in the roadmap, and none is a back-office or
      agent-only endpoint (or Maro's approval is recorded).
- [ ] Registration (if touched) sends `userType: 2`; no agent-user features are planned.

**Stack & dependencies**

- [ ] All tools and packages are within the pinned stack (Flutter 3.35.5 / Dart 3.9.2 via FVM).
- [ ] No package is added, removed or swapped — or each change lists purpose, why the current set
      can't do it, maintenance status, and Maro's recorded approval.
- [ ] New packages are added by this spec because this spec first uses them.

**Architecture & state**

- [ ] Planned files follow the feature-first folder structure of Principle IV.
- [ ] Domain is pure Dart; DTOs stay in `data/`; repositories return
      `Future<Either<Failure, T>>` and never throw.
- [ ] Blocs/Cubits depend only on use cases; no cross-feature `data/`/`presentation/` imports.
- [ ] Bloc vs Cubit choice matches Principle V; states are `freezed`; forms use `FormzInput`.
- [ ] DI registration plan: `registerXDependencies(GetIt sl)` in `app/di/<feature>_dependencies.dart`, lazy singletons for
      datasources/repositories/use cases, factories for blocs/cubits.

**API contract & networking**

- [ ] "Capture fixtures" is the first data-layer task, with fixtures at
      `test/fixtures/api/<feature>/<endpoint>.json` and a parsing test per DTO.
- [ ] Any `PROVISIONAL` DTO is identified and listed as a release blocker.
- [ ] Integer enums are mapped only with confirmed meanings and have an `unknown` case.
- [ ] Endpoints are added to `core/network/api_endpoints.dart`; envelope handling stays in
      `core/network/`; base URL comes from `Env`.
- [ ] 401 handling, timeouts and interceptor rules of Principle VII are respected.
- [ ] Uploads (if any) validate PDF/JPG/PNG by content and ≤ 15 MB on device, reduce every
      photo or image under 5 MB, and have progress, cancel, retry, and confirm-before-delete.

**Security & privacy**

- [ ] Tokens/identifiers only in `flutter_secure_storage`; no PII in logs or Sentry.
- [ ] Temp document copies are deleted after upload or cancel; nothing is cached.
- [ ] Only the permissions this spec needs, requested at the moment of use, with _why_ strings.
- [ ] No secrets or real env values committed.

**UI & localization**

- [ ] The Claude Design screens in `docs/design/` implemented by this spec are linked; any screen
      without a design is raised with Maro.
- [ ] Every data screen covers loading (shimmer), empty, error with retry, and offline.
- [ ] Only `core/theme/` tokens and `core/widgets/` components; screenutil at 402 × 874; light
      theme only.
- [ ] All user-facing strings in ARB (EN + AR); RTL-safe directional layout; `intl` formatting.
- [ ] Accessibility: 48×48 tap targets, semantic labels, text scale 1.3 without overflow.

**Testing & delivery**

- [ ] Planned tests cover use cases, repositories (success + each failure), blocs, validators,
      DTO fixtures, and each page's loading/success/empty/error states.
- [ ] Coverage targets (≥ 80% domain + data, ≥ 80% blocs) are achievable with the planned tests.
- [ ] Branch `NNN-feature-name`, Conventional Commits, one PR into `dev`.

## Governance

1. **Source of truth.** `CLAUDE.md` at the repository root is the source of truth. This file is
   generated from it via `/speckit.constitution` and MUST be kept in sync. If they differ,
   `CLAUDE.md` wins.
2. **Amendments are made in `CLAUDE.md` first.** Only Maro (or someone with his explicit approval)
   amends `CLAUDE.md`, recording the change in its changelog. This constitution is then regenerated
   to match. Editing this file directly without a matching `CLAUDE.md` amendment is not permitted.
3. **Versioning.** MAJOR.MINOR mirrors the `CLAUDE.md` changelog version `vX.Y` (MAJOR for
   removed or redefined principles or governance; MINOR for added principles/sections or
   materially expanded guidance). PATCH increments only when this file is regenerated for wording
   or format with no `CLAUDE.md` version change.
4. **No self-granted exceptions.** A spec, plan or task cannot waive a rule.
   - Permitted with Maro's recorded approval (in the plan's Complexity Tracking table, with a
     reference to the approval): adding/removing/swapping a dependency; using an endpoint not
     listed for the current spec that is not on the never-used list; changing the roadmap order;
     touching signing, bundle IDs, store configuration, or Firebase projects.
   - Requires amending `CLAUDE.md` first: changing architecture or folder structure; using any
     endpoint on the never-used list (back-office or agent-only); any other rule change.
   - Undocumented API behaviour is never assumed: it is confirmed with Maro / a real response,
     or handled as `PROVISIONAL` under Principle VII.
5. **Compliance review.** Every `plan.md` MUST pass the Constitution Check before Phase 0 and after
   Phase 1. Every PR MUST be reviewed against the Definition of Done (Principle XIV).

**Version**: 1.22.0 | **Ratified**: 2026-10-22 | **Last Amended**: 2026-12-28
