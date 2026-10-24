# Quickstart: validate the Project Foundation (001)

This is a run guide that proves each acceptance criterion. The commands use FVM, and the README
(delivered by this spec) has full setup.

## Prerequisites

- FVM installed. `fvm install` reads `.fvmrc` (Flutter 3.35.5). On a machine whose global Flutter
  is already 3.35.5, `flutter …` is equivalent to `fvm flutter …`. CI always pins from `.fvmrc`.
- Android Studio with an Android 7.0+ device or emulator. Also a small phone (≈360 dp wide) and a
  large phone (≈430 dp wide) AVD.
- macOS with Xcode for iOS (iOS 15+ simulator).
- `env/dev.json` and `env/prod.json` created from `env/example.json`. `SENTRY_DSN` for prod is
  needed only for step 7. Without it, prod runs with crash reporting off.

## 1. Fresh clone → run (SC-001)

With FVM:

```bash
fvm install && fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
fvm flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
fvm flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

With a global Flutter that is exactly 3.35.5 (`flutter --version` to check):

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Expected: both launch on Android and iOS, show the splash screen, then the home screen within
3 s on a mid-range phone (SC-008).

## 2. Side-by-side install (SC-002)

Install both flavors on one device:

```bash
# FVM
fvm flutter build apk --debug --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
fvm flutter build apk --debug --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
# Global Flutter 3.35.5
flutter build apk --debug --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter build apk --debug --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
# Then install both
adb install build/app/outputs/flutter-apk/app-dev-debug.apk
adb install build/app/outputs/flutter-apk/app-prod-debug.apk
```

Expected: two feather-on-navy icons, labelled "ApplyUni Dev" and "ApplyUni", in every device
language.

## 3. Language and direction (SC-003)

| Device language | Expected on first launch |
|---|---|
| English | English, LTR |
| French | English, LTR |
| Arabic (any region) | Arabic, whole layout RTL |

Clear the app's data between rows (`adb shell pm clear com.abeereducation.applyuni.dev`), so
each row is a real first launch.

Then, on the **dev** build, switch the language with the home-screen switch, kill the app and
relaunch. Expected: the chosen language persists. On the **prod** build, the switch isn't shown.

The automated part runs the same way with either toolchain:
`fvm flutter test test/core/l10n test/app/app_boot_test.dart test/features/home`, or the same
command with plain `flutter`.

## 4. Missing config fails clearly (FR-004)

Run without `--dart-define-from-file`. Expected: the app stops before the UI with an error naming
`FLAVOR` (checked first) and pointing to the README.

## 5. API layer (SC-004, SC-005, SC-006)

These are automated. Run `fvm flutter test test/core/network`. Expected passing groups:

- Bearer header on non-public paths. No header on the five public auth paths.
- offline / timeout / 401 / 400 validation / 400 rejected / 500 / unparseable → the correct
  `Failure`, with a localized message in EN and AR.
- All 13 captured samples (`api-samples-2026-10-22.json` and `-b.json`) are classified as
  expected.
- A burst of 3 concurrent 401s → exactly 1 session-expired emission. A 401 on `Auth/login` → 0.
- Upload: at least 5 progress events, and cancel mid-way → `UploadCancelled` within 1 s with no
  further progress.

## 6. Offline banner (US4)

On the home screen, turn on airplane mode. Expected: the banner appears within 2 s, and
disappears within 2 s of the network coming back. Time the second half from when Android
reports the network again, not from the toggle: reconnecting after airplane mode alone takes
about 1 s on the emulator. A Wi-Fi→mobile hand-off shorter than 1 s doesn't show
it.

## 7. Crash reporting is scrubbed (SC-007)

This step requires the Sentry project and a prod `SENTRY_DSN`. Both exist and were verified
end to end in T115.

Run the **prod** flavor in debug mode and tap "Send test error" on the home screen. The test
error's message contains a fake token, email, phone, password and file name. Expected:

- In Sentry, an event appears within 5 minutes, and every one of those values shows as
  `[REDACTED]`.
- No screenshot or view hierarchy is attached.
- The same action in a **dev** build sends nothing.

Failed request: the same "Send test error" button also sends one **simulated** failed-request
report. No network call is made, since 001 calls no endpoint. It's built by the same reporting
code the ApiClient uses: a `ServerException(500)` for `GET /api/Data/files?sheetId=123` with an
`Authorization` header. Expected: an `error` event with the method, the path (`sheetId` value
redacted) and the exception type, and no header value or body.

The automated part is `test/core/network/dio_api_client_reporting_test.dart` and
`test/core/logging/sentry_scrubber_test.dart`.

## 8. Unknown route (US4)

Automated: the widget test pushes `/does-not-exist` and expects `NotFoundPage`.

To check by hand in the dev build, run with `--route=/does-not-exist` added to the dev
`flutter run` command. Expected: `NotFoundPage`, and "Go home" returns to the home screen.
External URL-scheme links are tested in spec 009, which configures them.

## 9. Responsive and accessibility (SC-009)

Automated: the golden-free widget tests render every placeholder screen at 360×780, 402×874 and
430×932, at text scale 1.0 and 1.3, in EN and AR, and expect no overflow errors.

By hand: set the device font size to its largest setting (≈1.3) and check the home and
not-found screens.

## 10. Light theme only

Switch the device to dark mode. Expected: the app stays light.

## 11. CI (SC-010)

Open a PR. Expected: `checks` (format, analyze, codegen diff, tests, coverage ≥80 %, Android dev
build) and `ios-build` both pass. Then push three throwaway commits, one with a formatting error,
one with an analyzer warning and one with a failing test. Expected: `checks` fails for each.
