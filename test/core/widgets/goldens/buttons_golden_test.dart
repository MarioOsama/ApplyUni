/// Golden tests for the buttons (spec 002, T095), in English and Arabic.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16). Regenerate them in the
/// CI image with the Docker command in quickstart §5.
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

/// One of each variant, then disabled and loading, labelled per language.
List<Widget> _buttons(String language) {
  final en = language == 'en';
  final label = en ? 'Apply now' : 'قدّم الآن';
  return [
    AppButton.primary(label: label, onPressed: () {}),
    AppButton.navy(label: label, onPressed: () {}),
    AppButton.outline(label: label, onPressed: () {}),
    AppButton.text(label: label, onPressed: () {}),
    AppButton.primary(label: label, icon: AppIcons.heart, onPressed: () {}),
    AppButton.primary(label: label),
    AppButton.outline(label: label),
    AppButton.primary(label: label, isLoading: true, onPressed: () {}),
  ];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'buttons golden ($language)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: 640,
          children: _buttons(language),
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/buttons_$language.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
