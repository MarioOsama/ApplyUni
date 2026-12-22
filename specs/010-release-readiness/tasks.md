---

description: "Task list for spec 010: release readiness (Apply Uni 1.0 on the App Store and Google Play)"
---

# Tasks: Release readiness (Apply Uni 1.0 on the App Store and Google Play)

**Input**: Design documents from `specs/010-release-readiness/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/release-workflow.md](contracts/release-workflow.md),
[contracts/store-metadata.md](contracts/store-metadata.md),
[contracts/release-audit-format.md](contracts/release-audit-format.md), [quickstart.md](quickstart.md)

**Tests**: required for every code or tool change (CLAUDE.md §10). Each such task names its test
file; the test is part of the task. Documents, store work and device runs are proven by the evidence
named in the task (a CI run, a fixture, a store screen, a line in `quality-results.md`).

**Organization**: grouped by user story, in the order the work can actually flow:

- US1 (P1) release audit — the MVP: the list of everything open, with owners.
- US2 (P1) production identity and a safe store build.
- US6 (P2) the one-action release — placed before US3/US5/US4 because its dry run produces the signed
  builds they need (first Play upload, screenshots builds, the release candidate).
- US3 (P1) store compliance.
- US5 (P2) store listings and screenshots.
- US4 (P1) final quality pass — last, on the release candidate.

Many tasks wait on people outside the code (Maro, Abeer, the backend, Apple, Google). They are marked
**Waits on:** and tracked in `outside-requests.md`; independent tasks go ahead meanwhile.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase (different files, no unfinished
  dependency).
- **[Story]**: US1–US6 as numbered in spec.md.
- Paths are relative to the repo root; tests mirror `lib/` and `tool/` under `test/`.
- References: `R<n>` → research.md · `DM` → data-model.md · `RW` → contracts/release-workflow.md ·
  `SM` → contracts/store-metadata.md · `AF` → contracts/release-audit-format.md · `QS<n>` →
  quickstart.md section n · `FR-`/`SC-` → spec.md.

## Rules every task must meet (definition of a finished task)

1. `fvm flutter analyze --fatal-infos --fatal-warnings` clean; `fvm dart format --output=none
   --set-exit-if-changed lib test tool` passes; `fvm dart run tool/check_design_tokens.dart` reports
   `0 violations`; `fvm flutter test --exclude-tags golden` green (goldens on Linux where a screen
   changes).
2. **No secret in the repo or a log**: keystores, `.p12`, profiles, API keys, service-account JSON,
   demo passwords, `env/prod.json`. Secrets go to GitHub repo secrets by Maro; Claude never prints
   them. Credentials used locally live in mode-600 files outside the repo and are shredded after.
3. **No personal data** in commits, screenshots, fixtures or logs (FR-015, FR-035). Screens with a real
   email or phone are read through masked UI dumps (memory `device-checks-without-exposing-pii`).
4. **Real requests** happen only in the tasks that say so, after **Maro's OK for that budget**; prod
   writes only on the flagged demo accounts (FR-045a); dev writes only on new throwaways.
5. **No app package** added, removed or swapped. Release tooling only as approved (fastlane,
   sentry_dart_plugin).
6. Workflows: actions pinned by full commit SHA with a `# vX.Y.Z` comment; `ci.yml` never references
   a release secret (FR-042).
7. PROVISIONAL code keeps its `PROVISIONAL (spec NNN R<n>)` mark until its audit item is resolved; the
   mark and the audit item change in the same task.
8. **Implementation is delegated** to Sonnet 5.5 sub-agents (high effort), as the memory note
   `delegate-implementation-to-subagents` says; parallel agents run only their own tests with `-j 1`,
   no Gradle builds, never `git stash`/`checkout`/`reset`. The lead reviews and corrects, runs the full
   checks and builds between waves, and ticks the task. Nothing is committed unless Maro asks.

---

## Phase 1: Setup

**Purpose**: rules, outside requests and tooling skeletons that every story needs.

- [X] T001 Apply CLAUDE.md v1.19 exactly as approved in research R21 (§3 release tooling, §6 crash
  reports without install id/location and sessions off, §13 release command + the note that local
  prod `build appbundle`/`build ipa` need the signing keys, §15 row 010 "re-checks on prod the
  endpoints of 003–009 (no new ones)", changelog entry dated the day applied) in `CLAUDE.md`, then
  regenerate `.specify/memory/constitution.md` as 1.19.0 from it. Must be done before any prod capture.
  *Notes* (2026-12-15): applied as approved (R21): CLAUDE.md §3, §6, §13, §15 row 010 and a v1.19
  changelog entry; constitution 1.19.0 (release tooling in Principle II, Sentry in VI, the release
  command in XIII, roadmap row 010).
- [X] T002 Write `specs/010-release-readiness/outside-requests.md` from research R20 and R25: one row
  per request with owner, the exact ask (e.g. "App ID com.abeereducation.applyuni: enable Push
  Notifications and Sign in with Apple"), why, lead time, status, date asked/answered. Include: Apple
  org access and API key (App Manager), App Store Connect app record (bundle id, SKU, primary language
  English), Distribution certificate from our CSR + App Store profile "ApplyUni AppStore", Team ID, EU
  trader declaration, push key in both Firebase projects, Play account type and record, Play service
  account (this app only), prod Firebase steps in R25's order, the privacy and deletion pages (with
  `privacy-facts.md` attached once T009 is done), the backend items (flag demo accounts; what deletion
  removes; document access by storage id; merged note items 1, 2, 5, 6, 11, 12; 007's prod
  `Documents/*`), testers (iOS + Android) and their dates, third-party content rights, encryption
  confirmation, demo-account mailbox. Maro sends it.
  *Notes* (2026-12-15): 53 requests (OR-01–OR-53) in seven sections, with "Never send" and "Order
  that matters" (R25). The review contact is role-based (OR-07). Tester dates and the minutes figure
  are left to fill. Maro sends it.
- [X] T003 [P] Add to `.gitignore`: `fastlane/metadata/review_information/demo_user.txt`,
  `fastlane/metadata/review_information/demo_password.txt`, `fastlane/report.xml`,
  `fastlane/README.md`, `*.p12`, `*.mobileprovision`, `*.jks`, `*.keystore`, `*.p8`,
  `play-service-account*.json`, `vendor/bundle/`.
  *Notes* (2026-12-15): appended in three commented groups; no tracked file is hidden; `Gemfile`,
  `Gemfile.lock` and `fastlane/` files stay committable (`git check-ignore` checked).
- [X] T004 [P] Create `Gemfile` (`source "https://rubygems.org"`, `gem "fastlane", "2.243.0"`) and
  `fastlane/Appfile` (`app_identifier "com.abeereducation.applyuni"`, `package_name
  "com.abeereducation.applyuni"`; no Apple ID, no team secrets). `Gemfile.lock` comes from the first
  dry run (T036), because Ruby isn't installed on this machine.
  *Notes* (2026-12-15): `Gemfile` pins fastlane 2.243.0; `fastlane/Appfile` holds the two identifiers
  only. No `Gemfile.lock` yet (no Ruby here; T036).
- [x] T005 **Maro**: check Settings → Billing → Actions (remaining macOS minutes) and record the figure
  in `specs/010-release-readiness/outside-requests.md` (R19).
  *Notes* (2026-12-15): Maro chose "skip for now". Left open; OR-44 has the figure as "to fill", and
  T036 records the first dry run's real minutes.
  *Notes* (2026-12-18): closed without a figure — Maro made the repository public, so GitHub-hosted
  runners cost no minutes (OR-44, A-125).

**Checkpoint**: v1.19 in force; requests sent; skeleton files exist.

---

## Phase 2: Foundational

**Purpose**: the audit's backbone, the privacy facts every store answer comes from, and the R8 check
that could change code everyone builds on.

- [X] T006 Create `specs/010-release-readiness/release-audit.md` per AF: header with empty sign-off
  lines, summary, one table per area with columns `id | source | description | owner | status |
  evidence | signoff`, "Known limitations in 1.0", "Store rule re-check". Seed it with every line of
  spec.md's "Release audit seed", every PROVISIONAL mark (grouped one item per reading, each naming
  its files), the code audit of 2026-12-15 (debug signing, empty-DSN not refused, biometric
  permissions, native Sentry ids, sessions, prod Google client missing, navy launch screen, icons
  without monochrome/dark/tinted, no `PrivacyInfo.xcprivacy`, no encryption key), stale documents
  (004–006 blockers cleared by §15; 008's two R2 marks), the free-plan residual risk (FR-042), the
  ITMS-90111 check, 16 KB, R8 shrinking, Xcode 26.6, the year-end encryption report (Abeer), third-party
  content rights, the EU trader declaration, Maro's open reviews (002 T102, 003 T077, 005 T075, 004
  SC-006, the artwork). Rules from DM: "`accepted` without `signoff` is invalid"; statuses only
  `resolved` · `accepted` · `open-blocks` · `open-no-block`. Pre-accepted items (FR-002a: push message,
  status notification, mark-read reply, "students only" text) start as `accepted`, signoff "Maro,
  2026-12-15", each with its limitation sentence.
  *Notes* (2026-12-15): 149 rows seeded (A-001–A-149), 11 tables, Known limitations and Store
  rule re-check sections; ids frozen and edited by hand since. Later rows A-150 onward added in this
  phase (Firebase user record, sharing with universities, D4 budget, T010 findings).
- [X] T007 Write `tool/check_provisional_audit.dart` with `test/tool/check_provisional_audit_test.dart`:
  collect every case-insensitive `PROVISIONAL` in `lib/`, `ios/`, `android/`, `test/fixtures/`
  (excluding `*.g.dart`, `*.freezed.dart`, generated l10n) and fail unless each file path appears in
  `specs/010-release-readiness/release-audit.md`; also fail on an `accepted` row with an empty signoff
  (AF "Checks"). Output names file and line. Add a step running it to the `checks` job in
  `.github/workflows/ci.yml` (no secrets).
  *Notes* (2026-12-15): `tool/check_provisional_audit.dart` + 20 tests; a file counts as listed only
  in a row of an audit table (id/status/signoff header); unsigned `accepted`/`open-no-block` rows fail.
  CI step added to `checks`. On the real repo: 44 files, all listed.
- [X] T008 Remove the two stale 008 R2 marks (list shape captured 2026-12-05) in
  `lib/features/notifications/domain/entities/app_notification.dart` and
  `lib/features/notifications/data/repositories/notifications_repository_impl.dart`; mark the item
  `resolved` in `release-audit.md` with the capture as evidence. Note the stale 004–006 statements in
  the audit (FR-008) without rewriting those specs.
  *Notes* (2026-12-15): the two 008 R2 marks reworded to the captured fact (2026-12-05); A-014
  resolved. 562 notifications tests green.
- [X] T009 [P] Write `specs/010-release-readiness/privacy-facts.md` from research R15 (DM fields `data`,
  `purpose`, `destination`, `linked`, `retention`, `deletion`, `store_mapping`), plus a section "What
  Abeer's pages must say" for the privacy policy (FR-019: account details, documents, applications,
  push address, crash data without ids or location, Google/Apple sign-in, contact messages, where
  stored incl. the file storage, retention, deletion, audience 16+, no tracking/ads) and for the
  deletion-request page (FR-020 + Play: names "ApplyUni" / Abeer Education as on the listing, an easy
  request path, what is deleted and what is kept and for how long). Retention cells that wait on the
  backend say so.
  *Notes* (2026-12-15): 14 rows checked against the code; found the Firebase Auth user record (never
  deleted; A-150), country code and file names sent, session details on the phone, Play "Messages"
  and "App activity" types, and that documents and applications go to universities (A-151).
  Ten open questions in section 7.
- [X] T010 R22 release-mode shrinking check. **Waits on:** Maro's OK for the dev budget (Google sign-ins,
  ≤ 3 dev test pushes, 1 upload, 1 deletion, one new throwaway). Build a **dev-flavor release** APK, run
  QS2's list on the emulator (Google sign-in, sign out/in, push background + cold start + foreground
  banner, photo and PDF upload, PDF preview, account deletion). Any stripped class → keep rules in
  `android/app/proguard-rules.pro` (referenced from `android/app/build.gradle.kts`), rebuild, repeat.
  Record results in `specs/010-release-readiness/release-audit.md` (R8 item). Close the emulator after
  (memory `emulator-lifecycle`).
  *Notes* (2026-12-15): passed on the emulator with a dev release APK (x64): Google sign-in and
  account creation, notifications permission, photo-picker passport and Files PDF uploads, PDF
  preview (secure flag), pushes in background, foreground banner and cold start (5 dev pushes;
  Maro raised the budget from 3), deletion with a Google proof. No keep rules needed. Findings
  added to the audit (A.4 status copy, secure-storage log line, image decode errors, a log re-scan,
  force-stopped apps get no push). Throwaway #38 created and deleted; emulator closed.
- [X] T011 Write `specs/010-release-readiness/prod-capture-plan.md` from QS6 and R17: every prod request
  (read-only first, then each writing flow once), account used, expected writes, total budget (≈ 3
  uploads, 1 delete, 1 send, 1 account created and deleted, Wishlist add/remove, 1 mark-read, Google
  sign-in/link on Android), fixture name per reply (`test/fixtures/api/<feature>/prod_*.json`). **Maro
  approves the plan and budget** before T013.
  *Notes* (2026-12-15): `prod-capture-plan.md` approved by Maro with D1 (third throwaway), D2
  (observation as evidence), D3 (two universities), D4 (second budget for testers later), D5 (one
  contact message): 16 record-changing writes, 25 reads.

**Checkpoint**: audit seeded and enforced by a check; privacy facts ready for Abeer and the stores;
release-mode builds proven on the emulator.

---

## Phase 3: User Story 1 — Nothing open goes to the stores unseen (Priority: P1) 🎯 MVP

**Goal**: every open item has a status, owner and evidence or Maro's sign-off; prod is proven to serve
what the app always shows.

**Independent Test**: open `release-audit.md` — every seed item and every PROVISIONAL mark appears with a
status and owner (`tool/check_provisional_audit.dart` passes); zero `open-blocks` at submission.

- [X] T012 [US1] FR-008a document-access check on dev. **Waits on:** Maro's OK (one new dev throwaway,
  1 upload, a few GETs on that throwaway's own file only, and with a second throwaway's session).
  Request the uploaded file by its storage id/URL without a session and with the other session;
  record status codes (no ids or URLs in the repo) in `specs/010-release-readiness/release-audit.md`;
  add the result to the backend note (T016); **Maro decides** blocking or not, dated.
  *Notes* (2026-12-16): run on dev with throwaways #39/#40 (1 upload, GETs). The app route is private (401 without a session, 404 for another student), but the file opens from Google Drive by its `driveId` with no session at all. Recorded in A-080 (`open-blocks`) and the backend note item 3; **Maro's decision is deferred to the end of the run**.

- [X] T013 [US1] Prod captures, read-only part of `prod-capture-plan.md`. **Waits on:** T001, T011
  approval, demo accounts flagged and created (T046). Save each reply under
  `test/fixtures/api/<feature>/prod_*.json` (masked, no personal data) with a parsing test next to the
  existing ones (e.g. `test/features/catalogue/data/models/*_test.dart`); count programmes and
  universities for the Welcome figures (T030). Any difference from dev → its own audit item.
  *Notes* (2026-12-16): **partial** — no-session rows A1–A12 and A18 done (13 GETs + 1 spare `programs?department=1`), 9 prod fixtures with parsing tests; documents and application routes exist on prod (401), Countries needs a session, departments 40 on prod vs 158 on dev (A-158). Rows A13–A17 wait on the flagged demo accounts (T046).
  *Notes* (2026-12-22): rows A13–A17 done with the main demo account (A17: Countries with a session, identical to dev); prod fixtures and parsing tests added. Read-only part complete.

- [ ] T014 [US1] Prod captures, writing flows once each, within the approved budget: Wishlist add/remove,
  document upload/download/delete, one application, one mark-read on the demo account's own
  notification, account creation and deletion with the disposable account, Google sign-in/link on a
  Play-installed Android build (after T028). Fixtures + parsing tests as T013. Credentials in mode-600
  files outside the repo, shredded after.
  *Notes* (2026-12-22): **partial** — B1–B13, B16, B17 and A19–A25 done by script on prod (all 200; 3 uploads, 1 delete, 1 application, 3 saves + 1 remove, 1 mark-read, 1 contact message, 2 accounts); 16 prod fixtures with parsing tests. Left: B14/B15 (app sign-in/out on a Play build), B18–B25 (throwaway, Google link and deletion), which need a Play-installed build and an email that is a Google account (A-024, A-026).
- [ ] T015 [US1] For each capture that answers a PROVISIONAL reading (mark-read reply, push payload,
  status notification, `createdAt` zone, "students only", documents `mine_empty_200`/`mine_prod_404`,
  saved `program: null`, FR-015's envelope shapes, Connect with a session): update the DTO/mapper and
  its tests in the feature's `data/` folder, remove the `PROVISIONAL` mark and fixture suffix, and set
  the audit item `resolved` with the fixture as evidence. Items with no capture stay `accepted`
  (FR-002a) or `open-blocks` (time zone, prod captures).
- [X] T016 [US1] Write `docs/backend-note-2026-12-NN.md` (date of writing): what 010 still needs —
  flagging the demo accounts, what deletion removes (blocks the deletion page), document access result
  (T012), merged note items 1, 2, 5, 6, 11, 12, 007's prod `Documents/*` and whether prod refuses an
  application without documents, the notification time zone. No personal data, tokens or addresses.
  Maro sends it; link it from `outside-requests.md`.
  *Notes* (2026-12-16): `docs/backend-note-2026-12-16.md`, seven items (demo-account flags, what deletion removes, Drive access, merged items 1/2/5/6/11/12, prod `Documents/*`, `createdAt` zone, the Firebase user record); linked from OR-32–OR-41 and new OR-54. Maro sends it.

- [X] T017 [US1] **Maro**: decide each of his open reviews in `release-audit.md` — 002 T102 gallery,
  003 T077 auth screens/strings, 005 T075 frames/strings/decisions, 004 SC-006 stopwatch, the release
  artwork — either done (date) or accepted as is (date).
  *Notes* (2026-12-17): Maro approved all of them on 2026-12-17 (gallery, auth screens, discovery frames, SC-006, release artwork; A-044 to A-048 resolved) and accepted the unseen error shapes (A-001).
- [X] T018 [US1] Fill "Known limitations in 1.0" in `release-audit.md` (FR-007): at least no application
  status, no profile editing, a signed-out phone may still get pushes, uploads stop when the app
  closes, push address refreshes only at sign-in, Apple sign-in on iPhone only, phones only (iPads run
  the iPhone layout), Android native frames unreadable in Sentry, no crash-free-session figures, long
  waits on sign-in/creation (up to 60 s), guests can't send the contact form, server data shown as
  sent, and the pre-accepted backend items if still uncaptured. One plain sentence each.

**Checkpoint**: the audit is complete and enforced; prod is captured; only outside items remain open.

---

## Phase 4: User Story 2 — The store build is the real Apply Uni (Priority: P1)

**Goal**: name, artwork, version, prod config, signing, permissions, privacy settings and crash reporting
are store-ready.

**Independent Test**: QS1 and QS3 — a prod release build refuses the debug key and an empty DSN; the
merged manifest has only the approved permissions; the installed prod build shows the new icon and
white launch screen with no flash; no dev route opens.
  *Notes* (2026-12-16): the section already held every listed limitation with its row; A-157 added as "pending Maro's decision".

- [X] T019 [P] [US2] Write `tool/place_release_art.py` (Python 3 + Pillow, run locally; inputs from
  `docs/design/release/` per its README) and run it to write: Android `mipmap-*/ic_launcher.png`,
  `ic_launcher_foreground.png`, new `ic_launcher_monochrome.png` per density, the `<monochrome
  android:drawable="@mipmap/ic_launcher_monochrome"/>` line in
  `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`, `splash_logo.png` and `splash_icon.png`
  per density; set `splash_background` to white in `android/app/src/main/res/values/colors.xml` and keep
  `values-v31/styles.xml` / `values-night-v31/styles.xml` / `drawable*/launch_background.xml` in step
  (Android 12+ shows the feather on white). Commit the generated PNGs.
  *Notes* (2026-12-16): `tool/place_release_art.py` (Pillow, idempotent, self-checking sizes); legacy, foreground and new monochrome mipmaps; `splash_background` white; `values-night/styles.xml` parents moved to light (a black night window broke light-only). No flavor icons. On-device look checked in T058.
- [X] T020 [P] [US2] With the same script, write iOS `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
  (1024 any without alpha, dark, tinted, with `Contents.json` appearance entries copied from an
  Xcode-made catalog) and `LaunchImage.imageset/` (200/400/600 px); set
  `ios/Runner/Base.lproj/LaunchScreen.storyboard` background to white.
  *Notes* (2026-12-16): AppIcon 1024 any (RGB, no alpha) + dark + tinted in single-size `Contents.json`; the 15 old per-size icons removed; LaunchImage 200/400/600; storyboard background white. Proven in the iOS archive (T040) and by the iOS tester.
- [X] T021 [P] [US2] Re-export the Welcome logo at 1×/2×/3× from `docs/design/brand/` (the 560 px mark /
  lockups) into `assets/images/brand/` (same file names, so no code change); update affected goldens
  under `test/goldens/` (Linux) and check the Welcome screen still matches A.1.
  *Notes* (2026-12-16): lockup re-exported at 140/280/420 px and the mark at 160/320/480 (new 2x/3x) from `docs/design/brand/` (LANCZOS, no upscaling); 27 goldens regenerated; the first Welcome golden now precaches its images (it was blank at HEAD).
- [X] T022 [US2] Release signing for Android in `android/app/build.gradle.kts` (R4): a `release` signing
  config from env `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD`; the **prod** release variant fails the build with a clear message when the
  keystore env is missing; dev keeps debug signing. Prove QS1.4 (prod refused) and QS1.5 (dev builds);
  record in the audit.
  *Notes* (2026-12-16): `release` signing config from the four env vars, assigned per variant; a prod release task graph without them fails naming the missing ones (QS1.4 proven); with a key the prod AAB is signed by it (throwaway key); dev release keeps the debug cert (QS1.5, apksigner).
- [X] T023 [US2] Permissions (R9): confirm which dependency brings `androidx.biometric`
  (`./gradlew :app:dependencies`), add `<uses-permission android:name="android.permission.USE_BIOMETRIC"
  tools:node="remove"/>` and the same for `USE_FINGERPRINT` in `android/app/src/main/AndroidManifest.xml`;
  write `tool/check_android_permissions.sh` (merged manifest vs `tool/android_permissions_allowed.txt`:
  INTERNET, ACCESS_NETWORK_STATE, WAKE_LOCK, POST_NOTIFICATIONS, VIBRATE, c2dm RECEIVE,
  READ_GSERVICES, the androidx dynamic-receiver permission) with a test fixture run in
  `test/tool/check_android_permissions_test.sh` or documented manual proof (QS1.6). Check flutter_secure_storage
  still works (T010's flows).
  *Notes* (2026-12-16): biometric comes from `androidx.credentials` (google_sign_in_android 7.2.11, firebase-auth 25), not flutter_secure_storage; both permissions removed; `tool/check_android_permissions.sh` + allowed list + shell test; merged prod and dev release manifests: 8 permissions, all allowed (QS1.6). Google sign-in re-checked in T058.
- [X] T024 [P] [US2] iOS settings (R10) in `ios/Runner/Info.plist`: `ITSAppUsesNonExemptEncryption` =
  `NO`, `CFBundleLocalizations` = `en`, `ar`; create `ios/Runner/PrivacyInfo.xcprivacy`
  (`NSPrivacyTracking` false, no tracking domains, collected data types matching `privacy-facts.md`,
  accessed APIs UserDefaults `CA92.1`, FileTimestamp `C617.1` (+ `3B52.1` if picker files' dates/sizes
  are read)) and add it to the Runner target's resources in `ios/Runner.xcodeproj/project.pbxproj`.
  Proven by the iOS dry run (T040) and Apple's mail after the first upload (T042).
  *Notes* (2026-12-16): Info.plist keys, `PrivacyInfo.xcprivacy` (linked: name, email, phone, photos, other content, support, user id, device id; not linked: crash and performance data; APIs CA92.1, C617.1, 3B52.1 for picker file size) added to the Runner target in the pbxproj. Proof waits on the iOS archive (T040) and Apple's mail (T042).
- [X] T025 [US2] Sentry without install id, location or sessions (R7, FR-016) in `lib/app/bootstrap.dart`
  and `lib/core/logging/sentry_scrubber.dart`: `enableAutoSessionTracking = false`; scrubber drops
  `contexts.device.id` and any `geo`; set the native SDKs' before-send/option where sentry_flutter
  9.30.x exposes it (document what it can't reach in the audit). Tests in
  `test/core/logging/sentry_scrubber_test.dart` and `test/app/bootstrap_test.dart` (or the existing
  bootstrap test file). **Maro**: turn off geo enrichment / keep "Prevent storing IP addresses" in the
  Sentry project settings; record in the audit.
  *Notes* (2026-12-16): sessions off (forwarded to both native SDKs); scrubber drops device id, `device_unique_identifier`, app hash, user. Native crash events can't be reached from Dart in 9.30.1: **Maro** adds Sentry server-side scrubbing (`$user.id`, `$device.id`, `$user.geo.*`), keeps IP storage off and geo enrichment off; proven in T043.
- [X] T026 [US2] Refuse an empty crash key (FR-013): in `lib/core/config/env.dart` a prod **release**
  build with an empty `SENTRY_DSN` fails validation with a clear message (dev and prod debug/profile
  unchanged); tests in `test/core/config/env_test.dart`. The release workflow also asserts it (T035).
  *Notes* (2026-12-16): `Env.fromMap(isRelease:)` refuses an empty or missing `SENTRY_DSN` for prod release; tests for every mode. The workflow assert comes with T035.
- [X] T027 [US2] Crash-test switch (plan approval, SC-007): `const bool.fromEnvironment('APPLYUNI_CRASH_TEST')`
  in `lib/core/config/` that, only when true, shows the existing test-error button and a native-crash
  action in the prod Profile (`lib/features/profile/presentation/pages/profile_page.dart` and
  `lib/core/widgets/test_error_button.dart`); default false compiles it out. Tests for both values; check
  after a store build that the button's strings are absent from `libapp.so` (record in the audit).
  *Notes* (2026-12-16): `kCrashTestBuild` (`APPLYUNI_CRASH_TEST`), `NativeCrashButton` (`SentryFlutter.nativeCrash`), both shown on prod only when the flag is true; in the prod release AAB's arm64 `libapp.so` "Crash natively" and "Send test error" occur 0 times.
- [X] T028 [US2] Prod Firebase values, R25 steps 1–2. **Waits on:** Maro (Google enabled on
  `abeer-applyuni`, linking as on dev, the upload key's SHA from T038, Apple setup when access exists).
  Replace `android/app/src/prod/google-services.json` and `ios/config/prod/GoogleService-Info.plist`
  with Maro's downloads; set the real `GOOGLE_REVERSED_CLIENT_ID` in `ios/Flutter/Release-prod.xcconfig`,
  `Debug-prod.xcconfig`, `Profile-prod.xcconfig` and remove the PROVISIONAL comment lines from those and
  from `ios/Flutter/Debug.xcconfig` and `Release.xcconfig`; resolve `firebase_social_auth_service.dart:295`'s
  R6 mark if the default client works on prod. Audit items updated.
  *Notes* (2026-12-17): **partial** — Maro chose "Claude via gcloud": the upload key's SHAs are on the prod Android app; prod has no Firebase Authentication yet, and enabling Google sign-in needs one Firebase console click by Maro (Authentication, Get started, Google, Enable); then Claude fetches the config files (A-128).
  *Notes* (2026-12-17, later): done except what belongs to T029 — Maro enabled Google on `abeer-applyuni`; the fresh prod configs (downloaded 2026-12-17) replace `android/app/src/prod/google-services.json` (now an Android OAuth client with the upload key's hash and a web client, type 3, so `default_web_client_id` is generated as on dev) and `ios/config/prod/GoogleService-Info.plist` (adds `CLIENT_ID`, `REVERSED_CLIENT_ID`, `ANDROID_CLIENT_ID`; nothing else changed). The real `GOOGLE_REVERSED_CLIENT_ID` is in the five prod xcconfigs (placeholder and PROVISIONAL lines removed); the R6 mark in `firebase_social_auth_service.dart` is replaced by a plain comment. A-012 and A-013 resolved. Still open: the Play app-signing key's SHA and a device check of Google sign-in on a Play-installed build (T029); the iPhone check (A-025, A-035).
- [ ] T029 [US2] R25 step 4 after the first Play upload (T039): Maro adds the **app signing key's**
  SHA-1/SHA-256 to the prod Android app; replace `android/app/src/prod/google-services.json` again with
  the new download; Google sign-in checked on the Play-installed internal build (part of T014).
- [X] T030 [US2] Welcome figures (R24): from T013's counts, set rounded figures in `welcomeTitle` /
  `welcomeBody` (and `welcomeLocation` if the catalogue isn't Malaysia-only) in `lib/l10n/app_en.arb` and
  `lib/l10n/app_ar.arb` (Western digits, `intl` formatting where the text is built); regenerate l10n;
  update goldens; **Maro approves** the EN/AR copy. Resolve 003's "synced across your devices" item as
  true since 006.
  *Notes* (2026-12-16): **partial** — counts 2,565 / 28 (Malaysia only); EN "2,500+ programmes in Malaysia…", AR "أكثر من 2,500 برنامج…", body and location unchanged; goldens updated. **Maro's approval of the EN/AR copy is deferred to the end.**
  *Notes* (2026-12-17): Maro approved the EN and AR copy (A-050, A-062 resolved).
- [X] T031 [US2] Store ids (R12) in `lib/core/config/app_contacts.dart`: `playPackage =
  'com.abeereducation.applyuni'` now; `appStoreId` = the numeric id once the App Store Connect record
  exists (**waits on:** Abeer/Maro). Extend `test/core/config/app_contacts_test.dart` (or the Settings
  Rate tests) for the real values.
  *Notes* (2026-12-16): **partial** — `playPackage` = `com.abeereducation.applyuni` (Rate shows on Android; tests updated); `appStoreId` waits on the App Store Connect record.
  *Notes* (2026-12-17): done — Abeer's live App Store app "Applyuni" is what the iOS app updates (A-164), so `AppContacts.defaultAppStoreId` = `6757854719`; Rate now shows on iPhone too; the tests (`app_contacts_test.dart`, `store_link_test.dart`, `about_section_test.dart`) are updated.
- [X] T032 [US2] iOS manual signing settings (R3). **Waits on:** the Team ID and profile name from Abeer.
  In `ios/Flutter/Release-prod.xcconfig`: `DEVELOPMENT_TEAM`, `CODE_SIGN_STYLE = Manual`,
  `CODE_SIGN_IDENTITY = Apple Distribution`, `PROVISIONING_PROFILE_SPECIFIER = ApplyUni AppStore`; create
  `ios/ExportOptions.plist` (`method` `app-store-connect`, `teamID`, `signingStyle` `manual`,
  `signingCertificate` `Apple Distribution`, `provisioningProfiles` {`com.abeereducation.applyuni`:
  `ApplyUni AppStore`}, `destination` `export`, `uploadSymbols` true). Dev and Debug/Profile configs
  unchanged.
  *Notes* (2026-12-16): done without waiting for the Team ID: `ios/ExportOptions.plist` carries `__APPLE_TEAM_ID__` and `Release-prod.xcconfig` the manual-signing lines; the release job fills the team from the repo variable `APPLE_TEAM_ID` in the runner only (lead decision; the id never needs a commit). Proven by the first signed dry run (T040).

**Checkpoint**: QS1 and QS3 pass on Android; iOS proven by the dry runs in US6.

---

## Phase 5: User Story 6 — One action ships a release (Priority: P2)

**Goal**: a version tag builds, signs, symbolicates and uploads both apps; dry runs prove it before any
upload.

**Independent Test**: QS4 — dry runs on the branch, the first Play upload from a dry-run AAB, a refused
`v0.0.1`, then `v2.0.0` lands in TestFlight and as a Play draft with symbols in Sentry.

- [X] T033 [P] [US6] Write `fastlane/Fastfile` per RW: lane `ios release` (`setup_ci`,
  `app_store_connect_api_key` from env with `is_key_content_base64`, `upload_to_testflight` with
  `skip_waiting_for_build_processing`, then `upload_to_app_store` with `metadata_path`,
  `screenshots_path`, `overwrite_screenshots`, `precheck_include_in_app_purchases: false`,
  `submit_for_review` = review flag, `automatic_release: false`, `force: true`); lane `android release`
  (`upload_to_play_store` with `json_key_data`, `aab`, `metadata_path: fastlane/metadata/android`,
  track `internal` + `release_status: draft` by default, `production` + `completed` when review; refuses
  review on a personal account before its closed test ends, via an env flag `PLAY_PRODUCTION_ALLOWED`);
  lanes read only env vars, never files with secrets.
  *Notes* (2026-12-16): lanes `ios release/submit/metadata`, `android release/promote/metadata`, env vars only; a plain tag doesn't wait for Apple processing (attach the build by hand, QS4.7), a review waits; Play production refused until `PLAY_PRODUCTION_ALLOWED`. First parsed by the dry run (`fastlane lanes`).
- [X] T034 [P] [US6] Write `tool/check_store_metadata.dart` with `test/tool/check_store_metadata_test.dart`
  per SM: App Store name 2–30, subtitle ≤ 30, keywords "≤ **100 bytes** UTF-8", promotional text ≤ 170,
  description ≤ 4000, release notes ≤ 4000, URLs `https://`; Play title ≤ 30, short description ≤ 80,
  full description ≤ 4000, changelog ≤ 500; required files per locale (`en-GB`, `ar-SA`; `en-US`, `ar`);
  images: App Store screenshots 1320 × 2868 or 1206 × 2622, Play phone screenshots exactly 9:16 with each
  side 320–3840 px, 2–8 per locale, feature graphic 1024 × 500, icon 512 × 512, **no alpha** where SM
  says so. Messages name store, locale, field, length. Add a step to `ci.yml`'s `checks` job.
  *Notes* (2026-12-16): `tool/check_store_metadata.dart` (default for CI, `--strict` for uploads; limits in code points, keywords in bytes; PNG sizes and alpha read from the file) + 54 tests; CI step added.
- [X] T035 [US6] Write `.github/workflows/release.yml` per RW: triggers (tags `v[0-9]+.[0-9]+.[0-9]+`
  and `-review`, `workflow_dispatch` `dry_run`, and the **temporary** `push: branches:
  [010-release-readiness]` that forces dry run, R26); `permissions: contents: read, actions: read`;
  `concurrency: release` without cancel; jobs `prepare` (version = pubspec, green CI run on the commit
  with polling up to 90 min, `provisional` refusal for uploads / warning for dry runs, T007 and T034
  checks, `has_play`), `android` (env from `PROD_ENV_JSON` with asserts, keystore decode, build number
  = `prepare`'s minutes since 2026-12-01 UTC plus run attempt minus one (one number per run), `flutter build appbundle … --obfuscate
  --split-debug-info … --save-obfuscation-map …`, signer SHA-256 = `vars.UPLOAD_CERT_SHA256`, 16 KB
  alignment check over every `.so`, T023's permission check, `sentry_dart_plugin` 3.7.0 upload with
  `SENTRY_RELEASE=com.abeereducation.applyuni@<version>+<build>` and `SENTRY_DIST=<build>`, build-number
  guard vs Play, `bundle exec fastlane android release` unless dry run or no Play), `ios` (`macos-26`,
  `xcode-select` Xcode 26.6, `timeout-minutes: 90`, keychain import, pre-flight expiry > 14 days and
  entitlements check, `flutter build ipa … --export-options-plist=ios/ExportOptions.plist`, symbols +
  dSYMs upload, guard vs TestFlight, demo files from secrets, `bundle exec fastlane ios release` unless
  dry run; with no iOS secrets it builds an **unsigned** Release-prod archive and says so), `report`
  (job summary, skipped reasons). Every refusal message as RW's table. All actions SHA-pinned; symbols
  and (dry run) AAB/IPA as private artifacts. Gemfile.lock: if absent, the job runs `bundle lock` and
  uploads it as an artifact.
  *Notes* (2026-12-16): `release.yml` per RW (actionlint clean). Lead decisions: the iOS job runs on a branch push only with `[release-ios]` in the commit message (macOS minutes); a dry run without secrets signs Android with a throwaway key (artifact marked NOT-UPLOADABLE) and builds an unsigned iOS archive; dispatch input `crash_test` (T043); dispatch with `dry_run=false` refused (uploads only from tags); CI also runs on the temporary branch push so the green-CI gate holds for dry runs (both temporary triggers removed in T062).
- [X] T036 [US6] First branch dry run (QS4.1), before any signing secret: push the branch; the run builds
  an AAB (refused: no keystore, as designed) and an unsigned iOS archive; download the `Gemfile.lock`
  artifact and commit it; record the run's macOS and Linux minutes in
  `specs/010-release-readiness/outside-requests.md`.
  *Notes* (2026-12-16): dry run 1 on `36dc389` ([release-ios]), all jobs green: CI gate passed, prod AAB signed with a throwaway key (artifact NOT-UPLOADABLE, per the Phase 5 design instead of a refusal), signer, 16 KB and permission checks passed; unsigned iOS prod archive built, privacy manifest and entitlements checked; symbols kept; uploads skipped. `Gemfile.lock` (fastlane 2.243.0, Linux and macOS platforms) committed; minutes in OR-44.
- [X] T037 [P] [US6] Write `.github/workflows/submit-review.yml` (`workflow_dispatch` input
  `build_number`; App Store `upload_to_app_store` with `skip_binary_upload`, `build_number`,
  `submit_for_review: true`; Play: promote the draft release of that version code) and
  `.github/workflows/README.md` (FR-045): every secret and variable (DM list) with owner, expiry and how
  to rotate (yearly iOS certificate and profile), how to re-run a failed release, how to add a store
  language, how to make a crash-test build, the first-upload and R25 order.
  *Notes* (2026-12-16): `submit-review.yml` (inputs validated, passed through env) and `.github/workflows/README.md` (secrets/variables incl. `APPLE_TEAM_ID`, `PLAY_PRODUCTION_ALLOWED`, rotation, first Play upload, R25 order, crash-test builds).
- [ ] T038 [US6] **Maro**: create the upload keystore (R4: RSA 2048, validity 10 000 days, backed up
  outside the repo), add secrets `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD`, `PROD_ENV_JSON`, `SENTRY_AUTH_TOKEN` and variables `UPLOAD_CERT_SHA256`,
  `SENTRY_ORG`, `SENTRY_PROJECT`; then a dry run (QS4.2): signed AAB, fingerprint, 16 KB and permission
  checks pass, symbols in Sentry under the right release. Record in the audit.
  *Notes* (2026-12-17): **partial** — Maro chose "Claude makes it": the upload keystore is in `~/Projects/apply_uni/release-keys/` (mode 700, outside the repo) with a README of `gh secret set` commands; its SHA-1/SHA-256 are registered on prod Firebase. Maro backs it up, adds the secrets, then a signed dry run (Run workflow on `dev`).
- [ ] T039 [US6] **Maro**: the manual first Play upload (QS4.3, R25 step 3). **Waits on:** the Play
  account and app record. Upload T038's dry-run AAB (never a local or debug-signed one) to Internal
  testing; then T029.
- [ ] T040 [US6] iOS signing secrets (R3). **Waits on:** Abeer Admin. Claude makes the CSR with OpenSSL
  (key kept in a mode-600 file outside the repo, handed to Maro, then shredded); Abeer creates the
  certificate and profile; Maro adds `IOS_DIST_CERT_P12`, `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE`,
  `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `REVIEW_DEMO_USER`, `REVIEW_DEMO_PASSWORD`; dry run
  (QS4.4): signed IPA, expiry dates shown, privacy report clean or gaps listed in the audit.
  *Notes* (2026-12-17): **partial** — CSR made (`ios-dist.csr`, key kept mode 600 in the same folder); Abeer's Apple admin creates the certificate, profile and API key for CI (Maro, 2026-12-17). Messages in `outside-messages.md`.
  *Notes* (2026-12-17, later): **secrets set, dry run left** — Maro gave admin access and Claude did the Apple side (A-164): certificate (expires 2027-12-17), profile "ApplyUni AppStore" for `com.abeerEducation`, API key "ApplyUni CI", and the GitHub secrets `IOS_DIST_CERT_P12`, `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` and variable `APPLE_TEAM_ID`. `REVIEW_DEMO_USER` and `REVIEW_DEMO_PASSWORD` are not covered here. The iOS prod bundle id in the repo is now `com.abeerEducation` (xcconfigs, `ExportOptions.plist`, `fastlane/Appfile`, `release.yml`'s `IOS_BUNDLE_ID`) and the prod `GoogleService-Info.plist` is the new Firebase iOS app's. Left: the signed iOS dry run (QS4.4; GitHub Actions billing must be fixed first) and ticking this task.
  *Notes* (2026-12-18): **signed iOS dry run passed** on `dev` (`b287702`, release run 50315054744): signed IPA (Apple Distribution, manual), certificate and profile expire 2027-12-17, push and Sign in with Apple entitlements present, privacy manifest check passed. `--strict` listings warned (missing `privacy_url.txt` for en-GB and ar-SA, waiting on OR-02; Play screenshots, T054). Left for this task: `REVIEW_DEMO_USER` and `REVIEW_DEMO_PASSWORD` (T046). See A-129.
- [ ] T041 [US6] Refusal checks on the branch dry run and after merge: QS4.5 (`v0.0.1` refused, tag
  deleted), a listing field over its limit refused, a `provisional` value refused for an upload, a
  re-run getting a higher build number (QS4.8). Record each in the audit.
  *Notes* (2026-12-16, partial): QS4.8 passed: dry run 2 (`75bf2bc`) built 22171, and re-running only the Android job built 22172. Dry run 1 warned that the `provisional` xcconfig marks (T028) and the listings failing `--strict` would refuse an upload. Over-limit fields are refused by the metadata check's tests and `ci.yml`. QS4.5 (`v0.0.1`) is not run yet: it would be a fourth release run (Maro allowed three) and a tag push in upload mode, so it waits for Maro's go-ahead. See audit A-132.
- [ ] T042 [US6] After the PR merges and CI on `main` is green: tag `v2.0.0` (QS4.6) → TestFlight build
  and Play internal draft; **attach the build to version 2.0.0 in App Store Connect** without review (QS4.7,
  ITMS-90111) and check Apple's mail for ITMS-91053; record minutes used and both results in the audit.
  *Notes* (2026-12-17): the iOS app is an **update** of Abeer's live app (Apple ID 6757854719, bundle id `com.abeerEducation`, version 1.0.0, primary language English (U.K.)), so there is no new record to create. Attach the build to a new version **2.0.0** in App Store Connect; ITMS-90111 may not apply to an update, so check Apple's mail anyway. iOS texts are in `fastlane/metadata/en-GB/` (not `en-US`), so `deliver` does not add a second English localization. Left: everything in this task (it needs the merge, the billing fix and the run).
- [ ] T043 [US6] SC-007 and SC-004 proof (QS5): a crash-test build (`--dart-define=APPLYUNI_CRASH_TEST=true`
  from a dry run, internal testers only, never submitted, build number recorded); trigger a Dart error
  and a native crash on Android and iOS; check readable frames within 10 minutes and the raw events
  for no `device.id`, `user`, `geo`, IP, personal fields, and no session envelopes. Record in the audit.
  *Notes* (2026-12-20): Android half done (dry run 50610734975, build 27961, emulator, disposable prod account
  then deleted): readable Dart and native frames, no ids, geo, IP or personal fields, no sessions (A-058).
  The iOS half waits for the tester and Maro's choice of upload route.

**Checkpoint**: the pipeline is proven end to end; the release candidate exists.

---

## Phase 6: User Story 3 — Apple and Google approve it on the first try (Priority: P1)

**Goal**: every store requirement is met, answered truthfully and recorded.

**Independent Test**: `store-answers.md` traces every answer to `privacy-facts.md` or a decision; the
review notes' demo account works on prod; all links open (SC-008).

- [X] T044 [P] [US3] Write `specs/010-release-readiness/store-answers.md` (DM "Store answers"): App
  Privacy label (categories from R15, crash data not linked, no tracking), Play Data safety (types,
  purposes, collection vs sharing, encrypted in transit, deletion + web link), Apple age rating incl.
  Shared Location and Dating = none and the contact form per Apple's definitions, Play target audience
  16–17 and 18+, IARC content rating answers, ads / government / financial / health = no, encryption
  (exempt, `ITSAppUsesNonExemptEncryption` NO), EU trader (Abeer's details by reference, not copied),
  App access instructions (English), review notes text, availability (all territories), price (free),
  category Education.
  *Notes* (2026-12-16): 12 sections, every answer sourced. Drafts for Maro: Data safety "not shared" for applications/documents under Play's user-initiated-transfer exemption, conditional on Abeer (A-151); Apple age rating 4+ calculated with an override to 16+ (FR-026); crash data "not linked" depends on A-055/A-057.
- [ ] T045 [P] [US3] Write `fastlane/metadata/review_information/{first_name,last_name,phone_number,email_address,notes}.txt`
  (a **role-based** contact from Abeer, OR-07: team name, company phone in international format, a role
  mailbox — never a named employee's details in the repo; if Abeer can only give a person's, those files
  are written from secrets at run time like the demo files; notes in English per R23: sign in, Explore → programme →
  Apply, My documents, Saved/Compare, notifications, account deletion with the disposable account);
  `demo_user.txt`/`demo_password.txt` stay gitignored and are written by the workflow from secrets.
  *Notes* (2026-12-16): **partial** — `notes.txt` (English, no credentials; reviewers create their own account to try deletion — lead decision; "ApplyUni Review Two" goes only into Play's App access, entered by Maro). The four contact files wait on Abeer's role contact (OR-07).
- [X] T046 [US3] Demo accounts (R23). **Waits on:** the backend's flag and Maro's budget. Create the main
  and disposable prod accounts (`userType: 2`, names "ApplyUni Review" / "ApplyUni Review Two", emails on
  a domain Abeer controls), seed the main one (specimen passport, one attachment, one application, two
  saved programmes); passwords to GitHub secrets and Maro's password manager only. Record state in the
  audit (no credentials).
  *Notes* (2026-12-22): **done** by script on prod: "ApplyUni Review" and "ApplyUni Review Two" with Gmail plus addresses of Maro's mailbox (Maro, 2026-12-21; no Abeer mailboxes, no backend flag), main seeded (2 saved, specimen passport JPG + PDF, 1 application, Welcome read), `REVIEW_DEMO_USER`/`REVIEW_DEMO_PASSWORD` set. Maro reviews both before submitting. See A-096.
- [ ] T047 [US3] In-app policy links (FR-019a, R27). **Waits on:** Abeer's published pages. Update
  `lib/core/config/app_links.dart` (privacy policy and terms per language where both exist) and its
  tests `test/core/config/app_links_test.dart`; set `privacy_url.txt` in `fastlane/metadata/en-GB/` and
  `ar-SA/`.
- [ ] T048 [US3] **Abeer**: confirm the encryption answer, third-party content rights (university names,
  logos, photos), the EU trader declaration, and publish the privacy and deletion pages from
  `privacy-facts.md`. Record each confirmation and URL in `release-audit.md`.
- [ ] T049 [US3] **Maro**: enter `store-answers.md` in App Store Connect and Play Console (privacy label,
  Data safety, age rating, target audience, content rating, declarations, App access, deletion URL,
  availability, price); record date and who in `store-answers.md`.

**Checkpoint**: compliance complete and traceable.

---

## Phase 7: User Story 5 — A student understands the app from its store page (Priority: P2)

**Goal**: complete EN/AR listings with real screenshots, within limits, approved by Maro.

**Independent Test**: `tool/check_store_metadata.dart` passes; both consoles' previews show complete EN
and AR (RTL) listings with real screenshots and no personal data.

- [X] T050 [P] [US5] Draft the English listings (R13, SM, FR-031): `fastlane/metadata/en-GB/{name,subtitle,keywords,promotional_text,description,release_notes,support_url,marketing_url}.txt`,
  `fastlane/metadata/{copyright,primary_category}.txt` ("2026 Abeer Education", `EDUCATION`) and
  `fastlane/metadata/android/en-US/{title,short_description,full_description}.txt` +
  `changelogs/default.txt`; only 1.0 features, in the app's own words; limits pass.
  *Notes* (2026-12-16): EN App Store and Play texts, `copyright.txt`, `primary_category.txt`; support `https://applyuni.com/contact`, marketing `https://applyuni.com`; no status or data-deletion promises (A-153, A-150). `privacy_url.txt` waits on T047 (strict-only in the check).
- [X] T051 [P] [US5] Draft the Arabic listings: `fastlane/metadata/ar-SA/…` and
  `fastlane/metadata/android/ar/…`, same content, the app's Arabic terms, keywords within **100 bytes**;
  limits pass.
  *Notes* (2026-12-16): AR texts in the app's Arabic terms; keywords 97 bytes. "عبير للتعليم" as the Arabic company name is for Maro to confirm (T052).
- [ ] T052 [US5] **Maro** approves the EN and AR listings (FR-033); record the date in
  `specs/010-release-readiness/store-answers.md`.
- [X] T053 [P] [US5] Play images: copy `docs/design/release/app-icon/play/play-icon-512.png` to
  `fastlane/metadata/android/{en-US,ar}/images/icon.png` and the EN/AR feature graphics to
  `fastlane/metadata/android/{en-US,ar}/images/featureGraphic.png`.
  *Notes* (2026-12-16): icon 512 and EN/AR feature graphics (1024×500, no alpha) copied.
- [ ] T054 [US5] Android screenshots (R14). **Waits on:** T038's signed prod build and T046's demo account.
  On a 1080 × 1920 AVD with demo-mode status bar, prod flavor, demo account: the shot list (Explore, a
  programme, apply selection or review, Saved or Compare, My applications, My documents, notifications),
  EN and AR, into `fastlane/metadata/android/{en-US,ar}/images/phoneScreenshots/NN_<name>.png`; no alpha;
  checked for personal data before commit.
- [ ] T055 [US5] Write `specs/010-release-readiness/screenshot-shot-list.md` for the iOS tester (simulators
  iPhone 17 Pro Max → 1320 × 2868 and iPhone 17 → 1206 × 2622, `simctl status_bar` override, prod-flavor
  simulator build, demo account, same shots, EN and AR, file names); the tester delivers them; commit
  into `fastlane/screenshots/{en-GB,ar-SA}/` after the personal-data and limits checks.
  *Update 2026-12-18 (Maro)*: the iOS screenshots are now taken by the manual GitHub workflow (T072, T073), not by the iOS tester; `screenshot-shot-list.md` is rewritten as the shot list for that workflow (iPhone 6.9-inch and iPad 13-inch, EN and AR; the 6.3-inch size is dropped).
  *Notes* (2026-12-16): **partial** — `screenshot-shot-list.md` written (two simulators, status-bar override, 7 shots × EN/AR, names, checks, hand-over). Capture waits on the iOS tester, the demo account and prod Firebase.
- [ ] T056 [US5] Upload the approved listings and screenshots (a `v2.0.0` re-run or a metadata-only lane
  run) and check both consoles' previews in EN and AR; record in the audit.

**Checkpoint**: listings ready for submission.

---

## Phase 8: User Story 4 — Every feature works on real phones, in both languages (Priority: P1)

**Goal**: the release candidate passes the full checklist on real Android and iPhone devices.

**Independent Test**: `quality-results.md` has a result for every line on both platforms, with device,
OS, build, server, language, tester and date; every fail is fixed and re-run or accepted.

- [X] T057 [US4] Write `specs/010-release-readiness/quality-checklist.md` (DM "Quality checklist run"):
  lines `Q-<AREA>-NN` from every quickstart of 003–009, the seed's open iOS lines (001 T075, 002 T103,
  003 T076 incl. reinstall clears the session, 004 T051, 005 T076, 006 T084/T113, 007 permissions and
  screen privacy, 008 T064, 009 T090) and Android lines (002 T103 real phone + TalkBack, 003 real
  device, 008 QS 4/5/14/17, 006 T113), plus FR-047's conditions (slow/off/returning network, text scale
  1.3, smallest and large phone, fresh install and over an earlier build, push foreground/background/
  closed, camera and photo permission refused/allowed). Each line says which server (prod once for
  writing flows, dev for repeats, FR-045a) and how to describe personal-data screens.
  *Notes* (2026-12-16): 135 lines in 19 areas (127 Android, 128 iPhone; 113 coverable on the emulator), server per line, results format. Open for Maro: dev builds for the testers (iOS dev build?), prod write budget per platform, a prod Google test account, who sends prod pushes, a small iPhone.
- [X] T058 [P] [US4] Claude's emulator sweep on the release candidate: 360 × 640 and a large AVD, EN/AR,
  text scale 1.3, offline and slow network (dev server for writes); results in
  `specs/010-release-readiness/quality-results.md`.
  *Notes* (2026-12-16): Run 1 in `quality-results.md`, 29 lines pass on the dev release build (fresh install, white launch screen, icon, Google sign-up after the biometric removal, save, upload, delete, apply, contact, deletion with Google; 360 × 640 at text 1.3 in AR, 480 × 1040 in EN, airplane mode, GPRS). No fails. Throwaway #41 created and deleted; no test pushes used. Everything else stays with T059/T060.
- [ ] T059 [US4] **Android tester** runs `quality-checklist.md` on their phone with the release candidate
  (Play internal track); results in `quality-results.md`.
- [ ] T060 [US4] **iOS tester** runs `quality-checklist.md` on their iPhone with the TestFlight build;
  results in `quality-results.md`.
  *Update 2026-12-18 (Maro)*: the iOS tester is an Abeer colleague (OR-19); the first run uses the TestFlight-mode build (T077, T078) and also covers the iPad (T071).
- [ ] T061 [US4] Every fail → an audit item → fix (with its test) → new candidate → re-run the affected
  lines on both platforms, both runs kept in `quality-results.md`; or Maro accepts it as a known
  limitation (dated).

**Checkpoint**: the candidate is proven on real devices.

---

## Phase 9: Polish & submission

- [X] T062 Remove the temporary `push: branches: [010-release-readiness]` trigger from
  `.github/workflows/release.yml` (and the same branch in `ci.yml`'s push branches, added 2026-12-16) before the PR merges (R26); check it's gone in the PR diff.
  *Notes* (2026-12-17): both branch triggers removed; `prepare` now refuses a branch push; `.github/workflows/README.md` and `contracts/release-workflow.md` updated; actionlint clean (A-134 resolved).
- [ ] T063 Store-rule re-check on the submission date (FR-029, research R1 incl. every **unverified**
  item) in `release-audit.md` "Store rule re-check", with URLs and results; fix anything changed.
- [ ] T064 Links check (SC-008): privacy, deletion, support and marketing URLs open and match
  `privacy-facts.md`; record in the audit.
- [X] T065 README: release section in `README.md` (how to release, where the audit and checklist live),
  pointing to `.github/workflows/README.md`.
  *Notes* (2026-12-16): "Releases" section (tag → TestFlight + Play draft, dry runs upload nothing, where the audit, checklist, results, store answers and listings live); CI section lists the provisional-audit and listing checks.
- [X] T066 PR into `dev` (Maro's OK to push and open it): spec link, what changed, EN + AR screenshots of
  the launch screen and icons, test notes, the audit's open items. After merge and green CI on `main`:
  T042.
  *Notes* (2026-12-17): PR #12 into `dev` opened with Maro's OK ("PR now"); the remaining tasks continue on `dev`/`main` in follow-up PRs.
- [ ] T067 **Maro** signs the audit (FR-009, both platform lines dated) once it shows zero `open-blocks`;
  then submits through `.github/workflows/submit-review.yml` with the tested build number (or a
  `v2.0.0-review` tag).
  *Update 2026-12-18 (Maro, Apple first)*: the sign-off is per platform; the iOS line is dated when no row with platform `ios` or `both` is open-blocks (T079), the Android line later, at the Android launch.
- [ ] T068 After Maro's approval: CLAUDE.md §15 row 010 → 🟡 (✅ after both stores approve and the audit is
  signed), and the 001–009 rows' waits-on lines updated as their items closed (status-only edit,
  changelog line); constitution synced.

---

## Phase 10: Apple first (2026-12-18)

Maro's decisions of 2026-12-18 (spec.md "Session 2026-12-18", research R28 and R29): the iPhone app goes out
before Android, the audit is signed per platform, the app runs on iPad with the phone layout, and
screenshots come from a workflow. New audit rows: A-165 to A-169.

- [X] T069 [US1] Per-platform audit (FR-009): a `platform` column (`ios`, `android`, `both`) on every
  audit row, a summary with counts per platform and the open-blocks that block each line ("Blocks iOS",
  "Android only"), the sign-off text, new rows A-165 to A-169, `data-model.md` and
  `contracts/release-audit-format.md`. `tool/check_provisional_audit.dart` and its test still pass.
  *Notes* (2026-12-18): 169 rows; open-blocks 90, of which 74 block iOS and 16 are Android only.
- [X] T070 [P] [US6] TestFlight mode (R29, A-169): tag `vX.Y.Z-testflight` in `.github/workflows/release.yml`,
  `fastlane/Fastfile` (`RELEASE_TESTFLIGHT`) and `tool/check_store_metadata.dart --testflight`, with
  `test/tool/check_store_metadata_test.dart` and the workflow README; actionlint clean; a dry run.
  *Notes* (2026-12-18): in progress. (2026-12-19): proven by dry runs 4 and 5 and the `v2.0.0-testflight` runs
  50471500809 and 50484515070 (the second after PR #21's metadata-path fix).
- [ ] T071 [US2] iPad support (R28, A-165): build for iPhone and iPad (device family 1 and 2), portrait only,
  phone layout full screen, no tablet layout; no iPad-only screen and no new package. Test: the Info.plist
  check in the release workflow and a test of the orientation rule. Check on an iPad Pro 13-inch
  simulator, EN and AR, and on a real iPad if the tester has one; record in `quality-results.md`.
- [X] T072 [P] [US5] Screenshot workflow (R29, A-169, A-100): add `integration_test` as a dev dependency
  (approved by Maro, 2026-12-18; recorded in the plan's Complexity Tracking) and
  `.github/workflows/store-screenshots.yml` (manual; iPhone 17 Pro Max and iPad Pro 13-inch simulators;
  EN and AR; dev flavor against the dev server; signs in with the throwaway account
  "ApplyUni Review" from GitHub secrets; seven shots from `screenshot-shot-list.md`; 9:41 status bar; no
  alpha). The run's artifact holds the PNGs; nothing is committed or uploaded by the workflow.
- [X] T073 [US5] First run of the screenshot workflow, then **Maro** reviews the screenshots (no personal data,
  right language, exact sizes 1320 x 2868 and 2064 x 2752); Claude commits them into
  `fastlane/screenshots/{en-GB,ar-SA}/` after `tool/check_store_metadata.dart` passes. **Waits on:** T072.
- [X] T074 [US5] After Maro approves the screenshots: delete the dev account "ApplyUni Review" (through the
  app's account deletion), the GitHub secrets that held its credentials, and the local credential file
  (shredded). Record the date in A-169. **Waits on:** T073.
- [X] T075 [US3] China mainland removed from availability (A-166): in App Store Connect, Pricing and
  Availability, with Maro's OK at the time; Maro does it. Record it in `store-answers.md` section 12.
- [ ] T076 [US1] Apple-only messages sent: Maro sends the two messages in `outside-messages.md`
  ("Apple-first messages (2026-12-18)") to Abeer and to the backend team, and fills "Asked" in
  `outside-requests.md` for the requests they cover.
- [X] T077 [US6] First TestFlight upload: after **Maro's OK** for the `dev` to `main` merge and for the upload,
  tag `v2.0.0-testflight` on a commit with a green CI run; record the run, the build number and Apple's
  processing mail in the audit (A-133, A-169, A-090). Never submitted. **Waits on:** T070, T071, T073.
  *Notes* (2026-12-19): with Maro's OK, runs 50471500809 (build 26495) and 50484515070 (build 26638, texts and
  screenshots); nothing submitted. Apple's processing mail is for Maro to check (A-090). T071's iPad simulator
  check stays open in T071.
- [ ] T078 [US4] The Abeer colleague runs the iPhone lines of `quality-checklist.md` on the TestFlight build,
  in EN and AR, and the iPad lines (simulator at least); results in `quality-results.md`; fails become
  audit rows (T061). **Waits on:** T077, OR-19.
- [ ] T079 [US3] When no audit row that blocks iOS is `open-blocks` except A-052: **Maro** dates the iOS line,
  then submits the iPhone and iPad app through a `v2.0.0-review` tag or `submit-review.yml`, and releases
  it by hand after Apple's approval. Android-only rows stay open for the Android launch.

---

## Dependencies & execution order

### Phases

- **Phase 1** first (T001 before any prod request; T002 on day one).
- **Phase 2** after T001; T010 and T011 need Maro's OK.
- **US1** (Phase 3): T012 any time after Maro's OK; T013/T014 wait on T011's approval and T046's demo
  accounts; T015 follows captures; T016–T018 any time.
- **US2** (Phase 4): T019–T027 need nothing outside and can start right after Phase 1; T028/T029/T031/T032
  wait on outside steps.
- **US6** (Phase 5): T033–T037 right after Phase 1; T036 needs T035; T038 needs T022; T039 needs the Play
  account and T038; T040 needs Abeer and T032; T042 needs the merge (T066) and T040; T043 needs T027 and
  T038/T040.
- **US3** (Phase 6): T044/T045 any time after T009; T046 waits on the backend; T047/T048 wait on Abeer;
  T049 after T044 and the store records.
- **US5** (Phase 7): T050/T051/T053 any time; T054 needs T038 + T046; T055's capture needs the tester;
  T056 after T052, T054, T055 and T042.
- **US4** (Phase 8): after T042 (candidate on both stores' test channels) and the US2 changes; T061 loops.
- **Phase 9**: T062 before T066; T063/T064 on the submission date; T067 last.
- **Phase 10** (Apple first): T069 done; T070 and T072 can run in parallel; T071 before T077; T073 after T072,
  T074 after T073; T077 needs Maro's OK and T070, T071, T073; T078 after T077; T079 is T067's iOS half
  (T067's Android half waits for the Android launch).

### Task-level ordering worth knowing

- R25's prod Firebase order: T038 (keystore, its SHA, a signed dry run) → T028 (prod configs with the
  upload key's SHA) → T039 (first Play upload of a dry-run AAB) → T029 (app signing key's SHA, configs
  again).
- The `provisional` refusal: dry runs only warn, so T038's AAB can be built before T028 lands.
- T015 removes a PROVISIONAL mark only together with its audit row (rule 7); T007 keeps them in step.

## Parallel opportunities

- After Phase 1: T019, T020, T021, T024 (different files) with T033, T034, T037 (pipeline files), and
  T009, T044, T045, T050, T051, T053 (documents and metadata).
- T022, T023, T025, T026, T027 touch separate files but each needs the lead's full test run; run them in
  one wave with `-j 1` per agent.

### Parallel example (Phase 4 + 5 wave)

```text
Agent A: T019 + T020 (artwork script and assets)
Agent B: T024 (Info.plist, privacy manifest, pbxproj)
Agent C: T033 (Fastfile)
Agent D: T034 (metadata check tool + test)
Lead: reviews each, then T035 (release.yml) and a branch dry run (T036)
```

## Implementation strategy

1. **MVP = Phase 1 + Phase 2 + US1's documents (T006–T009, T016–T018)**: Maro sees everything open, with
   owners, on day one or two, and the outside requests are already running.
2. **Then everything that needs nobody else**: US2's T019–T027, US6's T033–T037 and a branch dry run, the
   listings drafts (T050–T053), store answers (T044–T045), the quality checklist (T057).
3. **Then as access arrives**: signing secrets → signed dry runs → first Play upload → prod Firebase →
   demo accounts → prod captures → screenshots → merge → `v2.0.0` → quality pass.
4. **Submit** only when the audit shows zero `open-blocks` and Maro has signed it.
