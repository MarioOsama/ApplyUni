/// Golden tests for ST.3, the language sheet over the Profile tab (spec 009,
/// T057): EN and AR at 402 x 874 @1.0 and 360 x 640 @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';

import 'profile_golden_helpers.dart';

void main() {
  setUpAll(initGolden);

  profileGoldenMatrix('st3_language_sheet', (tester, locale, layout) async {
    await pumpProfileGolden(
      tester,
      student: laylaStudent,
      methods: passwordAndGoogle,
      locale: locale,
      layout: layout,
      languageSheet: true,
    );
  });
}
