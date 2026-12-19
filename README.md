# Apply Uni

Apply Uni is the Android and iOS app of Abeer Education. Students use it to find universities,
apply to programs, upload their documents and follow the status of their applications.

Version 1 is for students only. The app talks to the existing Abeer System API, which this repo
does not own or change.

Repo: https://github.com/MarioOsama/ApplyUni

The project rules are in [CLAUDE.md](CLAUDE.md), the project constitution. Every feature starts
as a spec in [`specs/`](specs/) (GitHub spec-kit). Read CLAUDE.md §2 before you start a feature.

## Contents

- [Prerequisites](#prerequisites)
- [Environment files](#environment-files)
- [First run](#first-run)
- [Run and build per flavor](#run-and-build-per-flavor)
- [Code generation](#code-generation)
- [Tests and coverage](#tests-and-coverage)
- [Lint and format](#lint-and-format)
- [Design tokens check](#design-tokens-check)
- [Fonts and icons](#fonts-and-icons)
- [Component gallery](#component-gallery)
- [Sign-in, sign-up and guest mode](#sign-in-sign-up-and-guest-mode)
- [Password recovery and change password](#password-recovery-and-change-password)
- [University and programme discovery](#university-and-programme-discovery)
- [Country list](#country-list)
- [CI](#ci)
- [Releases](#releases)
- [Folder structure](#folder-structure)
- [Where to plug in](#where-to-plug-in)
- [Troubleshooting](#troubleshooting)

## Prerequisites

- **Flutter 3.35.5** (Dart 3.9.2). The version is pinned in `.fvmrc`.
  - With [FVM](https://fvm.app): run `fvm install` in the repo root. It reads `.fvmrc`.
  - Without FVM: a global Flutter is fine if it is **exactly** 3.35.5. Check with
    `flutter --version`.
- **Android**: Android Studio with the Android SDK. Gradle runs with AGP 8.9, which needs
  **JDK 17** or newer. The JDK bundled with Android Studio is enough. Minimum device: Android 7.0
  (API 24).
- **iOS** (macOS only): **Xcode 16** or newer, and [CocoaPods](https://cocoapods.org). Minimum
  device: iOS 15.

## Environment files

Build-time settings are passed with `--dart-define-from-file=env/<flavor>.json`. Create the two
local files from the committed example:

```bash
cp env/example.json env/dev.json
cp env/example.json env/prod.json
```

Then set `"FLAVOR": "prod"` in `env/prod.json`. Ask the project owner for the real values.

| Key              | Required             | Rule                                                                                                                                                              |
| ---------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `FLAVOR`         | yes                  | `dev` or `prod`. Must match the entry point (`main_dev.dart` or `main_prod.dart`).                                                                               |
| `API_BASE_URL`   | yes                  | Absolute URL with no trailing slash. `https` in prod; dev also accepts `http`, because the dev server has no TLS.                                                 |
| `SENTRY_DSN`     | no                   | Used in prod only. Empty means crash reporting is off, with a warning at startup. If set, it must look like `https://<key>@<host>/<project id>`, or launch stops. |
| `ENABLE_LOGGING` | no (default `false`) | Logs network requests (redacted). Works in debug builds only.                                                                                                    |

Rules:

- `env/dev.json` and `env/prod.json` are gitignored (`env/*.json`, except `env/example.json`).
  Never commit real values, and never put real values in `env/example.json`.
- Crash reporting (Sentry) runs in the **prod** flavor only, and only when `SENTRY_DSN` is set.
  Dev never sends anything.
- CI builds and tests with `env/example.json`.

The two flavors:

|                             | dev                               | prod                          |
| --------------------------- | --------------------------------- | ----------------------------- |
| Entry point                 | `lib/main_dev.dart`               | `lib/main_prod.dart`          |
| Android flavor / iOS scheme | `dev`                             | `prod`                        |
| App name                    | ApplyUni Dev                      | ApplyUni                      |
| Android package             | `com.abeereducation.applyuni.dev` | `com.abeereducation.applyuni` |
| iOS bundle id               | `com.abeereducation.applyuni.dev` | `com.abeerEducation`          |
| Crash reporting             | off                               | on when `SENTRY_DSN` is set   |

The iOS prod app is version 2.0.0 of Abeer's existing App Store app "Applyuni" (Apple ID 6757854719),
which is why its bundle id differs from the Android package (the id is case-sensitive). Both flavors
can be installed on one device side by side.

## First run

```bash
fvm install                 # skip if your global Flutter is exactly 3.35.5
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

### iOS first run

Run `pub get` first: the Podfile needs `ios/Flutter/Generated.xcconfig`, which `pub get`
creates. Then install the pods:

```bash
cd ios && pod install && cd ..
```

Run `pod install` again after a dependency with native iOS code is added or updated.

## Run and build per flavor

The commands below use FVM. If your global Flutter is exactly the `.fvmrc` version, drop the
`fvm` prefix: `fvm flutter …` becomes `flutter …` and `fvm dart …` becomes `dart …`. CI always
uses the `.fvmrc` version.

```bash
# Run (Android or iOS, whichever device is selected)
fvm flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
fvm flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json

# Store builds
fvm flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
fvm flutter build ipa       --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json

# Debug APKs (for example to install both flavors on one device)
fvm flutter build apk --debug --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
fvm flutter build apk --debug --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

The same commands without FVM:

```bash
flutter run --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
flutter build appbundle --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
flutter build ipa       --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Release signing is not set up yet. Android release builds are signed with the debug key, and
iOS signing is not configured. Store signing comes with spec 011 (release readiness).

The repo has no IDE run configurations. If you use an IDE Run button, add the `--flavor`, `-t`
and `--dart-define-from-file` arguments to its configuration yourself.

## Code generation

Two generators. Run both after you change a model, a `freezed` class or an ARB file:

```bash
fvm dart run build_runner build --delete-conflicting-outputs   # freezed (and json_serializable once a spec adds it)
fvm flutter gen-l10n                                           # lib/l10n/app_*.arb -> lib/l10n/app_localizations*.dart
```

- Generated files are **committed**: `*.freezed.dart`, `*.g.dart` and
  `lib/l10n/app_localizations*.dart`.
- CI runs both generators and then fails if `git status` shows any change or new file. If the
  committed files are stale, run the generators and commit the result.
- User-facing strings live in `lib/l10n/app_en.arb` (the template) and `lib/l10n/app_ar.arb`.
  Every key must exist in both.

## Tests and coverage

```bash
fvm flutter test --coverage
fvm dart run tool/check_coverage.dart
```

- `flutter test --coverage` writes `coverage/lcov.info`.
- `tool/check_coverage.dart` reads that file and checks two totals. Each must be at least 80 %:
  - **domain + data**: feature `domain/` and `data/` code, plus core's non-UI logic.
  - **blocs**: every `*_cubit.dart` and `*_bloc.dart`.
- It prints per-file coverage and both totals, and exits with code 1 if either total is below
  80 %. It exits with code 2 if `coverage/lcov.info` is missing, so run the tests first.
- Golden tests only run on Linux. See [Golden tests](#golden-tests).
- Tests never use the real network. Mocks use `mocktail`. Real API responses used by parsing
  tests are in `test/fixtures/api/` (see `test/fixtures/api/core/README.md`).

### Golden tests

Golden tests compare widgets with saved images. Fonts and text rendering differ per OS, so the
baselines are made on Linux only. The tests are tagged `golden` (see `dart_test.yaml`) and skip
themselves on Windows and macOS. They live in `test/core/widgets/goldens/` (buttons, fields,
cards and the tab bar, in English and Arabic), and the images are saved next to them.

On Linux, the goldens run with the rest of the suite, the same way CI runs them. To create or
update baselines on Linux:

```bash
fvm flutter test --tags golden --update-goldens
```

On Windows or macOS, run everything except the goldens:

```bash
fvm flutter test --exclude-tags golden
```

To create or update baselines from Windows or macOS, run the tests in the Linux Flutter image.
Never write baselines on Windows or macOS directly.

```bash
# Git Bash: MSYS_NO_PATHCONV=1 stops MSYS from rewriting "-w /app", and $(pwd -W) gives Docker
# the repo's Windows path. On Linux or macOS, use "$PWD" and drop the prefix.
MSYS_NO_PATHCONV=1 docker run --rm -v "$(pwd -W)":/app -w /app ghcr.io/cirruslabs/flutter:3.35.5 \
  sh -c "flutter pub get && flutter test --tags golden --update-goldens"
```

```powershell
# PowerShell
docker run --rm -v "${PWD}:/app" -w /app ghcr.io/cirruslabs/flutter:3.35.5 `
  sh -c "flutter pub get && flutter test --tags golden --update-goldens"
```

- After a Docker run, run `fvm flutter pub get` on your machine. The container rewrites
  `.dart_tool/package_config.json` with Linux paths.
- Commit the changed `*.png` files, and review the image diffs in the PR.
- CI runs the goldens on Ubuntu as part of `flutter test`.

## Lint and format

- Lints: `very_good_analysis`, with no rules disabled. The rule is zero analyzer issues.
- Format every file with `dart format`.

These are the exact checks CI runs:

```bash
fvm dart format --output=none --set-exit-if-changed lib test tool
fvm flutter analyze --fatal-infos --fatal-warnings
```

To fix formatting locally: `fvm dart format lib test tool`.

## Design tokens check

All colors, font sizes, spacing and screen scaling come from `lib/core/theme/` (CLAUDE.md §8).
`tool/check_design_tokens.dart` enforces this. It needs only the SDK:

```bash
dart run tool/check_design_tokens.dart
```

It scans `lib/` (not `lib/core/theme/`, `lib/l10n/` or generated files) and fails on:

- a literal color (`Color(0x…)`, or `Colors.x` other than `Colors.transparent`)
- a literal `fontSize:`
- a non-zero number inside padding, radius, `SizedBox` width/height or `BoxConstraints`
- a number with `.w`, `.h`, `.r` or `.sp`, or an import of `flutter_screenutil`, outside the theme
  (`app.dart` may import it)
- an import of `lib/app/dev/` from anywhere except `lib/app/dev/` and `lib/main_dev.dart`
- a `plumage` color used outside the tracker components

It prints each violation as `path:line: rule N, message`. It exits with 0 when clean, 1 on
violations and 2 when `lib/` is missing. CI runs it after Analyze.

## Fonts and icons

**Cairo** is the app font (SIL Open Font License 1.1). The six static weights (400 to 900) in
`assets/fonts/cairo/` were generated from the design's variable font,
`docs/design/assets/fonts/Cairo-Variable.ttf`, with fontTools (`instancer`, then `subset` to the
design's Arabic and Latin ranges). The exact commands and the SHA-256 of each file are in
`assets/fonts/cairo/README.md`. fontTools is a local tool, not a project dependency. The fonts
are declared in the `fonts:` section of `pubspec.yaml`.

**Licences** for Cairo (`assets/licenses/cairo-OFL.txt`) and Lucide
(`assets/licenses/lucide-ISC.txt`) are registered for the app's licence page by
`registerFontLicenses()` in `lib/app/font_licenses.dart`, which `bootstrap.dart` calls once.
Bundled fonts are not in Flutter's automatic list, so add a new bundled font or icon set there.

**Icons** are [Lucide](https://lucide.dev) 0.469.0, from the `Lucide` icon font
(`assets/fonts/lucide/lucide.ttf`, source and checksums in `assets/fonts/lucide/README.md`).
They are listed in `lib/core/theme/app_icons.dart`. To add an icon:

1. Find its codepoint in `lucide.css` from the `lucide-static@0.469.0` npm package
   (`.icon-<name>:before { content: "\eXXX"; }`).
2. Add a `static const IconData` to `AppIcons`, with `fontFamily: _family`. It must be `const`.
   Release builds only shrink the icon font for `const IconData`, and a runtime-built one fails
   the build.
3. For an arrow or chevron that points the way the text flows, add `matchTextDirection: true`.
   `Icon` then mirrors it in Arabic. Leave it off for icons that must not flip.

There is no new asset to add. To update Lucide itself, follow "Updating" in the Lucide README.

## Component gallery

The gallery shows every shared component in `lib/core/widgets/` on one screen. It is for
developers and designers, and exists in the **dev** flavor only.

- Run the dev flavor, open any tab, tap **Dev tools**, then **Component gallery**
  (`/dev/gallery`).
- The top bar has an **EN / AR** action that switches the specimens' language, and two chips,
  **Text 1.0×** and **Text 1.3×**, that switch the text scale. Use them to check RTL and
  overflow without changing device settings.
- The code is in `lib/app/dev/`. Only `lib/main_dev.dart` imports that folder, so the prod build
  does not contain it, and `/dev/gallery` is "Not found" in prod. The token scan enforces this.
- Labels in the gallery and Dev tools are English only, on purpose. They are not in the ARB
  files.

## Sign-in, sign-up and guest mode

Spec 003 ([`specs/003-auth-session/`](specs/003-auth-session/)) adds the session. The routes,
the guard rules and the session API that later specs use are in
[`contracts/auth-routing.md`](specs/003-auth-session/contracts/auth-routing.md).

- **First launch**: Welcome (A.1) → How it works (A.2) → Create account (A.3, step 3 of 3).
  "I already have an account" opens Sign in. Reaching Sign in or Create account stores the
  "onboarding seen" flag, so later launches with no session open Sign in.
- **Create account** sends `POST /api/Auth/create` with `userType: 2` (student) and then signs in
  with the same details. Account created (A.4) welcomes the student, then Explore opens.
- **Sign in** sends `POST /api/Auth/login`. The token and the student's details go to secure
  storage only. A saved session reopens Explore at launch with no request.
- **Sign out** is on the Profile tab (A.11, A.12). It sends `POST /api/Auth/logout` and clears
  the device even when the request fails or the phone is offline. Language and onboarding stay.
- **Session expiry**: a `401` to a request that sent the stored token clears the session and
  opens Sign in with "Your session has expired." (A.10). The same student signing back in returns
  to the screen they were on; another student lands on Explore.
- **Guest mode**: "Continue as guest" on Sign in opens Explore without an account. Saved,
  Applications and Profile ask the guest to sign in or create an account, and return them to
  that tab afterwards. Guest mode survives a relaunch until the guest signs in.
  - Blocker: `GET /api/Universities` answers `401` without a session (checked 2026-10-26), so a
    guest can't load Explore's data until the backend makes it public (CLAUDE.md §15).
- Personal data (emails, names, phone numbers, passwords, the token) never reaches the logs or
  Sentry. `test/features/auth/no_pii_in_logs_test.dart` runs the flows with request logging on
  and checks every log line.

## Password recovery and change password

Spec 004 ([`specs/004-password-recovery/`](specs/004-password-recovery/)) adds both. The routes
and what travels in them are in
[`contracts/recovery-routing.md`](specs/004-password-recovery/contracts/recovery-routing.md),
and the server's behaviour, from real captures, in
[`contracts/recovery-api.md`](specs/004-password-recovery/contracts/recovery-api.md).

- **Forgot password**: "Forgot password?" on Sign in opens the reset (A.6), with the email
  typed on Sign in. "Send code" sends `POST /api/Auth/forgot-password`. The same message shows
  whether or not the email has an account.
  - The server sends the email before it replies, so the reply can take up to a minute (52 s
    seen). This endpoint alone waits up to **90 s** for its reply
    (`AuthRemoteDataSource.forgotPasswordReceiveTimeout`, CLAUDE.md v1.13 §5), and the screen
    says "This can take up to a minute."
- **Code** (A.7): six digits, pasted or filled in by the system. `POST /api/Auth/verify-otp`
  checks it. A new code can be asked for after 60 s (the server's limit). From the captures
  (research R1): the email says a code expires in 10 minutes (not waited out), and after five or six
  wrong checks a code is dead and a new one is needed.
- **New password** (A.8): `POST /api/Auth/reset-password`, then a sign-in with the new password.
  Password updated (A.9) shows the student signed in; Continue opens the screen they came from,
  or Explore. If that sign-in fails, Sign in opens with the email and a "password updated" note.
- **Change password** (A.15): Profile → "Change password", signed in only. `POST
  /api/Auth/change-password`; the student stays signed in, and Profile shows "Password
  updated". Five wrong current passwords in a row disable the button for 30 s, even across a
  restart. "Forgot your current password?" runs the reset for the account's own email.
- The email, the code and the passwords live in memory only, never in a route, `extra`,
  storage or a log line. Leaving the flow drops them.
- The dev flavor's **Dev tools → Recovery screens** (`/dev/recovery`) opens A.6–A.9 and Sign
  in's note in every state on in-memory stubs, without sending an email.

## University and programme discovery

Spec 005 ([`specs/005-university-discovery/`](specs/005-university-discovery/)) adds the
catalogue: Explore, the universities list and search, all fields, field results, university
details, a university's programmes, programme details, and the guest tabs. Explore shows the first
6 fields; "See all" opens every field (U.17), with the programme count for the chosen level. The routes are in
[`contracts/catalogue-routing.md`](specs/005-university-discovery/contracts/catalogue-routing.md)
and the server's behaviour, from real captures, in
[`contracts/catalogue-api.md`](specs/005-university-discovery/contracts/catalogue-api.md).

- **Dev server only, for now.** Fields, levels and programmes come from `GET /api/departments`,
  `/api/degrees` and `/api/programs`, which only the dev server serves (CLAUDE.md §15). Prod
  builds can't show them until prod serves them too. `GET /api/Universities` answers guests on
  the dev server only.
- **In-memory cache** (`CatalogueMemoryCache`, research R3). The universities list, levels,
  fields, totals, field results and single programmes are loaded once per app launch and shared:
  a screen that asks while a load runs waits on the same request. A failed load is dropped, so
  the next screen tries again; pull to refresh replaces an entry. Programme pages are not kept.
  The catalogue is public, the same for every student and guest, so the cache is not cleared on
  sign-out, and nothing is kept on disk (no offline catalogue in 005).
- **Fields** (`FieldGrouping`, research R5). `/departments` has one entry per university and
  department, so the same name repeats. Every distinct name (trimmed, spaces collapsed, case
  ignored) is one field, typos included; it reads in sentence case when sent in capitals
  ("LAW" → "Law"). Levels show only those with programmes, in study order.
- **Field results.** No endpoint answers a field grouped by university, and pages hold 15, so
  U.2 reads every page of every department in the field and groups the programmes by
  university. Any failed page fails the whole screen: partial counts would be wrong.
- **A pool of 4.** Every catalogue request goes through one `BoundedPool`, 4 at a time
  (research R6): the dev server answers no faster past 4.
- Fees, durations and intakes print as the server sends them, left to right in Arabic too;
  numbers use Western digits in both languages. The currency is not confirmed, so the fee note
  says the counsellor confirms it.
- What a student types in the search never reaches a log line or Sentry
  (`test/features/catalogue/no_pii_in_logs_test.dart`).
- The dev flavor's **Dev tools → Catalogue screens** (`/dev/catalogue`) opens every 005 screen in
  every state (loading, empty, error, offline, not found, the full programme, the level sheet,
  "Sign in to apply") on in-memory samples, without the server.

## Country list

Create account's country-code sheet (A.13) reads `assets/data/countries.json`: the English and
Arabic name of each country the phone parser (`phone_numbers_parser`) knows. Dial codes are not
stored; they come from the parser at run time.

`tool/generate_countries.dart` builds the asset from Unicode CLDR (`cldr-localenames-full`,
`main/en/territories.json` and `main/ar/territories.json`). The tool never downloads anything:
fetch the two CLDR files by hand into a folder outside the repo, then run it.

```bash
fvm dart run tool/generate_countries.dart --en <path>/en/territories.json --ar <path>/ar/territories.json
fvm dart run tool/generate_countries.dart --check   # the asset matches the parser's countries
```

It exits with 0 when the asset was written or passed the check, 1 when the check fails or CLDR
lacks a name the parser needs, and 2 for wrong arguments or an unreadable file. CLDR data is under
the Unicode License v3 (`assets/licenses/cldr-unicode-3.0.txt`). Run the check after you update
`phone_numbers_parser`.

## CI

The workflow is `.github/workflows/ci.yml`. It runs on every pull request and on every push to
`dev` or `main`. Flutter is installed at the `.fvmrc` version.

- **`checks`** (Ubuntu):
  1. `flutter pub get`
  2. codegen (`build_runner`, `gen-l10n`), then a clean `git status` check for stale generated files
  3. format check
  4. analyze
  5. design tokens check (`tool/check_design_tokens.dart`)
  6. every `PROVISIONAL` mark is listed in the release audit (`tool/check_provisional_audit.dart`),
     and the store listing texts fit each store's limits (`tool/check_store_metadata.dart`)
  7. tests with coverage (goldens included, on Linux), then the coverage gate
     (`tool/check_coverage.dart`)
  8. Android dev debug APK, built with `env/example.json`
- **`ios-build`** (macOS): iOS simulator debug build of the dev flavor, with `env/example.json`.
  No signing.

## Releases

Store releases are built and uploaded by `.github/workflows/release.yml` (spec 010). The short
version:

1. Merge `dev` into `main` and wait for a green `CI` run on `main`; `pubspec.yaml`'s version name
   must match the tag.
2. Push a `vX.Y.Z` tag on that commit. The run builds the signed prod apps and uploads them to
   TestFlight and to Play's internal track as a draft. A `vX.Y.Z-review` tag also submits both for
   review; the **Submit for review** workflow submits an already-tested build instead (preferred).
3. Releases go out only from a tag. A branch push or a manual run is a dry run: it builds, checks
   and keeps the artifacts, and uploads nothing.

Everything else lives in [`.github/workflows/README.md`](.github/workflows/README.md): the secrets
and variables, yearly certificate renewal, the first Play upload, adding a store language, re-running
a failed release and making a crash-test build. Prod store builds need the release signing keys,
so a local `flutter build appbundle --flavor prod` without them stops and names the missing
variables.

Where the release records live (in `specs/010-release-readiness/`):

- `release-audit.md`: every open item from specs 001–009 with its status; a release needs zero
  `open-blocks` and Maro's signoff.
- `quality-checklist.md` and `quality-results.md`: the device checklist and every run's results.
- `store-answers.md`: the App Privacy, Data safety, age rating and declaration answers.
- `fastlane/metadata/`: the EN and AR store listings, uploaded by the release run.

## Folder structure

Clean Architecture, feature first. Dependencies point inward:
`presentation -> domain <- data`. The full rules are in CLAUDE.md §4.

Folders marked _(later)_ do not exist yet. The spec that first needs them adds them.

```text
lib/
  main_dev.dart, main_prod.dart   # flavor entry points; both call app/bootstrap.dart
  app/
    app.dart                      # MaterialApp.router, theme, l10n, ScreenUtilInit, global blocs
    bootstrap.dart                # launch: env check, Sentry, DI, error hooks, start language
    di/                           # injection.dart (get_it setup, `sl`) and one <feature>_dependencies.dart per feature
    router/                       # AppRouter, route names and paths, RouteGuard, tab shell, placeholders
    dev/                          # dev flavor only: component gallery, Dev tools (imported by main_dev.dart only)
    font_licenses.dart            # registers the Cairo and Lucide licences
  core/
    config/                       # Env (validated build-time settings) and Flavor
    network/                      # ApiClient, endpoints, interceptors/, envelope parsing, upload types
    error/                        # exceptions, Failures, failure -> message mapping, ErrorReporter
    storage/                      # SecureStorageService, PreferencesService
    theme/                        # tokens: colors, typography, spacing, radii, shadows, AppIcons
    widgets/                      # shared design-system components (AppScaffold, buttons, fields, cards, bars, ...)
    usecase/                      # UseCase<Type, Params> base
    l10n/                         # LocaleCubit and the app-language use cases
    logging/                      # AppLogger, Redactor, Sentry scrubber
    connectivity/                 # ConnectivityCubit and service (offline state)
    extensions/                   # context.l10n
    utils/                        # bidi isolation, Arabic folding, the country catalog and phone rules
  features/<feature>/
    data/                         # (later) datasources/, models/ (DTOs), repositories/ (*RepositoryImpl)
    domain/                       # (later) entities/, repositories/ (contracts), usecases/
    presentation/                 # bloc/ (later), pages/, widgets/
  l10n/                           # app_en.arb, app_ar.arb and the generated app_localizations*.dart
test/                             # mirrors lib/
  helpers/                        # pumpApp, shared mocks, fake HTTP adapter, fixture loader
  fixtures/api/                   # real captured API responses (JSON), one folder per area
assets/                           # fonts/ (cairo, lucide), images/brand/, data/ (countries.json), licenses/
tool/                             # check_coverage.dart (coverage gate), check_design_tokens.dart, generate_countries.dart
env/                              # example.json (committed); dev.json, prod.json (local only)
specs/                            # one folder per spec (spec.md, plan.md, tasks.md, contracts/)
docs/design/                      # Claude Design exports, one folder per feature
```

Today `lib/features/` holds `auth` (data, domain and presentation, spec 003), `catalogue` (data,
domain and presentation, spec 005), and `not_found`, which is presentation only.

## Where to plug in

These are the extension points later specs use. They are listed in
`specs/001-project-foundation/contracts/app-shell.md`.

### `RouteGuard` (`lib/app/router/route_guard.dart`)

A guard can redirect navigation before a page is shown. Guards run in registration order, and
the first non-null result wins. They are passed to `AppRouter.create`, which `bootstrap.dart`
calls. When `refreshListenable` notifies, the guards run again on the current location.

```dart
class AuthGuard implements RouteGuard {
  @override
  String? redirect(BuildContext context, GoRouterState state) {
    // Return a location to redirect there, or null to let navigation continue.
    // Return null once you are already at the target, or the router loops.
  }
}

final router = AppRouter.create(
  flavor: env.flavor,
  errorReporter: reporter,
  guards: [AuthGuard(...)],
  refreshListenable: sessionListenable,
);
```

### `SessionExpiredNotifier` (`lib/core/network/session_expired_notifier.dart`)

The error interceptor calls `notifyExpired()` on a 401 from a non-public endpoint. `stream`
emits once, then the notifier latches: later 401s are ignored until `reset()` is called, after
the next successful login. The stream is broadcast and does not buffer, so a listener that
subscribes late misses the event (check `isExpired`). The notifier never touches storage.
Clearing the session is the auth feature's job.

### `registerXDependencies` (`lib/app/di/<feature>_dependencies.dart`)

Each feature has one registration function in `lib/app/di/<feature>_dependencies.dart` (for
example `auth_dependencies.dart`), and `configureDependencies` in `injection.dart` calls it after
the core and network registrations. The app layer composes the features; a feature never
registers itself (CLAUDE.md v1.11). The locator is `sl`.

```dart
// Example for a future feature; the class names are illustrative.
void registerUniversitiesDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<UniversitiesRemoteDataSource>(() => UniversitiesRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<UniversitiesRepository>(() => UniversitiesRepositoryImpl(sl()))
    ..registerLazySingleton<GetUniversitiesUseCase>(() => GetUniversitiesUseCase(sl()))
    ..registerFactory<UniversitiesBloc>(() => UniversitiesBloc(getUniversities: sl()));
}
```

Datasources, repositories and use cases are lazy singletons. Blocs and cubits are factories.
Widgets don't read `sl`. Only route builders do, to create a route's bloc.

### `ErrorReporter` (`lib/core/error/error_reporter.dart`)

Use it to report unexpected errors:
`report(error, stackTrace, {level, hint})`, where `level` is a `ReportLevel` (default `error`).
In prod with a `SENTRY_DSN`, it sends a scrubbed Sentry event. Otherwise it does nothing.
Never put personal data in `hint`. Uncaught errors are already reported by the hooks in
`bootstrap.dart`.

### `ApiClient` (`lib/core/network/api_client.dart`)

The only way datasources call the API: `get`, `post`, `put`, `delete` and `upload`.

- `path` is relative to `API_BASE_URL`. Use the constants in `ApiEndpoints`.
- `parse` receives the `data` field of the API's `{ success, message, data }` envelope. Pass
  `unwrap: false` to get the raw JSON instead.
- Every method returns the parsed value or throws an `AppException`. Repositories catch it and
  map it to a `Failure`.
- `upload` sends multipart data with a 120 s send timeout and reports progress. A cancel throws
  `RequestCancelledException`, which repositories turn into `UploadCancelled` (see
  `UploadOutcome`).
- The Bearer token, logging, connectivity check and error mapping are handled by the
  interceptors.

```dart
// In a remote datasource. UniversityModel is an example DTO (spec 005).
final universities = await apiClient.get(
  ApiEndpoints.universities,
  query: {'category': category},
  parse: (json) => [
    for (final item in json as List<Object?>)
      UniversityModel.fromJson(item as Map<String, Object?>),
  ],
);
```

## Troubleshooting

**The app stops at launch with `Bad state: Invalid environment: …`.** The build-time settings
are missing or wrong. The launch stops before any UI is shown, and the error is printed in the
console. With no `--dart-define-from-file` at all, the message is:

```text
Bad state: Invalid environment: FLAVOR is missing. run with `--dart-define-from-file=env/dev.json`; see README
```

(It says `env/prod.json` for the prod entry point.) Run with the flags shown in
[Run and build per flavor](#run-and-build-per-flavor), and check that the env file exists.

Other messages of the same kind:

- `FLAVOR is "dev" but this entry point needs "prod"`: the env file does not match the entry
  point. Use `env/prod.json` with `lib/main_prod.dart`, and `env/dev.json` with
  `lib/main_dev.dart`.
- `API_BASE_URL must not end with a slash`: remove the trailing `/`.
- `API_BASE_URL must use https` (prod), `must use https or http` (dev) or `must be an absolute URL`:
  fix the value in the env file.
- `SENTRY_DSN must be a Sentry DSN (https://<key>@<host>/<id>)`: fix the value, or leave it
  empty. This check runs in dev too.

**Odd build or analyzer errors after a fresh clone.** Check `flutter --version` (or
`fvm flutter --version`). It must be 3.35.5. Other versions are not supported.

**iOS build fails with missing pods or a missing `Generated.xcconfig`.** Run
`fvm flutter pub get`, then `cd ios && pod install`.

**CI fails on "Check generated code is committed".** The committed generated files are stale. Run both
generators (see [Code generation](#code-generation)) and commit the result.

**CI fails on formatting.** Run `fvm dart format lib test tool` and commit.

**CI fails on "Check design tokens".** A file outside `lib/core/theme/` has a literal color, size
or screen scaling, or imports `lib/app/dev/`. Run `dart run tool/check_design_tokens.dart` to see
the file and line, and use a token instead.
