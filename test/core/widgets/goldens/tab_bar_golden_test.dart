/// Golden tests for the tab bar (spec 002, T095), in English and Arabic.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16). Regenerate them in the
/// CI image with the Docker command in quickstart §5.
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

/// The shell's four tabs, labelled in the active language.
List<AppTabItem> _items(BuildContext context) {
  final l10n = context.l10n;
  return [
    AppTabItem(icon: AppIcons.compass, label: l10n.tabExplore),
    AppTabItem(icon: AppIcons.heart, label: l10n.tabSaved),
    AppTabItem(icon: AppIcons.fileText, label: l10n.tabApplications),
    AppTabItem(icon: AppIcons.circleUser, label: l10n.tabProfile),
  ];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'tab bar golden ($language)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: 200,
          gutter: false,
          children: [
            // Builder gives the bars a context below the localizations.
            for (final selected in [0, 2])
              Builder(
                builder: (context) => AppTabBar(
                  currentIndex: selected,
                  onTap: (_) {},
                  items: _items(context),
                ),
              ),
          ],
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/tab_bar_$language.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
