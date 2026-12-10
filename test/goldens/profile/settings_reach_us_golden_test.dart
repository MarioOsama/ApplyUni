/// Golden tests for ST.9 and ST.10, the WhatsApp and Call us sheets over the
/// Profile tab (spec 009, T064): EN and AR at 402 x 874 @1.0 and 360 x 640
/// @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import 'profile_golden_helpers.dart';

void main() {
  setUpAll(initGolden);

  for (final (name, kind) in [
    ('st9_whatsapp_sheet', ReachUsKind.whatsApp),
    ('st10_call_sheet', ReachUsKind.call),
  ]) {
    profileGoldenMatrix(name, (tester, locale, layout) async {
      await pumpProfileGolden(
        tester,
        student: laylaStudent,
        methods: passwordAndGoogle,
        locale: locale,
        layout: layout,
        reachSheet: kind,
      );
    });
  }
}
