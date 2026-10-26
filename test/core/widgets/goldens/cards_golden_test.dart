/// Golden tests for the list and university cards (spec 002, T095), EN+AR.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16). Regenerate them in the
/// CI image with the Docker command in quickstart §5.
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_list_card.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/app_university_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

/// A list card of rows, then a full and a compact university card.
///
/// Images are null, so the placeholders show and no network is touched.
List<Widget> _cards(String language) {
  final en = language == 'en';
  return [
    AppListCard(
      rows: [
        AppListRow(
          title: en ? 'MAHSA University' : 'جامعة ماهسا',
          subtitle: en ? 'Malaysia · 1900 / year' : 'ماليزيا · 1900 / سنة',
          leading: const AppRowLeading.logo(null),
          trailing: AppRowTrailing.heart,
        ),
        AppListRow(
          title: en ? 'Diploma in Accounting' : 'دبلوم المحاسبة',
          subtitle: en ? '2 Years' : 'سنتان',
          leading: const AppRowLeading.icon(AppIcons.fileCheck),
          trailing: AppRowTrailing.chevron,
        ),
        AppListRow(
          title: en ? 'Passport' : 'جواز السفر',
          subtitle: 'passport.jpg · 1.1 MB',
          leading: const AppRowLeading.icon(AppIcons.fileCheck),
          trailing: AppRowTrailing.check,
        ),
      ],
    ),
    AppUniversityCard.full(
      name: en ? 'Asia Pacific University (APU)' : 'جامعة آسيا والمحيط الهادئ',
      country: en ? 'Malaysia' : 'ماليزيا',
      stats: [
        (label: en ? 'Fees from' : 'الرسوم من', value: '5800'),
        (label: en ? 'Programmes' : 'البرامج', value: '120'),
        (label: en ? 'Ranking' : 'الترتيب', value: '#4'),
      ],
    ),
    AppUniversityCard.compact(
      name: en ? 'MAHSA University' : 'جامعة ماهسا',
      fee: r'$1,900',
    ),
  ];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'cards golden ($language)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: 900,
          children: _cards(language),
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/cards_$language.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
