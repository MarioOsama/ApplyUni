import 'dart:io';
import 'dart:ui';

import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/main_dev.dart' as app;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/scenario.dart';
import 'support/shot_log.dart';
import 'support/shot_taker.dart';
import 'support/waits.dart';

// The throwaway dev-server student the pictures are taken as. Passed in the
// build's `--dart-define-from-file`, from GitHub secrets, and never printed.
const _user = String.fromEnvironment('SHOTS_USER');
const _password = String.fromEnvironment('SHOTS_PASSWORD');

// The App Store folder names of the two languages.
const List<(AppLanguage, String)> _languages = [
  (AppLanguage.en, 'en-GB'),
  (AppLanguage.ar, 'ar-SA'),
];

// How many universities of Explore's carousel, and programmes of each, are
// tried to find one that more than one university offers (Pick universities
// needs two or three to tick).
const _universitiesToTry = 3;
const _programmesToTry = 3;

/// Store screenshots (spec 010): drives the dev flavor of the real app on an
/// iOS simulator and takes the seven pictures of the shot list in English
/// and in Arabic, signed in as a dev-server student.
///
/// It reads and opens things only: it never taps Send, uploads, deletes,
/// saves a programme or edits the profile. Run by
/// `.github/workflows/store-screenshots.yml` through `flutter drive`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'store screenshots',
    (tester) async {
      expect(
        Platform.isIOS,
        isTrue,
        reason: 'the pictures are taken on iOS simulators',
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
        await app.main();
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

  final pick = await _prepare(scenario);

  for (final (language, folder) in _languages) {
    shotLog('language ${language.name}');
    await scenario.setLanguage(language);
    await _shots(scenario, taker, folder, pick);
  }

  await scenario.setLanguage(AppLanguage.en);
}

// Finds the programme to show. Read-only: it opens a few programmes and
// applies far enough to count the universities that offer each (nothing is
// sent, and nothing is written to the account). Returns the first programme
// with at least two universities; without one, the first programme.
Future<ProgrammePick> _prepare(Scenario scenario) async {
  final saved = await scenario.savedCount();
  if (saved < 2) {
    shotLog('WARNING: the Saved list has fewer than two programmes');
  }
  ProgrammePick? found;
  var tried = 0;
  search:
  for (var u = 0; u < _universitiesToTry; u++) {
    for (var p = 0; p < _programmesToTry; p++) {
      try {
        final universities = await scenario.openUniversity(u);
        if (u >= universities) break;
        final programmes = await scenario.openProgramme(p);
        if (p >= programmes) break;
        tried++;
        final offered = await scenario.openPickUniversities();
        scenario.clearSelection();
        if (offered >= 2) {
          found = (university: u, programme: p);
          break search;
        }
      } on TestFailure {
        // One programme that will not open must not end the search.
        shotLog('programme $u/$p skipped');
        scenario.clearSelection();
        await scenario.backToTabs();
      }
    }
  }
  await scenario.backToTabs();
  shotLog('looked at $tried programmes');
  if (found == null) {
    shotLog(
      'WARNING: no programme with two universities; Pick universities '
      'will show one',
    );
  }
  return found ?? (university: 0, programme: 0);
}

// The seven pictures, in the order of the shot list, in the app's current
// language.
Future<void> _shots(
  Scenario scenario,
  ShotTaker taker,
  String folder,
  ProgrammePick pick,
) async {
  final tester = scenario.tester;

  // 01 Explore, top of the screen, loaded.
  await scenario.openExplore();
  await settle(tester, scenario.l10n);
  await scrollToTop(tester);
  await taker.take('$folder/01_explore');

  // 02 A programme's details, at the top.
  await scenario.openUniversity(pick.university);
  await scenario.openProgramme(pick.programme);
  await scrollToTop(tester);
  await taker.take('$folder/02_programme');

  // 03 Pick universities with two or three ticked. Stops there: Send is
  // never reached.
  await scenario.openPickUniversities();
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

  // 07 Notifications.
  await scenario.openNotifications();
  await scrollToTop(tester);
  await taker.take('$folder/07_notifications');

  await scenario.backToTabs();
}
