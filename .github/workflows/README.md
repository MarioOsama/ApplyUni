# Workflows and releasing ApplyUni

For Maro (repo owner) and whoever releases after him. Plain steps, no secret values.
Spec 010 (`specs/010-release-readiness/`) explains the why; this file is the how.

## The workflows

| File | Runs when | What it does |
|---|---|---|
| `ci.yml` | every pull request; pushes to `dev` and `main` | generated-code, format and analyze checks, design-token check, PROVISIONAL and store-metadata checks, tests with coverage, a dev debug Android build, and an iOS simulator build that is launched to check it stays running. Never reads a release secret. |
| `release.yml` | a tag `vX.Y.Z`, `vX.Y.Z-review` or `vX.Y.Z-testflight`; "Run workflow" (a dry run only) | builds, signs and checks the app, then uploads it. See below. |
| `store-screenshots.yml` | "Run workflow" by hand | takes the App Store screenshots on two iOS simulators with the dev flavor and leaves them as one artifact; never commits and never uploads to Apple. |
| `submit-review.yml` | "Run workflow" by hand | sends an already uploaded, already tested build to store review without building again. |

### release.yml in short

1. `prepare` (waits for CI, see below) refuses to go on if the tag's version is not the version in
   `pubspec.yaml`, if the tagged commit has no green `CI` run, if a committed config still holds a
   `provisional` value (upload only; a dry run just warns), if the PROVISIONAL audit check fails, or if
   the store listings fail `tool/check_store_metadata.dart --strict` (upload only; a dry run warns). For
   an upload it also refuses when a secret or variable either platform needs is missing (names only are
   printed). Only `PLAY_JSON_KEY` is optional: without it Play is skipped with a notice and the rest runs.
2. `android` (Linux) builds the signed app bundle, checks its signing fingerprint, 16 KB alignment and
   permissions, uploads symbols to Sentry, checks the build number against Play, then runs
   `fastlane android release`.
3. `ios` (macOS) imports the certificate and profile into a temporary keychain, checks they are valid
   for more than 14 days and carry Push and Sign in with Apple, builds the IPA, uploads symbols, checks the
   build number against TestFlight, then runs `fastlane ios release`.
4. `report` writes a summary: version, build number, destination and status per platform, or why a
   platform was skipped ("Play skipped: no account yet").

Android and iOS are independent: one failing does not stop the other.

**The CI gate.** The commit must have a successful `CI` run. If CI is still running, `prepare` waits up
to 90 minutes for it (and a few minutes for a run that has not been queued yet).

**Tag meaning** (three modes)

| Tag | Platforms | Goes to | Needs | Left out |
|---|---|---|---|---|
| `vX.Y.Z` | iOS + Android | TestFlight + App Store listing; Play internal draft + listing | everything below | nothing is submitted |
| `vX.Y.Z-review` | iOS + Android | the same, then both submitted for review | everything | nothing |
| `vX.Y.Z-testflight` | **iOS only** | TestFlight + App Store texts (EN `en-GB`, AR `ar-SA`) + App Store screenshots | the iOS secrets, the App Store texts and screenshots | the privacy policy URL, the App Review information (review contact and demo account), all of Android and Play |

- `vX.Y.Z`: iOS goes to TestFlight and the App Store listing (texts, screenshots) is updated; Android
  goes to the Play internal track as a **draft** release, with the listing.
- `vX.Y.Z-review`: the same, then submits. iOS waits for Apple to process the build and submits version
  X.Y.Z for review (no automatic release after approval). Android publishes to production, and
  `fastlane android release` refuses (before uploading anything) while the repo variable
  `PLAY_PRODUCTION_ALLOWED` is not `true`. It defaults to false: a personal Play account must finish its
  closed test first.
- `vX.Y.Z-testflight` (decided 2026-12-18) gets a signed build to testers early, with the listing texts
  and screenshots, while the outside people's items (the privacy policy URL, the review contact and the
  demo account) are still open. The `android` job is skipped (no Android build, no Sentry Android release)
  and the report says "TestFlight mode (iOS only)". Exactly four checks are relaxed:
  `privacy_url.txt` may be missing; no App Review information is uploaded (the lane reads a copy of
  `fastlane/metadata` without `review_information/` and the workflow writes no demo account);
  the Play listing and images are not required (`tool/check_store_metadata.dart --strict --testflight`),
  and the iOS secrets check does not need `REVIEW_DEMO_USER` / `REVIEW_DEMO_PASSWORD` (nor any Android
  secret). Everything else stays as strict: the provisional-config refusal, the PROVISIONAL audit, the green
  CI gate, the iOS signing, profile, entitlement and privacy-manifest checks, the App Store text limits and
  the App Store screenshots (at least one iPhone 6.9-inch and one iPad 13-inch for both languages; 6.3-inch is optional). The
  tag's version must still equal `pubspec.yaml`'s, and a re-run still gets a higher build number.
  Nothing is submitted in this mode (`submit_for_review` is false), and the lane refuses if
  `RELEASE_REVIEW` and `RELEASE_TESTFLIGHT` are both true. Without a `privacy_url.txt`, deliver leaves
  the privacy URL that App Store Connect already has.
- Uploads come **only from tags**. "Run workflow" always means a dry run; with `dry_run` off it is refused.
- Every upload mode also refuses a prod build whose `Info.plist` has an App Transport Security exception
  (`NSAllowsArbitraryLoads` or `NSExceptionDomains`); only the dev flavor may have one, for the dev
  server. A dry run only warns.

**Dry runs** build, sign (when the secrets exist) and check everything, and upload nothing. Without the
secrets they still run:

- Android is signed with a throwaway key. Its artifact is named
  `android-aab-THROWAWAY-KEY-NOT-UPLOADABLE`; never upload it anywhere. With the real upload keystore
  the artifact is `android-aab-dry-run`, and that one is the file for the first Play upload.
- iOS builds an **unsigned** Release-prod archive (no IPA). With the iOS secrets it exports a signed IPA
  (`ios-ipa-dry-run`) and the pre-flight shows both expiry dates.
- Signed files are kept as private artifacts for 30 days; symbols are uploaded to Sentry and kept as
  artifacts too.

**Dry runs.** "Run workflow" (on `dev`, the default branch) is the only way to start a dry run; it
builds both platforms. While spec 010 was on its branch, a temporary branch push trigger did this job;
it was removed before the merge (T062).

**How it builds.** Both builds use `--obfuscate --split-debug-info`, and the obfuscation map is written
with `--extra-gen-snapshot-options=--save-obfuscation-map=...`. Symbols go to Sentry with
`sentry_dart_plugin`, which reads its settings from `--sentry-define=...` arguments and from the Sentry
variables and token, under the release `<bundle id>@<version>+<build>`: Android `com.abeereducation.applyuni@...`, iOS
`com.abeerEducation@...` (the app does not set a release itself, so each SDK's default is the bundle id,
and the plugin must use the same).

**Provisional values.** A committed config that still says `provisional` stops an upload. The scan
covers the five iOS xcconfig files that carry the Google URL scheme (`Debug`, `Release`, `Debug-prod`,
`Profile-prod`, `Release-prod`), `Info.plist`, the per-flavor `google-services.json` files and the
`GoogleService-Info.plist` files. Task T028 must clear **all five** xcconfigs, not just `Release-prod`.

**Build numbers.** One number per run: the `prepare` job takes the minutes since 2026-12-01 00:00 UTC,
and each platform job adds the run attempt minus one. Android and iOS therefore always share it (Submit
for review takes a single number), and a re-run gets a higher one. It only ever goes up, and the job
refuses to upload a number that is not higher than the store's latest (both numbers are named in the
message).

## How Flutter is installed, and pinned actions (audit A-135)

Every action the workflows use is pinned to a full commit SHA, **including the actions nested inside
other actions**: the repository setting "Require actions to be pinned to a full-length commit SHA"
also checks those. `subosito/flutter-action` is a composite action that called `actions/cache@v5` by
tag, so it would have failed once the setting was on. It is gone.

- Flutter is installed by `.github/actions/setup-flutter/action.yml` (a local composite action, which
  the setting does not restrict), which runs `.github/scripts/install-flutter.sh`. The version and channel
  still come from `.fvmrc` (the `fvm` step, `kuhnroyal/flutter-fvm-config-action/config`, a plain
  Node action with no nested actions).
- The script reads Google's release list (`releases_linux.json` / `releases_macos.json` on
  `storage.googleapis.com`), picks the entry for that version, channel and CPU (macOS: arm64), downloads
  its archive, **refuses to go on unless the SHA-256 matches**, extracts it, and fails unless
  `flutter --version` reports the expected version. Linux runners use x64, the macOS runners arm64.
- Caches use `actions/cache` pinned by SHA: the SDK folder (key
  `flutter-sdk-<OS>-<CPU>-<channel>-<version>`) and the pub cache (key
  `flutter-pub-<OS>-<CPU>-<channel>-<version>-<hash of pubspec.lock>`). A cache hit is still verified, but only by its version string, so `release.yml` passes `cache-sdk: 'false'`: release jobs skip the SDK cache and download the archive every time, so its SHA-256 is always checked. The pub cache stays on for everyone, because pub checks each package against the hash in `pubspec.lock`.
- To change Flutter's version, edit `.fvmrc` only. To update a pinned action, change its SHA and the
  version comment together; look the SHA up with `gh api repos/<owner>/<repo>/git/ref/tags/<tag>` and, if
  the object type is `tag`, follow it to the commit. Before adding any action, read its `action.yml`: if it
  is `using: composite`, every `uses:` inside must be pinned by SHA too, or it cannot be used.

## How to release

1. Merge the release changes into `main` (through `dev`) and wait for a green `CI` run on `main`.
   Make sure `pubspec.yaml`'s version name is the version you want (for example `2.0.0`).
2. Tag the commit and push the tag: `git tag v2.0.0` then `git push origin v2.0.0`. For an early
   iOS-only build to TestFlight with the texts and screenshots (before the privacy URL and the review
   contact exist), use `git tag v2.0.0-testflight` instead.
3. Watch the run. When it is green, the build is in TestFlight and in Play's internal testing (draft).
   The report names the build number: write it down.
4. For the first release of a version, open App Store Connect and attach that build to the version
   (a plain tag does not submit). Test the build on a real iPhone and an Android phone.
5. To send the tested build to review: run **Submit for review** with that build number and the version,
   and choose `both`, `ios` or `android`. iOS submits that exact build; Android promotes that internal
   release to production. Prefer this over a `-review` tag: a `-review` tag builds again and so submits
   a build number nobody tested.
6. After Apple approves, release the version in App Store Connect by hand (the submission is made
   without automatic release). Play publishes on its own once its review passes.

Checks that refuse a release name the reason (tag and pubspec differ, no green CI run, a provisional
config, a listing field over its limit, an expiring certificate, a build number that is not higher, a
missing secret). Fix the named thing and tag again, or re-run (below).

### Re-run a failed release

Open the failed run and choose "Re-run failed jobs". The build number is the minutes taken in `prepare`
plus the run attempt minus one, so the new attempt always has a higher number than the failed one.
If only one platform is re-run, it gets a higher number than the other (the report says so): run
**Submit for review** once per platform, each with its own number. If a store accepted a build before the job failed, the next attempt simply uploads a newer one. If the
run fails before the build is made (a refusal), fix the cause and push a new tag instead (delete the old
tag first if it pointed at a wrong commit).

## Secrets and variables

Repo settings, Settings, Secrets and variables, Actions. Only `release.yml` and `submit-review.yml`
use the store ones. Never paste a value into an issue, a log or a chat. Anyone with write access can
read repo secrets through a workflow, so only the repo owner pushes branches.

**Identifiers.** Android's package is `com.abeereducation.applyuni` (Google Play, `BUNDLE_ID` in
`release.yml`). iOS ships as version 2.0.0 of Abeer's existing App Store app "Applyuni" (Apple ID
6757854719), so its bundle id is `com.abeerEducation`, exact case (`IOS_BUNDLE_ID` in `release.yml`).

**State of the iOS secrets.** On 2026-12-17 Claude set `IOS_DIST_CERT_P12`, `IOS_DIST_CERT_PASSWORD`,
`IOS_PROFILE`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` and the variable `APPLE_TEAM_ID`, with Maro's
admin access: the Apple Distribution certificate (expires 2027-12-17), the profile "ApplyUni AppStore" for
`com.abeerEducation`, and the App Store Connect API key "ApplyUni CI" (App Manager). Their renewal dates
are in "Every year" below. GitHub Actions billing still has to be fixed before a hosted run can start.

Roles: **Maro** is the repo owner. **Abeer admin** is the person with the Admin role in Abeer's Apple
Developer account and Owner or Admin rights in Abeer's Google Play Console.

### Secrets

| Name | What it is | Who creates it | Expires | How to rotate |
|---|---|---|---|---|
| `PROD_ENV_JSON` | the prod build settings file (flavor, base URL, Sentry DSN, ...), as JSON text | Maro, from `env/example.json` | never | edit the secret when a value changes; the workflow checks flavor is prod, the URL is https and the DSN is not empty |
| `ANDROID_KEYSTORE_B64` | the Android **upload** keystore, base64 (`base64 -w0 upload.jks`) | Maro | 10 000 days after creation | see "Android upload key" below |
| `ANDROID_KEYSTORE_PASSWORD` | the keystore password | Maro | with the keystore | rotates with the keystore |
| `ANDROID_KEY_ALIAS` | the key's alias in the keystore | Maro | with the keystore | rotates with the keystore |
| `ANDROID_KEY_PASSWORD` | the key's password | Maro | with the keystore | rotates with the keystore |
| `PLAY_JSON_KEY` | the Google Play service account key (the JSON text itself) | Abeer admin creates the account and gives it access to this app only; Maro makes the key | rotate every year | create a new key for the service account in Google Cloud, replace the secret, delete the old key, run a dry run |
| `IOS_DIST_CERT_P12` | the Apple Distribution certificate with its private key, as `.p12`, base64 | Abeer admin makes the certificate from Maro's CSR; Maro makes the `.p12` | 1 year | see "Every year: iOS certificate and profile" |
| `IOS_DIST_CERT_PASSWORD` | the password chosen when the `.p12` was made | Maro | with the certificate | rotates with the certificate |
| `IOS_PROFILE` | the App Store provisioning profile ("ApplyUni AppStore"), base64 | Abeer admin | 1 year (ends with the certificate) | rotates with the certificate |
| `ASC_KEY_ID` | App Store Connect API key id | Abeer admin | the key has no expiry but can be revoked | see "App Store Connect API key" below |
| `ASC_ISSUER_ID` | the issuer id shown on the same page | Abeer admin | none | changes only if the team changes |
| `ASC_KEY_P8` | the API key file (`AuthKey_<id>.p8`), base64 (`base64 -w0`) | Abeer admin (downloadable only once) | as the key | see below |
| `SENTRY_AUTH_TOKEN` | Sentry token for symbol upload, limited to release and project write | Maro | per Sentry's policy; renew when it lapses or when someone who knew it leaves | create a new token, replace the secret, revoke the old one |
| `REVIEW_DEMO_USER` | email of the prod demo student account Apple's reviewers sign in with (not needed for a `-testflight` tag) | Maro, with the backend team | none | change with the account |
| `REVIEW_DEMO_PASSWORD` | that account's password | Maro | change if it leaks or the account is recreated | change the account's password, then the secret, then the review notes |

### Variables (not secret)

| Name | What it is | Who sets it |
|---|---|---|
| `SENTRY_ORG` | Sentry organization slug | Maro |
| `SENTRY_PROJECT` | Sentry project slug | Maro |
| `UPLOAD_CERT_SHA256` | public SHA-256 fingerprint of the upload certificate; the workflow refuses an app bundle signed by anything else | Maro (from `keytool -list -v`) |
| `APPLE_TEAM_ID` | Abeer's Apple Developer team id (10 characters). In the macOS runner only, it fills `ios/ExportOptions.plist` and `DEVELOPMENT_TEAM` in `ios/Flutter/Release-prod.xcconfig`; the committed files keep a placeholder | Abeer admin |
| `PLAY_PRODUCTION_ALLOWED` | `true` only after a personal Play account has finished its closed test. Unset means false: until then `-review` and "Promote" refuse for Android | Maro |

### Every year: iOS certificate and profile

The certificate and the profile each last one year, and the workflow refuses to build when either is
within 14 days of ending. Do this a month before:

1. On Linux, make a new key and certificate request (keep the key in a file only you can read,
   outside the repo, for example `chmod 600`):
   `openssl genrsa -out ios_dist.key 2048`, then
   `openssl req -new -key ios_dist.key -out ios_dist.csr -subj "/emailAddress=<release contact email>/CN=ApplyUni Distribution"`.
2. Abeer admin: developer.apple.com, Certificates, add **Apple Distribution**, upload `ios_dist.csr`,
   download the `.cer`.
3. Make the `.p12`: `openssl x509 -inform DER -in distribution.cer -out distribution.pem`, then
   `openssl pkcs12 -export -legacy -inkey ios_dist.key -in distribution.pem -out ios_dist.p12`. Choose a
   password. `-legacy` matters: with OpenSSL 3 the default file format often fails to import on macOS
   ("MAC verification failed"). If your OpenSSL rejects `-legacy`, it is an older version and the flag
   is not needed.
4. Abeer admin: Profiles, add **App Store Connect** for the App ID `com.abeerEducation`, pick the
   new certificate, and name it exactly as in `ios/Flutter/Release-prod.xcconfig`
   (`PROVISIONING_PROFILE_SPECIFIER`) and `ios/ExportOptions.plist` ("ApplyUni AppStore"). The App ID
   must have Push Notifications and Sign in with Apple enabled. Download the `.mobileprovision`.
5. Update the secrets: `base64 -w0 ios_dist.p12` into `IOS_DIST_CERT_P12`, the password into
   `IOS_DIST_CERT_PASSWORD`, `base64 -w0 <profile>.mobileprovision` into `IOS_PROFILE`.
6. Run a dry run; its pre-flight shows both new expiry dates. Then delete the `.key`, `.csr`, `.cer`,
   `.pem` and `.p12` files (keep the password and a copy of the `.p12` in the password manager).

### App Store Connect API key

Abeer admin: App Store Connect, Users and Access, Integrations, App Store Connect API, create a key with
the **App Manager** role. The `.p8` can be downloaded once. To rotate: create a new key, update
`ASC_KEY_ID`, `ASC_ISSUER_ID` (unchanged) and `ASC_KEY_P8`, run a dry run, then revoke the old key.

### Android upload key

Maro made the keystore once (`keytool`, RSA 2048, validity 10 000 days) and keeps a backup outside the
repo. It is the **upload** key; Google Play App Signing holds the real signing key. Read the upload
certificate's SHA-256 with `keytool -list -v -keystore upload.jks -alias <alias>` for
`UPLOAD_CERT_SHA256`. If the key is lost or must change, ask Play support for an upload key reset, then
replace the four `ANDROID_*` secrets and `UPLOAD_CERT_SHA256`, and add the new fingerprint to the prod
Firebase project.

## The first Play upload and the prod Firebase order

Google fixes which key is the upload key at the first upload, and Google sign-in on Android needs the
fingerprints of both keys. So, once, in this order:

1. Maro enables Google sign-in on the prod Firebase project (`abeer-applyuni`), sets account linking as
   on dev, and adds the **upload key's** SHA-1 and SHA-256 to the Android app there.
2. Download the prod `google-services.json` and `GoogleService-Info.plist`, replace the placeholders
   in the repo and commit.
3. Run a **dry run** with the real upload keystore. Download the signed app bundle from the run's
   artifacts and upload **that file** by hand to Play Console, Internal testing. Never upload a file
   built on a laptop or signed with the debug key: that would make the wrong key the upload key for good.
4. In Play Console, copy the **app signing key's** SHA-1 and SHA-256, add them to the Android app in the
   prod Firebase project, download `google-services.json` again and commit it.
5. Check Google sign-in on a build installed from Play (Internal testing).

After step 3, tags can upload by themselves.

## Add a store language

A new listing language is separate from a new app language (the app's own languages are in
`lib/l10n/`; adding one there needs Maro's approval).

1. App Store: copy `fastlane/metadata/en-GB/` to `fastlane/metadata/<Apple code>/` (for example `fr-FR`)
   and translate every file. Put its screenshots in `fastlane/screenshots/<Apple code>/`
   (PNG, no alpha: 1320 x 2868 for iPhone 6.9-inch and 2064 x 2752 for iPad 13-inch, at least one of each
   required; 1206 x 2622 for iPhone 6.3-inch is allowed but optional).
2. Google Play: copy `fastlane/metadata/android/en-US/` to `fastlane/metadata/android/<Play code>/`,
   translate the text files, and add that language's `images/` (feature graphic and phone screenshots).
3. Add the codes to `appStoreLocales` and `playLocales` in `tool/check_store_metadata.dart` and to its
   test in `test/tool/`. Run `dart run tool/check_store_metadata.dart`: it names any field over its limit.
4. Maro approves the texts. They go live with the next release, or run the `metadata` lane by hand
   (`bundle exec fastlane ios metadata`, `bundle exec fastlane android metadata`) with the variables
   the lane's header in `fastlane/Fastfile` lists. `android metadata` also needs `BUILD_NUMBER`: the
   version code of a release already on the internal track (Play's tool looks one up first).

## Make a crash-test build

Used to prove that crashes reach Sentry readable and without personal data. It is built from the same
commit, with the same obfuscation and symbol upload, plus one switch that adds
`--dart-define=APPLYUNI_CRASH_TEST=true` (it shows the test-error button and a native-crash action).

- Run `release.yml` with "Run workflow" and set `crash_test` to `true`. It is always a dry run, and its
  artifacts are marked CRASH-TEST.
- Android: install the app bundle through Play Console Internal testing (uploaded by hand) or with
  `bundletool`. iOS: upload the IPA artifact to TestFlight by hand and give it to the internal group.
- Give it **only to internal testers**. **Never submit it** and never tag it as a release.
- Write its build number in `specs/010-release-readiness/release-audit.md`. `submit-review.yml` takes a
  build number, so a crash-test build's number must never be entered there.

## Where the checks live

- `specs/010-release-readiness/release-audit.md`: every open and closed item before submission, with
  who owns it and the sign-off. Submission needs zero items that block.
- `specs/010-release-readiness/quality-checklist.md` and `quality-results.md`: the written steps testers
  follow on the release candidate, and what they found.
- `specs/010-release-readiness/privacy-facts.md` and `store-answers.md`: what the app collects and the
  answers entered by hand in the store consoles.
- `specs/010-release-readiness/quickstart.md`: how to prove each part of the pipeline works.
