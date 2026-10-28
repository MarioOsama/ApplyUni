import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_app.dart';

/// The page test standard's screen (tasks.md, "PTS" 1): a 360 × 640 phone
/// at text scale 1.3.
const Size authSmallPhone = Size(360, 640);

/// PTS 1's text scale.
const double authLargeTextScale = 1.3;

/// PTS 1's keyboard height.
const double authKeyboardInset = 300;

/// Both languages, for loops over PTS 1.
const List<Locale> authLocales = [Locale('en'), Locale('ar')];

/// Pumps [page] at PTS 1's size and text scale in [locale].
///
/// With [keyboard], a [authKeyboardInset] keyboard covers the bottom of the
/// screen, as `MediaQuery.viewInsets` reports it on a device.
Future<void> pumpAuthPage(
  WidgetTester tester,
  Widget page, {
  Locale locale = const Locale('en'),
  bool keyboard = false,
  bool settle = true,
}) async {
  if (keyboard) setKeyboard(tester, open: true);
  await tester.pumpApp(
    page,
    locale: locale,
    size: authSmallPhone,
    textScale: authLargeTextScale,
    settle: settle,
  );
}

/// Opens or closes the fake keyboard; the app sees it on the next frame.
void setKeyboard(WidgetTester tester, {required bool open}) {
  tester.view.viewInsets = open
      ? const FakeViewPadding(bottom: authKeyboardInset)
      : FakeViewPadding.zero;
  addTearDown(tester.view.resetViewInsets);
}

/// Fails unless all of [finder] is on screen, above the keyboard when it is
/// open (PTS 1).
void expectVisible(WidgetTester tester, Finder finder, {String? reason}) {
  final view = tester.view;
  final bottom =
      view.physicalSize.height / view.devicePixelRatio -
      view.viewInsets.bottom / view.devicePixelRatio;
  final rect = tester.getRect(finder);
  expect(
    rect.top >= 0 && rect.bottom <= bottom + 0.5,
    isTrue,
    reason:
        '${reason ?? finder.describeMatch(Plurality.one)}: $rect is not '
        'within 0…$bottom',
  );
}

/// PTS 3: every tappable control is labelled and at least 48 × 48.
Future<void> expectAccessibleTargets(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  handle.dispose();
}
