# Implementation Plan: Release readiness (Apply Uni 1.0 on the App Store and Google Play)

**Branch**: `010-release-readiness` | **Date**: 2026-12-15 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/010-release-readiness/spec.md`

## Summary

Get Apply Uni 1.0 into both stores without surprises. Five tracks, ordered by lead time:

1. **Outside requests first** ([research R20](research.md#r20-outside-requests-and-lead-times)): one
   note listing every request for Abeer, Apple, Google Play, the backend team and the testers, with
   owner and lead time, sent on day one. Most blockers live there.
2. **Release audit** (US1): `release-audit.md` lists every open item of 001–010 with its owner,
   status and evidence or Maro's dated sign-off. A script fails if any `PROVISIONAL` mark in the code
   isn't in the audit. Prod captures (one approved plan, R17) replace the dev-based readings, and the
   push items pre-accepted in clarify ship on their current reading if the backend is late.
3. **Production identity and a safe store build** (US2): the release artwork (white launch screen,
   monochrome/dark/tinted icons), version 2.0.0, prod Firebase and Google values, release signing
   (prod refuses the debug key), a refused empty Sentry key, the two biometric permissions removed,
   a permissions check in CI, an iOS privacy manifest, the encryption key, `CFBundleLocalizations`,
   Sentry without install id, sessions or location, store ids for Rate, and the Welcome figures
   counted on prod.
4. **Store compliance and listings** (US3, US5): the privacy facts sheet (R15) that Abeer's policy
   and deletion pages and both stores' privacy answers come from; EN/AR listings in fastlane's
   metadata tree with a limits check; screenshots (Android by Claude on the emulator, iOS by the
   tester on simulators); review notes and two flagged prod demo accounts.
5. **One-action release** (US6): `.github/workflows/release.yml` on `vX.Y.Z` tags: refuses a commit
   without a green CI run or with a `provisional` value; Android on ubuntu and iOS on `macos-26`
   (Xcode 26.6) build in parallel with time-based build numbers, sign, upload symbols to Sentry, and
   hand over to fastlane (TestFlight + listing; Play draft). `-review` submits. A `dry_run` builds and
   checks without uploading; a second workflow submits an already-tested build.

Then the **final quality pass** (US4) on the testers' phones and emulators, recorded line by line,
and the audit's sign-off.

**Plan-time answers** (Maro, 2026-12-15; [R0](research.md#r0-plan-time-decisions-maro-2026-12-15)):
fastlane and sentry_dart_plugin approved; Android native frames accepted unreadable in Sentry; GitHub
stays free with mitigations; manual iOS signing with secrets; Welcome figures counted on prod; the
encryption key in the app; EU trader with Abeer's details; CLAUDE.md v1.19 drafted
([R21](research.md#r21-claudemd-v119-draft-for-approval)).

**Baseline**: branched from `dev` at f51463f (PR #11). Carries the approved, uncommitted CLAUDE.md
§15 008-line change and the release artwork in `docs/design/release/`. The PR targets `dev`; the
release itself is tagged on `main` after `dev` → `main`.

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM). Release iOS on Xcode 26.6 (`macos-26`).
Ruby ≥ 3.3 for fastlane (CI only).

**Primary Dependencies**: no app package changes. Release tooling (approved, P1): fastlane 2.243.0
(Gemfile.lock), sentry_dart_plugin 3.7.0 (activated in the release job), `ruby/setup-ruby` (SHA-pinned).
Stays: `sentry_flutter` 9.30.x (10.x needs Flutter 3.44), patched `firebase_auth` 7.0.1 (009).

**Storage**: none new. Release secrets in GitHub repo secrets; `env/prod.json` written from one secret
in the release job.

**Testing**: unit tests for the Sentry changes (scrubber, no install id, sessions off), the empty-DSN
refusal, Rate with store ids; tool tests for the listing-limits check and the PROVISIONAL-vs-audit
check; goldens re-run where the Welcome text changes; the merged-manifest permission check in CI.
Real-event proof in Sentry (R7). Device evidence in `quality-results.md`.

**Target Platform**: iPhone and iPad (iOS 15+; the iPad runs the phone layout in a centred column,
research R28), Android phones (API 24+, target 36), portrait. Stores: App Store (all countries except
China mainland, incl. EU as trader), Google Play (worldwide).

**Project Type**: mobile app (Flutter), feature-first Clean Architecture; this spec is mostly
configuration, assets, CI, documents and checks.

**Performance Goals**: SC-002 (tag → uploads < 90 min, checks not re-run), SC-007 (readable crash
< 10 min).

**Constraints**:

- CLAUDE.md v1.18 now, v1.19 once approved (R21).
- No personal data in logs, crash reports, screenshots or the repo (FR-015, FR-016, FR-035).
- Prod writes only within Maro's approved budget, on flagged demo accounts (FR-045a).
- No iOS toolchain on Linux: iOS work is proven in CI (`macos-26`) and by the iOS tester.
- Free GitHub plan: limited macOS minutes, no environments (R19).

**Scale/Scope**: about 60 audit items; 2 stores × 2 languages of listing text; 6–8 screenshots × 2
languages × 3 sizes; 1 new workflow (+1 small submit workflow); ~15 changed native/config files;
5 small code changes (Sentry, env refusal, store ids, Welcome strings, permission removal).

## Constitution Check

*Gate: checked before Phase 0 and again after Phase 1 (this plan).*

**Scope & workflow**

- [x] Roadmap order: 010 is the last V1 spec; 001–009 are 🟡.
- [x] `spec.md` names no packages, classes or code paths (Design Sources names the artwork folder, as
      earlier specs did).
- [x] Nothing guessed: every uncaptured reply is in the audit (FR-003); the push items' early
      acceptance is Maro's (clarify); store rules marked unverified are re-checked on the submission
      date (FR-029).
- [x] **Endpoints**: none new. FR-004 re-checks on prod the endpoints already listed for 003–009.
      §15 row 010 lists none, so v1.19 adds "re-checks on prod the endpoints of 003–009" (R21), for
      Maro's approval before any prod capture. No back-office endpoint.
- [x] `userType: 2`: demo accounts are created through the app or `Auth/create` with 2.

**Stack & dependencies**

- [x] Flutter 3.35.5 / Dart 3.9.2 unchanged (R8). fastlane (Ruby) and sentry_dart_plugin are build
      tools outside the pinned app stack: approved by Maro (Complexity Tracking), recorded in §3 by
      v1.19.
- [x] No app package added, removed or swapped.

**Architecture & state**

- [x] No new feature folders. Code changes stay in `core/logging/`, `core/config/`, `app/bootstrap.dart`
      and ARB files. No new bloc; still two global blocs.

**API contract & networking**

- [x] Prod captures are fixtures with parsing tests (R17); PROVISIONAL items are listed and either
      replaced or accepted in the audit.
- [x] Base URL from `Env`; the release job writes `env/prod.json` from a secret and asserts `https`,
      `FLAVOR=prod` and a non-empty `SENTRY_DSN`.

**Security & privacy**

- [x] No secrets in the repo: keystore, `.p12`, profile, API keys, demo passwords and `env/prod.json`
      are secrets (R3, R4, R23); fastlane's `review_information/demo_*.txt` are gitignored.
- [x] Crash reports: no install id, no location, no sessions (R7), proven on real events.
- [x] Permissions: only network, notifications, camera/photos through system pickers; biometric
      removed; a CI check against an approved list (R9).
- [x] Screenshots and listings show specimen data only (FR-035).

**UI & localization**

- [x] Artwork from `docs/design/release/` (Claude-made from the brand masters with Maro's choices, for
      his review). No new screens.
- [x] Changed strings (Welcome figures) in both ARBs; listings in EN and AR, approved by Maro.

**Testing & delivery**

- [x] Tests for every code change; coverage gates unchanged.
- [x] One branch, Conventional Commits, one PR into `dev`; §15 row 010 → 🟡 at the end (Maro); ✅ only
      once the stores approve and the audit is signed.

Re-check after Phase 1: **pass**. Every exception in Complexity Tracking carries Maro's approval of
2026-12-15. v1.19 is approved as drafted (R21) and applied, with the constitution sync (1.19.0), in the
first implement task, before any prod capture.

## Project Structure

### Documentation (this feature)

```text
specs/010-release-readiness/
├── spec.md
├── plan.md                    # this file
├── research.md                # R0–R24
├── data-model.md              # audit item, limitation, listing, facts sheet, candidate, run, accounts
├── quickstart.md              # validation run: dry run, captures, device pass, sign-off
├── contracts/
│   ├── release-workflow.md    # triggers, inputs, jobs, secrets, refusals, outputs
│   ├── store-metadata.md      # fastlane metadata tree, fields, limits, locales
│   └── release-audit-format.md
├── checklists/requirements.md
├── outside-requests.md        # (implement) owners and lead times, sent first
├── release-audit.md           # (implement) the audit
├── privacy-facts.md           # (implement) R15, for Abeer and both stores
├── store-answers.md           # (implement) privacy label, Data safety, ratings, declarations, review notes
├── quality-checklist.md       # (implement) written steps for the testers
├── quality-results.md         # (implement) results per line per platform
└── tasks.md                   # /speckit-tasks
```

### Source Code (repository root)

```text
.github/workflows/
├── ci.yml                     # unchanged triggers; + PROVISIONAL-audit and metadata checks; no secrets
├── README.md                  # NEW: secrets, rotation (yearly iOS cert/profile), re-runs, adding a language (FR-045)
├── release.yml                # NEW: v*.*.* tags + workflow_dispatch(dry_run); temporary branch push trigger (dry run only, R26)
└── submit-review.yml          # NEW: workflow_dispatch(build_number) → deliver submit only
Gemfile, Gemfile.lock          # NEW: fastlane 2.243.0
fastlane/
├── Fastfile, Appfile          # NEW: ios release / android release lanes
├── metadata/{en-GB,ar-SA}/…   # NEW: App Store texts; review_information/ (demo_*.txt gitignored)
├── metadata/android/{en-US,ar}/… # NEW: Play texts, changelogs, images (icon, featureGraphic, phoneScreenshots)
└── screenshots/{en-GB,ar-SA}/ # NEW: App Store screenshots
tool/
├── place_release_art.py       # NEW: artwork → mipmaps, splash, AppIcon (run locally, output committed)
├── check_store_metadata.dart  # NEW: field limits (keywords in bytes), required files, no alpha
├── check_provisional_audit.dart # NEW: every PROVISIONAL mark is named in release-audit.md
└── check_android_permissions.sh # NEW: merged manifest vs approved list
android/app/
├── build.gradle.kts           # release signingConfig from env; prod release refuses debug signing
├── src/main/AndroidManifest.xml # tools:node="remove" for USE_BIOMETRIC, USE_FINGERPRINT
├── src/main/res/…             # icons (+monochrome), white splash, values(-v31/-night-v31)
└── src/prod/google-services.json # prod config with the Google client (Maro's download)
ios/
├── ExportOptions.plist        # NEW: app-store-connect, manual, profile map
├── Flutter/Release-prod.xcconfig (+Debug/Profile-prod) # team, manual signing, real GOOGLE_REVERSED_CLIENT_ID
├── Runner/Info.plist          # ITSAppUsesNonExemptEncryption NO, CFBundleLocalizations
├── Runner/PrivacyInfo.xcprivacy # NEW, added to the Runner target
├── Runner/Assets.xcassets/…   # AppIcon any/dark/tinted, LaunchImage
├── Runner/Base.lproj/LaunchScreen.storyboard # white background
└── config/prod/GoogleService-Info.plist # with CLIENT_ID (Maro's download)
lib/
├── app/bootstrap.dart         # session tracking off; native before-send; refuse empty DSN in prod release
├── core/config/env.dart       # prod release requires SENTRY_DSN
├── core/config/app_contacts.dart # appStoreId, playPackage
├── core/config/app_links.dart # Abeer's app privacy policy and terms, per language (FR-019a, R27)
├── core/logging/sentry_scrubber.dart # drop device/install id, geo
└── l10n/app_{en,ar}.arb       # Welcome figures
assets/images/brand/           # Welcome logo at 1×/2×/3× from the 560 px mark
test/…                         # tests for each lib change and tool
```

**Structure Decision**: no feature code; release configuration sits where Flutter, Gradle, Xcode,
GitHub and fastlane expect it. Store texts live in the repo so the pipeline uploads what Maro approved
(FR-032).

## Order of work (for /speckit-tasks)

1. **Day 1, outside**: `outside-requests.md` sent (R20); Maro checks Actions minutes; capture plan and
   budget approved (R17); v1.19 approved and applied.
2. **No outside dependency**: R22 shrink check on the emulator; artwork placed (R11); permissions
   (R9); Sentry changes (R7) and DSN refusal; Info.plist, privacy manifest, localizations (R10);
   Android signing config (R4); release workflow with `dry_run` and an **unsigned Release-prod
   archive** on `macos-26`; metadata tree + limits check; listings drafted; facts sheet (R15); audit
   seeded with the PROVISIONAL check; quality checklist written.
3. **As access arrives**: iOS signing secrets → signed dry run (proves export, privacy report);
   prod Firebase in R25's order (Google enabled + upload-key SHA → configs → dry-run AAB → Maro's
   manual first Play upload → app-signing SHA → configs again); demo accounts flagged → prod captures →
   fixtures; store ids → Rate; Abeer's pages → in-app policy links (R27).
   Until merge, dry runs come from the branch's temporary push trigger (R26), removed before the PR
   merges.
4. **First tag** (`v2.0.0`, draft): TestFlight + Play draft; attach the build to 2.0.0 in App Store
   Connect (ITMS-90111 check); Sentry SC-007 proof; screenshots captured and committed; listings
   approved and uploaded by a second tag or `deliver`-only run.
5. **Quality pass** on the testers' phones (FR-049) → fixes → new candidate → re-run lines.
6. **Store answers** entered by hand (privacy label, Data safety, rating, declarations, App access,
   trader) and recorded; submission-date rule re-check (FR-029); audit sign-off (FR-009);
   `v2.0.0-review` or "submit existing build".

## Complexity Tracking

| Exception | Why needed | Approval |
|---|---|---|
| fastlane (Ruby, Gemfile) outside the pinned Flutter stack | Only tool that uploads builds, both listings, screenshots and review submissions (R2) | Maro, 2026-12-15 (plan, P1) |
| sentry_dart_plugin 3.7.0 as a release-job tool | Uploads Dart symbols, obfuscation map and dSYMs so crashes are readable (FR-017, R6) | Maro, 2026-12-15 (plan, P1) |
| No Sentry Android Gradle plugin; Android native frames unreadable in Sentry | Plugin needs another build dependency; Play vitals cover the frames | Maro, 2026-12-15 (plan, P2) |
| GitHub free plan: repo secrets without environment protection | Upgrade declined; mitigations in R19, residual risk in the audit | Maro, 2026-12-15 (plan, P3) |
| Manual iOS signing (certificate + profile as secrets), yearly renewal | No Mac, one shipping app; simplest safe option (R3) | Maro, 2026-12-15 (plan, P4) |
| `ITSAppUsesNonExemptEncryption = NO` in Info.plist | Avoids the question at every build; Abeer confirms the legal answer | Maro, 2026-12-15 (plan, P6) |
| White launch screen, reversing 001's navy | Release artwork decision | Maro, 2026-12-15 (artwork README) |
| Remove USE_BIOMETRIC / USE_FINGERPRINT added by a dependency | The app never uses biometrics; unexplained permissions fail review and confuse students | Maro, 2026-12-15 (plan approval) |
| A crash-test build (same commit, one build-time switch showing the test-error and native-crash actions), internal testers only | Store builds have no crash trigger, and SC-007 needs a real obfuscated crash read in Sentry | Maro, 2026-12-15 (plan approval); the switch is a `const bool.fromEnvironment`, so store builds compile it out (strings checked absent from the store APK) |
| Automatic session tracking off in Sentry | Sessions carry an install id (FR-016); loses the crash-free-sessions figure | Maro, 2026-12-15 (plan approval) |

## Release blockers and accepted items (start of 010)

- **Blocks until answered**: prod captures of 006–009's endpoints (FR-004); notification date time
  zone; what deletion removes (deletion page); document access by storage id (checked on dev, then
  Maro decides, FR-008a); prod Firebase/Google values; Apple setup and the iOS run; Abeer's pages.
- **Accepted in advance** (clarify and plan approval): the real push message, the status notification,
  the mark-read reply and the "students only" refusal text ship on the current reading if the backend
  is late.
- **Known limitations**: see the spec's seed and FR-007, plus Android native frames in Sentry (P2),
  no crash-free-session figures (R7), the free-plan residual risk (R19).
