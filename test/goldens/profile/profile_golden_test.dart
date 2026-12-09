/// Golden tests for the Profile frames (spec 009, T050): PR.1 the Profile
/// tab, PR.2 the full-length tab, PR.3 Profile details, PR.4 Profile details
/// for an Apple account on a private relay, PR.7 offline, and ST.1 the
/// Apple-only account with notifications off. EN and AR at 402 x 874 @1.0
/// (taller for the full-length frames) and 360 x 640 @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:flutter/painting.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import 'profile_golden_helpers.dart';

void main() {
  setUpAll(initGolden);

  profileGoldenMatrix('pr1_profile_tab', (tester, locale, layout) async {
    await pumpProfileGolden(
      tester,
      student: laylaStudent,
      methods: passwordAndGoogle,
      locale: locale,
      layout: layout,
    );
  });

  profileGoldenMatrix(
    'pr2_profile_tab_full',
    (tester, locale, layout) async {
      await pumpProfileGolden(
        tester,
        student: laylaStudent,
        methods: passwordAndGoogle,
        locale: locale,
        layout: layout,
      );
    },
    designSize: const Size(402, 1429),
    designSuffix: '402x1429_1_0',
  );

  profileGoldenMatrix('pr3_profile_details', (tester, locale, layout) async {
    await pumpDetailsGolden(
      tester,
      student: laylaStudent,
      methods: passwordAndGoogle,
      locale: locale,
      layout: layout,
    );
  });

  profileGoldenMatrix('pr4_profile_details_apple', (
    tester,
    locale,
    layout,
  ) async {
    await pumpDetailsGolden(
      tester,
      student: appleStudent,
      methods: appleOnly,
      locale: locale,
      layout: layout,
    );
  });

  profileGoldenMatrix('pr7_profile_offline', (tester, locale, layout) async {
    await pumpProfileGolden(
      tester,
      student: laylaStudent,
      methods: passwordAndGoogle,
      locale: locale,
      layout: layout,
      offline: true,
    );
  });

  profileGoldenMatrix(
    'st1_settings_apple_only',
    (tester, locale, layout) async {
      await pumpProfileGolden(
        tester,
        student: appleStudent,
        methods: appleOnly,
        locale: locale,
        layout: layout,
        notificationsOn: false,
      );
    },
    designSize: const Size(402, 1388),
    designSuffix: '402x1388_1_0',
  );
}
