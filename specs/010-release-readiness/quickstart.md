# Quickstart: validating release readiness (spec 010)

How to prove each part works. Details live in [research.md](research.md) and
[contracts/](contracts/); this is the run order and what to expect. Commands use `fvm`.

## 0. Before anything

- `outside-requests.md` sent; each row has an owner and a date (R20).
- Maro has checked Settings → Billing → Actions minutes and noted the remaining macOS minutes.
- CLAUDE.md v1.19 approved and applied with the constitution sync (R21).

## 1. Local checks (no outside dependency)

| # | Run | Expect |
|---|---|---|
| 1.1 | `fvm flutter analyze`, `fvm dart format --set-exit-if-changed .`, `fvm flutter test` | clean, green, coverage gates hold |
| 1.2 | `fvm dart run tool/check_provisional_audit.dart` | passes; remove an item from the audit → fails naming the file |
| 1.3 | `fvm dart run tool/check_store_metadata.dart` | passes; a 31-char subtitle or 101-byte Arabic keywords → fails naming store/locale/field |
| 1.4 | `fvm flutter build apk --flavor prod -t lib/main_prod.dart --release --dart-define-from-file=env/prod.json` with no keystore env | **fails** (prod refuses debug signing) |
| 1.5 | same build for `--flavor dev` | builds (debug key) |
| 1.6 | `tool/check_android_permissions.sh build/…/merged manifest` | only the approved list; no USE_BIOMETRIC / USE_FINGERPRINT |
| 1.7 | prod build with `SENTRY_DSN` empty | refused at build or launch with a clear message |

## 2. Release-mode shrinking (R22, emulator, dev server)

Dev-flavor **release** APK on the emulator (Maro approves the dev budget: Google sign-ins, ≤ 3 dev test
pushes, 1 upload, 1 deletion on a new throwaway):

- Google sign-in, sign out, sign in again.
- Push in background and from a cold start → opens the notification; foreground banner.
- Upload a photo and a PDF; open the PDF preview.
- Delete the throwaway account.

Expect: identical to the debug runs of 007–009. Any missing class → keep rule, rebuild, repeat.

## 3. Artwork

Install the prod-flavor release build (dry-run artifact or local with the upload key):

- Launcher: the navy icon; Android 13+ themed icons use the monochrome feather; iOS dark and tinted
  (iOS tester).
- Launch screen white with the logo; Android 12+ shows the feather on white; Welcome follows with no
  flash, EN and AR; the Welcome logo is sharp on a 3× screen.

## 4. Pipeline

| # | Run | Expect |
|---|---|---|
| 4.1 | push to `010-release-readiness` (temporary dry-run trigger, R26), before any signing secret | Android AAB builds (refuses: no keystore) and iOS **unsigned** Release-prod archive on `macos-26`; report lists what was skipped and why |
| 4.2 | dry run with the upload keystore | signed AAB, fingerprint check passes, 16 KB check passes, symbols uploaded to Sentry under `com.abeereducation.applyuni@2.0.0+N` |
| 4.3 | Maro uploads 4.2's AAB by hand to Play (internal testing) | Play accepts; app signing key fingerprints copied to prod Firebase |
| 4.4 | dry run with the iOS secrets | signed IPA exported; pre-flight shows expiry dates; privacy report clean or its gaps listed |
| 4.5 | tag `v0.0.1` (matches the pattern, ≠ pubspec 2.0.0) on a test commit → **refused** by `prepare` | nothing uploaded; tag deleted after |
| 4.6 | `v2.0.0` on `main` | TestFlight build appears; Play internal draft release; listing texts and screenshots updated; report shows both; minutes used recorded |
| 4.7 | App Store Connect: attach 4.6's build to version 2.0.0 (no review) | accepted (no ITMS-90111); Apple's mail shows no ITMS-91053 |
| 4.8 | re-run failed jobs of a run | new, higher build number |

## 5. Crash reports (R6, R7)

Store builds have no crash button (dev tools never ship). For SC-007, a **crash-test build** is made by
the dry run from the same commit with the same obfuscation and symbol upload, plus one build-time switch
that shows the existing prod test-error button and a native-crash action. It goes only to internal
testers (TestFlight internal group, sideloaded APK) and is never submitted; its build number is
recorded in the audit. From it, trigger a Dart error and a native crash:

- Sentry shows readable Dart frames (both), readable iOS native frames, within 10 minutes (SC-007).
- Raw event JSON: no `device.id`/install id, no `user`, no `geo`, no IP, no name/email/phone/token/push
  address/file name (SC-004). No session envelopes.

## 6. Prod captures (R17)

With Maro's approved capture plan, on the flagged demo accounts:

- Read-only: `Universities`, `programs`, `departments`, `degrees`, `Dropdowns/Countries`, `Wishlist`,
  `Documents/mine`, `Notifications/GetNotifications`, `Application/mine`.
- Writes, once each (budget ≈ 3 uploads, 1 delete, 1 send, 1 account created and deleted): Wishlist
  add/remove, document upload/download/delete, one application, one mark-read, account creation and
  deletion (disposable account), Google sign-in/link on prod (Android).
- Each reply saved as a fixture with a parsing test; differences from dev fixed in the app.
- Count programmes and universities for the Welcome figures (R24).

## 7. Document access check (FR-008a, dev)

With Maro's OK, a dev throwaway uploads a specimen; request its storage URL/id without the session and
with another throwaway's session. Record status codes; send to the backend; Maro decides blocking.

## 8. Store answers and listings

- `store-answers.md` filled; each answer traced to `privacy-facts.md` or a decision.
- Listings approved by Maro (EN, AR); `deliver`/`supply` upload them; previews checked in both stores'
  consoles (RTL for Arabic).
- Screenshots: Android by Claude (emulator, prod build, demo account); iOS by the tester (simulators,
  1320 × 2868 and 1206 × 2622); limits check passes.
- Links (privacy, deletion, support, marketing) open and match the facts sheet (SC-008).

## 9. Final quality pass (US4)

`quality-checklist.md` run by the Android tester and the iOS tester on the release candidate, EN and AR,
guest and student, slow/off network, text scale 1.3, small (360 × 640 emulator) and large phones,
fresh install and install over an earlier build, push in foreground/background/closed, camera and
photo permissions refused and allowed. Writing flows once on prod, repeats on a dev-pointed release
build. Results in `quality-results.md`; every fail → audit item → fixed and re-run or accepted.

## 10. Sign-off and submit

- `release-audit.md`: zero `open-blocks`; known limitations listed; store rules re-checked today.
- Maro signs both platform lines.
- `submit-review.yml` with the tested build number (or a `v2.0.0-review` tag).
- After approval: CLAUDE.md §15 row 010 status (Maro), and `appStoreId` set if it wasn't yet.
