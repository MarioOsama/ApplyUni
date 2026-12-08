/// Golden tests for the notification row (spec 008, T011): the highlighted
/// row (N.3) between unhighlighted ones, EN and AR.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_notification_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

/// N.3's rows: two unread (the second one highlighted), then two read (the
/// second one highlighted).
List<Widget> _rows(String language) {
  final en = language == 'en';
  final title = en ? 'Document needed' : 'مستند مطلوب';
  final body = en
      ? 'Please upload a clear copy of your passport’s photo page.'
      : 'يرجى رفع نسخة واضحة من صفحة الصورة في جواز سفرك.';
  final time = en ? '3h' : '3 س';
  return [
    for (final (unread, highlighted) in [
      (true, false),
      (true, true),
      (false, false),
      (false, true),
    ])
      AppNotificationRow(
        title: title,
        body: body,
        time: time,
        icon: AppIcons.bell,
        tone: AppNotificationTone.plain,
        unread: unread,
        highlighted: highlighted,
        onTap: () {},
      ),
  ];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'highlighted notification row golden ($language)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: 460,
          children: _rows(language),
          gutter: false,
          background: AppColors.white,
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile(
            'goldens/notification_row_highlighted_$language.png',
          ),
        );
      },
      skip: goldenSkip,
    );
  }
}
