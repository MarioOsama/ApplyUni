import 'dart:io';
import 'dart:ui';

import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/main_dev.dart' as dev_app;
import 'package:apply_uni_app/main_prod.dart' as prod_app;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/scenario.dart';
import 'support/shot_log.dart';
import 'support/shot_taker.dart';
import 'support/waits.dart';

// Which store the pictures are for: `appstore` (the default) or `play`.
const _target = String.fromEnvironment(
  'SHOTS_TARGET',
  defaultValue: 'appstore',
);
const _play = _target == 'play';

// The student the pictures are taken as: the throwaway dev-server account for
// the App Store (from GitHub secrets), the prod demo account for Play (from a
// private env file). Passed in the build's `--dart-define-from-file` and never
// printed.
const _user = String.fromEnvironment('SHOTS_USER');
const _password = String.fromEnvironment('SHOTS_PASSWORD');

// The store's folder names of the two languages.
const List<(AppLanguage, String)> _languages = _play
    ? [(AppLanguage.en, 'en-US'), (AppLanguage.ar, 'ar')]
    : [(AppLanguage.en, 'en-GB'), (AppLanguage.ar, 'ar-SA')];

// The programme of pictures 02 and 03: "Bachelor of Electrical and
// Electronics Engineering with Honours" at UCSI University, which Pick
// universities lists with Universiti Teknologi PETRONAS. All the
// universities that offer it have English names; many catalogue universities
// have Arabic names, which must not show in the English pictures (Maro,
// 2026-12-18).
const _programmeId = 931;

/// Store screenshots (spec 010): drives the real app and takes the seven
/// pictures of the shot list in English and in Arabic, signed in as a
/// student. The `SHOTS_TARGET` define picks the store:
///
/// - `appstore` (the default): the dev flavor on an iOS simulator, signed in
///   to the dev server. Run by `.github/workflows/store-screenshots.yml`.
/// - `play`: the prod flavor on a local Android emulator (API 35 or later,
///   for edge to edge), signed in to prod as the demo student. Run by hand:
///
/// ```sh
/// adb shell wm size 1080x1920  # Play phone screenshots: 9:16
/// SHOTS_OUT=build/store_screenshots SHOTS_DEVICE=phone \
///   fvm flutter drive --flavor prod \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/store_screenshots_test.dart \
///   --dart-define-from-file=<private env file> -d <emulator>
/// adb shell wm size reset
/// ```
///
/// The private env file stays outside the repository and holds `FLAVOR`
/// (`prod`), `API_BASE_URL`, `ENABLE_LOGGING` (`false`), `SHOTS_USER`,
/// `SHOTS_PASSWORD` and `SHOTS_TARGET` (`play`). Leave `SENTRY_DSN` out, so a
/// failing run reports nothing. The pictures are written to
/// `$SHOTS_OUT/native/<locale>/<SHOTS_DEVICE>_<NN>_<shot>.png`; they show the
/// app window only, so there are no status bar icons.
///
/// It reads and opens things only: it never taps Send, uploads, deletes,
/// saves a programme or edits the profile.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'store screenshots',
    (tester) async {
      expect(
        _target,
        anyOf('appstore', 'play'),
        reason: 'SHOTS_TARGET must be appstore or play',
      );
      expect(
        _play ? Platform.isAndroid : Platform.isIOS,
        isTrue,
        reason: _play
            ? 'the Play pictures are taken on an Android emulator '
                  '(SHOTS_TARGET=play)'
            : 'the pictures are taken on iOS simulators',
      );
      expect(_user, isNotEmpty, reason: 'SHOTS_USER is not set');
      expect(_password, isNotEmpty, reason: 'SHOTS_PASSWORD is not set');

      // bootstrap replaces the app-wide error handlers, as it does at
      // launch; flutter_test fails the test unless they are put back.
      final onError = FlutterError.onError;
      final onPlatformError = PlatformDispatcher.instance.onError;
      final allowBanner = WidgetsApp.debugAllowBannerOverride;
      try {
        // The debug banner is not part of the app.
        WidgetsApp.debugAllowBannerOverride = false;
        await (_play ? prod_app.main() : dev_app.main());
        await pumpFor(tester, const Duration(seconds: 3));
        await _run(tester, binding);
      } finally {
        FlutterError.onError = onError;
        PlatformDispatcher.instance.onError = onPlatformError;
        WidgetsApp.debugAllowBannerOverride = allowBanner;
      }
    },
    timeout: const Timeout(Duration(minutes: 25)),
  );
}

Future<void> _run(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding,
) async {
  final scenario = Scenario(tester);
  final taker = ShotTaker(binding);

  // English first, whatever language an earlier run saved.
  await scenario.setLanguage(AppLanguage.en);
  await scenario.signIn(user: _user, password: _password);

  await _prepare(scenario);

  for (final (language, folder) in _languages) {
    shotLog('language ${language.name}');
    await scenario.setLanguage(language);
    await _shots(scenario, taker, folder, language);
  }

  await scenario.setLanguage(AppLanguage.en);
}

// Opens the programme of pictures 02 and 03 and Pick universities once, in
// English, to fail early when the catalogue no longer fits (fewer than two
// universities, or an Arabic name). Read-only: nothing is sent and nothing is
// written to the account.
Future<void> _prepare(Scenario scenario) async {
  final saved = await scenario.savedCount();
  if (saved < 2) {
    shotLog('WARNING: the Saved list has fewer than two programmes');
  }
  await scenario.openProgrammeById(_programmeId);
  await scenario.openPickUniversities();
  scenario
    ..checkOfferings(english: true)
    ..clearSelection();
  await scenario.backToTabs();
}

// The seven pictures, in the order of the shot list, in the app's current
// [language].
Future<void> _shots(
  Scenario scenario,
  ShotTaker taker,
  String folder,
  AppLanguage language,
) async {
  final tester = scenario.tester;

  // 01 Explore, top of the screen, loaded.
  await scenario.openExplore();
  await settle(tester, scenario.l10n);
  await scrollToTop(tester);
  await taker.take('$folder/01_explore');

  // 02 A programme's details, at the top.
  await scenario.openProgrammeById(_programmeId);
  await scrollToTop(tester);
  await taker.take('$folder/02_programme');

  // 03 Pick universities with two or three ticked. Stops there: Send is
  // never reached.
  await scenario.openPickUniversities();
  scenario.checkOfferings(english: language == AppLanguage.en);
  await scenario.pickUniversities(3);
  await taker.take('$folder/03_apply');
  scenario.clearSelection();

  // 04 Saved.
  await scenario.openTab(AppTab.saved);
  await taker.take('$folder/04_saved');

  // 05 Applications.
  await scenario.openTab(AppTab.applications);
  await taker.take('$folder/05_applications');

  // 06 My documents.
  await scenario.openDocuments();
  await scrollToTop(tester);
  await taker.take('$folder/06_documents');

  // 07 Profile, with the account's email covered: the test account's address
  // must not be in a store picture. The cover is removed right after.
  await scenario.openProfile();
  final cover = await scenario.maskProfileEmail();
  try {
    await taker.take('$folder/07_profile');
  } finally {
    cover
      ..remove()
      ..dispose();
  }

  await scenario.backToTabs();
}
