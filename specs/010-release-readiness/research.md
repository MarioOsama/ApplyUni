# Research: Release readiness (spec 010)

**Date**: 2026-12-15. **Sources**: three research passes on 2026-12-15 (store rules, release tooling,
the code's release state), the inventories of specs 001–009, their PRs, CLAUDE.md §15 and
`docs/backend-note-2026-12-14.md`. Store rules were read from Apple's and Google's own pages on
2026-12-15; anything marked **unverified** is re-checked on the submission date (FR-029).

Each item: **Decision**, **Rationale**, **Alternatives**.

---

## R0. Plan-time decisions (Maro, 2026-12-15)

| # | Question | Answer |
|---|---|---|
| P1 | Build tools | **fastlane 2.243.0** (Gemfile + Gemfile.lock) and **sentry_dart_plugin 3.7.0** (activated in the release job only; no pubspec change). Approved. |
| P2 | Android native frames in Sentry | **Accepted unreadable for 1.0**; no Sentry Gradle plugin. Play vitals cover them. |
| P3 | GitHub plan | **Stay free (private repo, personal account), with mitigations** (R19). |
| P4 | iOS signing | **Manual: Apple Distribution `.p12` + App Store profile as secrets**, temporary keychain (R3). |
| P5 | Welcome figures | **Count on prod (read-only), update once** to rounded figures (R24). |
| P6 | Encryption | **`ITSAppUsesNonExemptEncryption = NO` in Info.plist**; Abeer's confirmation in the audit (R10). |
| P7 | EU DSA | **Trader**; Abeer provides the verified phone, email and business document (R20). |
| P8 | CLAUDE.md | **Claude drafts v1.19** for approval (R21). |

From specify and clarify (spec Clarifications): no feature switches; store-only localized names;
Sentry drops the install id and location; push-address-on-logout not a blocker; Abeer org Apple
account; Play account type undecided; iOS and Android testers at Abeer; flagged prod demo account;
Abeer writes the policy and deletion pages; draft-by-default tags; existing Arabic approved; prod
once + dev for repeats; document-access check on dev first; audience 16+; push items pre-accepted.

---

## R1. Store rules that shape this plan (checked 2026-12-15)

**Apple**

- Uploads must be built with **Xcode 26+ and the iOS 26 SDK** (since 2026-04-28). Deployment target
  iOS 15 is fine. https://developer.apple.com/news/upcoming-requirements/
- **Screenshots** (iPhone only): 1–10 per size per language, PNG/JPEG, **no alpha**. Upload both
  **6.9″ (1320 × 2868)** and **6.1″ (1206 × 2622)**: the page labels both "required" and whether
  6.9″ alone suffices is unverified.
  https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/
- **Limits**: name 30, subtitle 30, keywords **100 bytes** (Arabic ≈ 2 bytes per letter), promotional
  text 170, description 4000, what's new 4000; support URL and privacy URL required. Arabic is one
  App Store localization (`ar-SA` in fastlane).
- **Age rating**: tiers 4+/9+/13+/16+/18+; two new descriptors (**Shared Location**, **Dating and
  Relationships**) must be answered at submission (all apps by 2027-01-12). The contact form may
  count as messaging: answer per Apple's definitions. Answered **by hand once** in App Store Connect.
- **Privacy manifest**: since 2024-05-01 every required-reason API use must be declared (app and
  each SDK). The app has none of its own; most plugins ship one (R10).
- **App Privacy label**: declared by hand (no API). "Linked" unless de-identified before collection;
  the app does no tracking.
- **5.1.1(v)** in-app deletion (done, 009); **4.8** needs an equivalent privacy-focused login next to
  Google (Sign in with Apple, 009); **5.1.1(i)** policy linked in App Store Connect **and in the app**.
- **Export compliance**: `ITSAppUsesNonExemptEncryption = NO` for HTTPS/OS encryption only (P6). A
  year-end self-classification report may apply: Abeer's legal call (recorded, not a code item).
- **EU DSA trader status** required to be available in the EU (P7).
- **App Store Connect API**: can't create the app record; can set metadata, screenshots, age rating,
  review details, submit. Builds go up through Xcode's upload tool (fastlane `pilot`).

**Google Play**

- **Target API 36** for new apps and updates since 2026-08-31. Flutter 3.35.5 gives
  `targetSdk = 36` (checked in the built manifest).
- **16 KB page size** support for apps targeting Android 15+: Google enforces it for new apps and
  updates (verify the exact date on the submission date). The pipeline checks the AAB's alignment,
  including the plugins' native libraries (R8b).
- **Personal accounts created after 2023-11-13**: a closed test with **12 testers opted in for 14
  days**, then "Apply for production" (≈ 7 days review). Organization exemption is stated only by
  third parties (unverified). Organization accounts need a D-U-N-S number.
- **Account deletion**: in-app (009) **plus a web link** naming the app or developer as on the
  listing, with an easy request path; deletion means the data too, except what the policy says is
  kept. https://support.google.com/googleplay/android-developer/answer/13327111
- **Data safety**: SDK collection counts; service providers processing for us (Firebase, Sentry)
  are not "sharing" but are "collection"; "encrypted in transit" only if all traffic is.
- **Photo permissions**: `READ_MEDIA_IMAGES/VIDEO` only when the system picker isn't enough. The
  built app declares **neither** (checked), so no declaration is needed.
- **Listing limits**: title 30, short description 80, full description 4000; icon 512 × 512; feature
  graphic 1024 × 500 (no alpha); phone screenshots 2–8, 9:16, each side 320–3840 px.
- **Target audience** 16–17 and 18+ (spec); content rating (IARC), ads (none), government, financial
  features and health declarations (all "no"); **App access** credentials in English, entered by hand.
- **First upload**: the first AAB is uploaded **by hand** in Play Console; after that the API works,
  and while the app is still a draft app only `status: draft` releases can be created.
- **Play App Signing** by default for new apps; register the **app signing key's** SHA-1/SHA-256 (and
  the upload key's) in the prod Firebase project.

**Rationale**: these are the store facts the requirements depend on. **Alternatives**: none; they're
rules. Unverified items are listed in the audit for the submission-date re-check.

---

## R2. Upload tool: fastlane

**Decision**: fastlane **2.243.0**, pinned by `Gemfile.lock`, Ruby from `ruby/setup-ruby` (SHA-pinned)
with `bundler-cache`. One `fastlane/` folder: `platform :ios` (`pilot` upload, `deliver` metadata,
screenshots and optional submit) and `platform :android` (`supply`). Metadata lives in the repo:

```text
fastlane/metadata/                 # App Store: copyright, categories, review_information/
  en-GB/ ar-SA/                    # name, subtitle, description, keywords, promotional_text,
                                   # release_notes, support_url, marketing_url, privacy_url
fastlane/screenshots/en-GB|ar-SA/  # App Store screenshots (size class from pixels)
fastlane/metadata/android/en-US|ar/ # title, short_description, full_description,
                                   # changelogs/<versionCode>.txt, images/ (icon, featureGraphic,
                                   # phoneScreenshots/)
```

`deliver` skips the `android` folder, so both trees coexist. `review_information/demo_password.txt`
and `demo_user.txt` are **written from secrets at run time and gitignored** (FR-027); Play's App access
credentials are entered by hand.

**Rationale**: the only tool covering builds, both listings, screenshots and review submission for both
stores; maintained (monthly releases; 2.241.1 fixed three advisories). Approved (P1).

**Alternatives**: Codemagic CLI tools (no listing metadata or screenshots); direct store APIs (rewrite
of deliver/supply); `altool` alone (upload only).

**Watch**: fastlane's upload uses Xcode's `altool`; with Xcode 26.0 it once uploaded to the wrong app
when bundle ids share a prefix (fastlane #29698, fixed from 26.1). No App Store Connect record is
created for `.dev`; the first upload is watched until the build appears.

---

## R3. iOS signing

**Decision** (P4): manual signing for **Release-prod only**.

- Someone with Admin at Abeer, once: enables **Push Notifications and Sign in with Apple** on the App
  ID `com.abeereducation.applyuni`; creates an **Apple Distribution** certificate from a CSR we make
  with OpenSSL on Linux; creates an **App Store** profile ("ApplyUni AppStore"); creates an App Store
  Connect API key with the **App Manager** role.
- Secrets: `IOS_DIST_CERT_P12` (base64), `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE` (base64),
  `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`.
- Committed (not secret): `DEVELOPMENT_TEAM`, `CODE_SIGN_STYLE = Manual`, `CODE_SIGN_IDENTITY = Apple
  Distribution`, `PROVISIONING_PROFILE_SPECIFIER` in `ios/Flutter/Release-prod.xcconfig`, and
  `ios/ExportOptions.plist` (`app-store-connect`, manual, the profile map, `uploadSymbols`).
  Flutter 3.35.5 doesn't override a `DEVELOPMENT_TEAM` that is already set (checked in its source).
- The job imports into a temporary keychain (fastlane `setup_ci` + `import_certificate`), deletes it in
  an `always()` step, and **fails before building** if the certificate or profile expires within 14
  days or the profile lacks `aps-environment` or `com.apple.developer.applesignin` (spec edge case).
- Build: `flutter build ipa --release --flavor prod -t lib/main_prod.dart
  --dart-define-from-file=env/prod.json --build-name --build-number --obfuscate --split-debug-info
  --extra-gen-snapshot-options=--save-obfuscation-map=… --export-options-plist=ios/ExportOptions.plist`.
  Flutter still passes `-allowProvisioningUpdates` on export; whether a manual profile ignores it is
  **unverified** → proven by the dry run (R19). Fallback: `--no-codesign` archive + `xcodebuild
  -exportArchive`.

**Rationale**: no second repo, no high-privilege key that can create certificates, deterministic.
**Alternatives**: fastlane match (extra repo, token, password; better with more apps); automatic
signing with the API key (not reachable through `flutter build ipa`; reports of new certificates on
every run).

---

## R4. Android signing

**Decision**: an **upload keystore** made once by Maro (`keytool`, RSA 2048, validity 10 000 days),
kept outside the repo and backed up; secrets `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`. `android/app/build.gradle.kts` gains a `release`
signing config read from environment variables. **A prod release build with no keystore fails**
(no silent fallback to the debug key for prod); the dev flavor keeps debug signing locally. The job
checks the AAB's signer fingerprint against the upload certificate's public SHA-256 (a repo variable).
Play App Signing holds the app signing key; both fingerprints go to the prod Firebase project (T088
of 009, now in 010).

**The first Play upload** is the AAB from a **no-upload dry run of the pipeline** (signed with the
upload key), uploaded by Maro by hand, because the first upload fixes which key is the upload key.
Never a locally built or debug-signed AAB.

**Alternatives**: `key.properties` on disk (env vars avoid writing it); letting prod fall back to debug
signing (spec 001's TODO; refused by FR-018).

---

## R5. Versions and build numbers

**Decision**:

- **Version name** from the tag: `v2.0.0` → `2.0.0`; `v2.0.0-review` → `2.0.0` + submit. The tag's
  version must equal `pubspec.yaml`'s version name (checked by the workflow; pubspec stays the source
  of truth and is bumped by a normal PR).
- **Build number**: one per run. `prepare` takes the minutes since 2026-12-01 00:00 UTC (`build_base`);
  each platform job uses `build_base + github.run_attempt - 1`, so both platforms share it (Submit for
  review takes one number) and "re-run failed jobs" (which reuses `prepare`'s output) gets a higher
  number. If only one platform is re-run, its number is higher than the other's. A guard compares it
  with the stores' latest (`latest_testflight_build_number`, `google_play_track_version_codes`) and
  fails if not higher. `concurrency: release` (no cancel) prevents two runs within one minute.

**Rationale**: never reused, safe across re-runs, no store round trip needed to compute it.
**Alternatives**: `github.run_number` (re-runs reuse it); store query + 1 (couples the two stores,
racy).

---

## R6. Readable crash reports

**Decision**: both store builds use `--obfuscate --split-debug-info=build/symbols/<platform>
--extra-gen-snapshot-options=--save-obfuscation-map=build/symbols/<platform>.map.json`. After each
build, `dart pub global activate sentry_dart_plugin 3.7.0` and run it with `SENTRY_AUTH_TOKEN`,
`SENTRY_ORG`, `SENTRY_PROJECT` (secrets/vars), a pinned `sentry_cli_version`, `dart_symbol_map_path`,
and **`SENTRY_RELEASE=com.abeereducation.applyuni@<version>+<build>`, `SENTRY_DIST=<build>`** (the
SDK's own default; the plugin's default `apply_uni_app@1.0.0` would not match). iOS also uploads the
dSYMs from the archive. The symbol files are kept as a private run artifact (90 days).

- Stay on `sentry_flutter` 9.30.x (10.x needs Flutter 3.44).
- Android Java/Kotlin frames: accepted unreadable in Sentry (P2), known limitation; R8's mapping goes
  to Play with the AAB.
- Obfuscation is safe here: `runtimeType` appears only in log text, and `request_report_hint.dart`
  already avoids type names.
- **SC-007** is proven with a forced Dart error and a forced native crash in a prod test build
  (TestFlight / internal track), read in Sentry.

**Alternatives**: sentry-cli directly (the plugin wraps it and knows Flutter's layout); the Sentry
Gradle plugin (declined, P2).

---

## R7. Sentry: no install id, no location (FR-016)

**Findings**: `sendDefaultPii = false`; the Dart `beforeSend` scrubber sets `user = null` and clears
the device name; but **native crash events don't pass through the Dart `beforeSend`**, and
**release-health sessions** (`enableAutoSessionTracking`, on by default) carry an install/device id.
The location is derived by Sentry's server from the sender's IP.

**Decision**:

1. Turn **automatic session tracking off** (no session pings, no install id in them). The cost is no
   crash-free-sessions figure. *(For Maro's veto in the plan approval.)*
2. Strip the install id in the Dart scrubber (`contexts.device.id`, `user.id` already null) and in the
   **native** SDKs' before-send hooks (iOS: the Cocoa SDK's `beforeSend` set through the Flutter
   options where exposed; Android: the same) — the exact option is confirmed against sentry_flutter
   9.30.x in implement; if the native SDKs can't be reached from Dart, the remaining field is
   recorded and removed with Sentry's server-side scrubbing rules.
3. Location: keep "Prevent storing IP addresses" on (001) and turn off **geo enrichment** in the
   project's security and privacy settings (server side); verify no `geo` on a real event.
4. Proof: a forced Dart error and a forced native crash from a prod test build, with the raw event
   JSON checked for `device.id`, `user`, `geo`, IP and every personal field (SC-004).

**Alternatives**: keep sessions and only strip ids (sessions carry their own distinct id; harder to
prove); declaring both in the privacy answers (Maro chose to drop them).

---

## R8. Toolchain against store requirements

**Decision**: keep **Flutter 3.35.5**.

- iOS: the same pin built and launched on **macos-26 / Xcode 26.6** in CI on 2026-12-15. The release
  job uses `runs-on: macos-26` and selects `Xcode_26.6.app` explicitly (images roll weekly).
- **Risk**: one report of ITMS-90111 at App Store *submission* (not TestFlight) with Xcode 26.6, blamed
  on prebuilt frameworks. Check: after the first TestFlight upload, attach the build to the 1.0
  version in App Store Connect (no review) to see it accepted, well before the first `-review` tag.
- If the dry run hits a toolchain bug, the first step is 3.35.7 (same minor), with Maro's approval;
  a jump past 3.44 would also force `sentry_flutter` 10.
- Android: `targetSdk 36`, `compileSdk 36`, `minSdk 24`, NDK 27 — meets Play.

**R8b — 16 KB pages**: the Android job runs `bundletool dump config` (want `PAGE_ALIGNMENT_16K`) and an
ELF alignment check over every `.so` in the AAB (engine + plugins: pdfx, flutter_image_compress,
sentry). A failure blocks the Play upload and goes to the audit.

---

## R9. Android permissions in the built app

**Findings** (merged prod release manifest, 2026-12-15): INTERNET, ACCESS_NETWORK_STATE, WAKE_LOCK,
POST_NOTIFICATIONS, VIBRATE, Play services' C2DM/READ_GSERVICES, androidx's signature-level dynamic
receiver permission, and **USE_BIOMETRIC + USE_FINGERPRINT** from `androidx.biometric` (most likely
through `flutter_secure_storage` 10's biometric option; confirmed in implement with Gradle's
dependency tree) (corrected 2026-12-16: the source is `androidx.credentials:credentials:1.6.0`, pulled in by `google_sign_in_android` 7.2.11 and `firebase-auth` 25.0.0, not `flutter_secure_storage`). No CAMERA, READ_MEDIA_*, storage, AD_ID, exact alarm, boot or foreground-service
permission. Camera and photos go through the system pickers.

**Decision**: remove USE_BIOMETRIC and USE_FINGERPRINT with `tools:node="remove"` in the app
manifest (the app never authenticates with biometrics), and add a check that diffs the **prod release**
merged manifest's permissions against an approved list (fails on anything new). It runs in
`release.yml`'s Android job on the real AAB, and locally (quickstart 1.6); `ci.yml` doesn't build prod
release, so it doesn't run there. VIBRATE and WAKE_LOCK stay
(notifications). The Data safety and the audit list each remaining permission with its reason.

**Alternatives**: leave them (Play shows "biometric" in the permission list; unjustified).

---

## R10. iOS settings for the store

**Decision**:

- `ITSAppUsesNonExemptEncryption = NO` in Info.plist (P6).
- An app-level **`ios/Runner/PrivacyInfo.xcprivacy`**: no tracking, no tracking domains; collected
  data types matching the App Privacy answers (R15); accessed APIs: **UserDefaults `CA92.1`** (the
  app's own preferences) and **FileTimestamp `C617.1`** (temporary copies in the app container;
  `3B52.1` if picker files are read for size/date). Plugins without their own manifest
  (sentry_flutter, firebase_core, firebase_auth, flutter_image_compress_common, pdfx) are checked in
  the archive's privacy report; Apple's ITMS-91053 mail after the first TestFlight upload is the real
  check.
- Arabic: `ar.lproj/InfoPlist.strings` exists with the permission reasons and `knownRegions` has `ar`.
  Add `CFBundleLocalizations` (`en`, `ar`) so iOS and the App Store list both; checked on the device
  and in the archive.
- The prod Google URL scheme (`GOOGLE_REVERSED_CLIENT_ID`) replaces the `provisional-spec009`
  placeholder once Maro downloads the prod config with Google enabled, and the `PROVISIONAL` comment
  lines in the five xcconfigs go with it. **The release workflow refuses an upload whose configuration
  still contains `provisional`; a dry run only warns** (so the first Play AAB can be built, R25).

---

## R11. Icon and launch screen

**Decision**: hand-placed assets from `docs/design/release/` through a small committed script in
`tool/` (Python + Pillow, run locally; the generated PNGs are committed, so CI needs no image tools).
No `flutter_launcher_icons` / `flutter_native_splash`.

- Android: foreground, background colour and a new `<monochrome>` layer in
  `mipmap-anydpi-v26/ic_launcher.xml`; legacy `ic_launcher.png` per density.
- iOS: AppIcon 1024 any, **dark** and **tinted** appearances (Contents.json keys copied from an
  Xcode-made catalog).
- Launch: **white** background with the full-colour logo (Maro, 2026-12-15, reverses 001's navy):
  Android `splash_background`, `launch_background.xml` and `values-v31` / `values-night-v31` splash
  attributes (Android 12+ shows the feather only); iOS `LaunchScreen.storyboard` background and
  `LaunchImage`. The Welcome screen (white) must follow with no flash.
- The Welcome logo (160 px, soft on 3× screens; 003) is re-exported from
  `docs/design/brand/applyuni_feather_mark_560.png` and the lockups at 1×/2×/3×.

**Alternatives**: the two packages (need approval, regenerate files we already have, don't know the
project's night/v31 styles).

---

## R12. Store ids and "Rate ApplyUni"

**Decision**: `AppContacts.playPackage = 'com.abeereducation.applyuni'` (known now) and
`appStoreId = '<numeric id>'` once the App Store Connect record exists. Rate opens the review page
from 009's R14. Tests already cover both empty and set.

---

## R13. Listings

**Decision**: drafted by Claude in EN and AR from the app's own words (ARB strings) and spec 010's
scope, checked by a script against each field's limit (keywords counted in **bytes**), approved by Maro
(FR-033). Store title "ApplyUni" + descriptor (e.g. "ApplyUni: Study in Malaysia" / Arabic
equivalent), subject to name availability. Category **Education** (both); App Store secondary
category none. Support URL: applyuni.com/contact (009's source, re-checked); marketing URL:
applyuni.com; privacy URL: Abeer's app policy page (R15). Copyright "2026 Abeer Education".

---

## R14. Screenshots

**Decision**:

- **Android**: Claude captures on the emulator with a **prod-flavor release build** (signed by the dry
  run), signed in as the flagged demo account (prod reads only, plus what the budget allows), EN and
  AR, on a **1080 × 1920** AVD (exactly 9:16, so it passes every reading of Play's ratio rule), status
  bar in demo mode.
- **iOS**: the iOS tester captures on **Xcode simulators** (iPhone 17 Pro Max → 1320 × 2868; iPhone 17
  → 1206 × 2622) with the prod-flavor simulator build, following a written shot list, with
  `simctl status_bar` overrides. A CI simulator job was considered (no Mac needed) but would need
  scripted sign-in and navigation; it is the fallback if the tester can't.
- **Update 2026-12-18 (Maro)**: the iOS screenshots are taken by a manual GitHub workflow on macOS runners
  (iPhone 17 Pro Max 1320 x 2868 and iPad Pro 13-inch 2064 x 2752, EN and AR) against the dev server,
  not by the iOS tester; the 6.3-inch size is no longer needed (R28, R29).
- Shot list (FR-034): Explore, a programme, the apply flow (selection or review), Saved or Compare,
  My applications, My documents, notifications; 6–8 per language. No captions/frames for 1.0 (plain
  screens), so they match the real app.
- Only specimen data (FR-035); reviewed with a masked check before commit.

---

## R15. Privacy facts sheet (source for the policy, the deletion page and both stores' answers)

**Decision**: one table, from the code and the captures:

| Data | Why | Where it goes | Linked | Kept |
|---|---|---|---|---|
| Name, email, phone | account, applications | Abeer's server | yes | until deletion |
| Password | sign-in | Abeer's server (never on the phone) | yes | until deletion |
| Google/Apple sign-in token | sign-in | Firebase Auth → Abeer's server; never stored | yes | not kept |
| Passport and documents (images, PDFs) | applications | Abeer's server → its file storage (Google Drive) | yes | per backend answer (deletion) |
| Applications (programme, universities, country) | applications | Abeer's server | yes | per backend answer |
| Saved programmes | favourites | Abeer's server | yes | until deletion |
| Contact messages (name, phone, text) | support | Abeer's server | yes | per backend answer |
| Push address | notifications | Firebase Cloud Messaging, Abeer's server | yes (device id) | until sign-out/deletion (logout behaviour: known limitation) |
| Crash data (no ids, no location) | diagnostics | Sentry (US) | **no** | Sentry's retention |
| Language, onboarding flags | settings | phone only | – | not collected |

App Store categories: Contact Info (name, email, phone), User Content (photos, other user content,
customer support), Identifiers (user id; device id for the push address), Diagnostics (crash data,
not linked). Play Data safety: Personal info, Photos and files, Device or other IDs, App info and
performance (crash logs); all encrypted in transit; deletion available (in app + web link).
Third-party processing: Firebase (Google), Sentry; no sharing, no tracking, no ads.

The "kept" column waits on the backend's answer on what deletion removes (blocks the deletion page).

---

## R16. The release audit

**Decision**: `specs/010-release-readiness/release-audit.md`, one row per item (data-model.md), seeded
from the spec's seed list plus the PROVISIONAL inventory (62 hits) and the code audit. Statuses:
resolved / accepted (date) / open-blocks / open-doesn't-block. Owners: Maro, backend, Abeer, iOS
tester, Android tester, Claude. A small script lists every `PROVISIONAL` mark in `lib/`, `ios/`,
`android/` and `test/fixtures/` and fails if one isn't named in the audit (run by hand and in the
release workflow's `prepare` job, so no tag ships an unlisted guess).

---

## R17. Prod requests (FR-004, FR-005, FR-045a)

**Decision**: one capture plan, approved by Maro before any prod write (budget in quickstart §2):
read-only checks first (catalogue, Wishlist/Documents/Notifications with the demo account), then the
writing flows once each on the flagged demo accounts. Captures go to `test/fixtures/api/<feature>/`
with a `prod_` prefix where they differ from dev, and replace PROVISIONAL readings. Credentials:
mode-600 files outside the repo, shredded after (as 003–009).

---

## R18. Final quality pass

**Decision**: `specs/010-release-readiness/quality-checklist.md` (written steps for the testers) and
`quality-results.md` (one row per line per platform). Lines come from every spec's quickstart plus
the seed's open iOS/Android lines. Writing flows: once on prod (demo accounts), repeats on a release
build pointed at dev (FR-045a). Emulators cover 360 × 640 and a large phone; the testers' phones are
the real devices. Personal-data screens are described, not screenshotted.

**R22 — release-mode shrinking (early, needs nothing outside)**: R8 has never run with push and
Google sign-in. Before any store work: a **dev-flavor release APK** on the emulator through Google
sign-in, a dev test push (background and cold start), a local notification banner, an upload, the
PDF preview and account deletion. Any R8 strip → keep rules, fixed before the first tag.

---

## R19. GitHub on the free plan

**Facts**: private repo, personal free account: no environments or protection rules; repo secrets
are readable by any workflow on a same-repo branch; macOS minutes count heavily against a small
monthly quota (exact multiplier unverified).

**Decision** (P3):

- Release secrets referenced only in `.github/workflows/release.yml`, triggered by `v*.*.*` tags and
  `workflow_dispatch` (dry run). `ci.yml` never references a secret.
- Maro is the only writer; repo settings: "require actions pinned to a full-length SHA".
- Least privilege: App Store Connect key **App Manager**; Play service account limited to this app,
  release manager rights; Sentry token scoped to `project:releases`/`project:write`. Each revocable.
- The release workflow refuses a tag whose commit has no successful `CI` run (FR-037), so it doesn't
  repeat the 45–76 min checks.
- **Minutes**: Maro checks Settings → Billing before the first dry run; the dry run's real minutes are
  recorded. If the quota is tight, `ios-build` on PRs runs only when `ios/` or `pubspec.*` change.
- Residual risk (a branch workflow could read the secrets) is an audit item.

`workflow_dispatch` inputs: `dry_run` (build, sign, check, no upload) and a second workflow "submit
existing build" (deliver `skip_binary_upload`, `build_number`) to send a tested TestFlight build to
review without rebuilding.

---

## R20. Outside requests and lead times

The longest waits are outside the code, so the first implement deliverable is
`specs/010-release-readiness/outside-requests.md`: owner, what exactly, lead time, status.

| Request | Owner | Typical lead time |
|---|---|---|
| Apple org enrollment (D-U-N-S), release owner's access | Abeer | days–2 weeks |
| App ID capabilities, Distribution certificate (our CSR), App Store profile, API key (App Manager) | Abeer Admin | 1 day once enrolled |
| App Store Connect app record (name, bundle id, SKU, primary language English) | Abeer Admin / Maro | 1 day |
| EU trader declaration | Abeer | days (2FA-verified phone/email) |
| Push key (.p8) in both Firebase projects; Apple sign-in in Firebase (009 R24) | Maro / Abeer | 1 day |
| Play account (type!), app record, service account invite, first manual upload | Maro / Abeer | 1–2 days; +14 days closed test +≈7 days if personal |
| Prod Firebase: Google enabled, fingerprints, new config files (009 T088) | Maro | 1 day |
| Privacy policy and deletion-request pages (EN/AR) from R15 | Abeer | depends |
| Flag the prod demo accounts as test; what deletion removes; document access by storage id; merged note items 1, 2, 5, 6, 11, 12 | backend | depends |
| iOS and Android testers' time | Abeer | 1–2 days per run |
| Third-party content rights (university names, logos, photos) | Abeer | days |

---

## R21. CLAUDE.md v1.19 (draft for approval)

- **§3** add after the dependency table: "**Release tooling** (not app packages, approved for spec 010):
  fastlane (pinned by `Gemfile.lock`, Ruby via CI) and `sentry_dart_plugin` (activated in the release
  workflow only). Changing them follows the dependency policy."
- **§13** add: "Releases: push a `vX.Y.Z` tag on a commit with a green CI run → signed builds to
  TestFlight and a Play draft; `vX.Y.Z-review` also submits both for review." The local
  `build appbundle` / `build ipa --flavor prod` lines gain a note that they need the release signing
  keys (prod refuses the debug key).
- **§15** row 010: "Release readiness (stores)" | "re-checks on prod the endpoints of 003–009 (no new
  ones)" | status as it goes.
- **§6** (one line): "Crash reports carry no install id and no location; automatic session tracking is
  off (spec 010)."
- Changelog entry; constitution synced (1.19.0).

**Approved as drafted** (Maro, 2026-12-15); applied in the first implement task.

---

## R23. Demo accounts and review notes

**Decision**: two prod student accounts created in the app by Maro's script or by hand (with the
budget), names "ApplyUni Review" / "ApplyUni Review Two", emails on a domain Abeer controls (e.g.
`appreview@applyuni.com` if Abeer agrees — a mailbox is needed for password recovery), random
passwords kept in GitHub secrets and Maro's password manager, never in the repo. The backend flags
both as test accounts. The main one holds a specimen passport, one specimen attachment, one
application and two saved programmes. Review notes (EN) list: sign in, Explore → programme → Apply,
My documents, Saved/Compare, notifications, and account deletion with the second account.

---

## R25. Prod Firebase and the first Play upload: the order

The Android Google client needs SHA fingerprints, and the app signing key's exists only after the first
manual upload. Order:

1. Maro enables Google on `abeer-applyuni`, sets account linking as on dev, adds the **upload key's**
   SHA-1/SHA-256 to the Android app, and finishes the Apple sign-in setup when Apple access exists.
2. Download both prod config files; replace the placeholder (R10); commit.
3. Dry run → signed AAB → Maro's manual first upload (internal testing).
4. Add the **app signing key's** SHA-1/SHA-256 from Play Console; download `google-services.json`
   again (its `oauth_client` list changes); commit.
5. Prod Google sign-in checked on a Play-installed build (internal testing) during the captures.

## R26. Running the pipeline before merge

GitHub fires `workflow_dispatch` only for workflows on the default branch (`dev`). So, until 010 merges,
`release.yml` also has a **temporary `push: branches: [010-release-readiness]` trigger that forces dry-run
mode** (no upload step can run from it). The trigger is removed in the last pipeline task before the PR
is merged; the plan's tasks check that it's gone. After merge, dry runs use `workflow_dispatch`.

## R27. In-app policy links (FR-019a)

`lib/core/config/app_links.dart` gets Abeer's app privacy policy and terms URLs, per language where Abeer
publishes both (`privacyPolicyFor(locale)`), with tests; waits on Abeer's pages. The Settings rows and
Create account's consent line read them (003, 009).

## R24. Welcome figures

**Decision**: count programmes (the `programs` total) and universities on prod read-only before
release; write rounded figures ("2,500+ programmes", "28 universities") in EN and AR ARB, approved by
Maro; "Kuala Lumpur · Malaysia" stays if the catalogue is Malaysia-only. "Synced across your devices"
is true since 006 (Saved on the account) → resolved, no change. Re-checked each release (release
checklist line).

---

## R28. iPad: the app runs on iPad with the phone layout (Maro, 2026-12-18)

**Decision**: version 2.0.0 is built for **iPhone and iPad**. The phone layout runs on the iPad, **portrait
only, full screen**. **No tablet layout** is built (tablet layouts stay out of scope). The App Store
listing carries iPhone 6.9-inch (1320 x 2868) and iPad 13-inch (2064 x 2752) screenshots, EN and AR; the
6.1 or 6.3-inch iPhone set is optional because Apple scales the 6.9-inch set down. The iPad is checked on
a simulator at least, and on a real iPad if the iPhone tester has one (audit A-165).

**Rationale**: the live App Store app 1.0.0 (`com.abeerEducation`) supports iPad (its page has iPad
13-inch screenshots), and Apple does not let an update support fewer devices than the version it
replaces (Apple QA1623: https://developer.apple.com/library/archive/qa/qa1623/_index.html). An
iPhone-only 2.0.0 would be refused at upload or at review, or would cut off the iPad users the app
already has.

**Alternatives**: iPhone only, as spec 002 decided (refused by the rule above). A real tablet layout
(more work, and tablet layouts are out of scope).

## R29. TestFlight mode and the screenshot workflow (Maro, 2026-12-18)

**Decision**:

- **TestFlight mode.** A tag `vX.Y.Z-testflight` runs `release.yml` for iOS only: the signed build goes
  to TestFlight together with the App Store texts (`en-GB`, `ar-SA`) and screenshots. Left out: the
  privacy policy URL, the App Review information (review contact and demo account), and all of Android
  and Play. It never submits for review. `tool/check_store_metadata.dart --strict --testflight` checks
  the rest as strictly as a full release. `vX.Y.Z` and `vX.Y.Z-review` are unchanged and fully strict.
  Maro is asked before the `dev` to `main` merge and before the first TestFlight upload (audit A-169).
- **Screenshots by workflow.** A manual workflow `.github/workflows/store-screenshots.yml` runs on GitHub's
  macOS runners with the iPhone 17 Pro Max and iPad Pro 13-inch simulators, in EN and AR, using Flutter's
  `integration_test` package (a dev dependency, approved by Maro on 2026-12-18). The app is signed in to
  the **dev server** with a throwaway dev account "ApplyUni Review", whose credentials live only in
  GitHub secrets. Dev write budget approved: 1 account, 1 application, 2 specimen uploads and 2 to 3
  saved programmes (used 2026-12-18: 1 account, 2 uploads, 3 saved, 1 application). Maro reviews the
  screenshots; the account, its secrets and its local credential file are then deleted. This replaces
  the iOS tester's Mac and simulators in `screenshot-shot-list.md` (R14's iOS paragraph).
- The repository was made public on 2026-12-18 (history scanned: no secrets or personal data), so
  Actions minutes are free (R19's free-plan note).

**Rationale**: Abeer's privacy policy, review contact and demo mailboxes are the longest waits, and the
iOS build, listing texts and screenshots do not depend on them. TestFlight mode gets a real build to
the iPhone and iPad testers now, and leaves the strict path untouched for review. The screenshot
workflow needs no Mac and no tester, and shows the same screens in both languages and both sizes every
time; R14 had named a CI simulator job as its fallback.

**Alternatives**: wait for every outside item before any upload (idle time for the testers). Make the
strict tags skip the privacy URL (rejected: it would hide a real blocker). Screenshots by the iOS tester
on a Mac (R14's first plan; needs a person and a Mac, and the tester is a colleague with an iPhone only).
Screenshots from prod (writes on prod and personal-data risk; the dev account is throwaway).
Third-party screenshot services (new tools, not approved).
