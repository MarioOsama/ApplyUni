/// Golden tests for the in-app push banner (spec 008, T012, N.8): a short
/// notification and one cut by the line limits, EN and AR.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_push_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

/// N.8's banner, then one whose title and body are both too long.
List<Widget> _banners(String language) {
  final en = language == 'en';
  final title = en ? 'Document needed' : 'مستند مطلوب';
  final body = en
      ? 'Please upload a clear copy of your passport’s photo page.'
      : 'يرجى رفع نسخة واضحة من صفحة الصورة في جواز سفرك.';
  final longTitle = en
      ? 'Document needed to finish your application to the programme'
      : 'مستند مطلوب لإكمال طلبك إلى البرنامج التأسيسي الدولي الجديد';
  final longBody = en
      ? List.filled(8, 'Please upload a clear copy of your passport.').join(' ')
      : List.filled(8, 'يرجى رفع نسخة واضحة من جواز سفرك الآن.').join(' ');
  return [
    for (final (t, b) in [(title, body), (longTitle, longBody)])
      // A Builder: the token reads ScreenUtil, which exists only once the
      // app shell is pumped.
      Builder(
        builder: (context) => Padding(
          // N.8 floats the banner 10 in from each side of the screen.
          padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s10),
          child: AppPushBanner(
            title: t,
            body: b,
            semanticLabel: t,
            onTap: () {},
            onDismissed: () {},
          ),
        ),
      ),
  ];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'push banner golden ($language)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: 240,
          children: _banners(language),
          gutter: false,
        );
        // The mark loads asynchronously; without this the first golden shows
        // its placeholder.
        await tester.runAsync(
          () => precacheImage(
            AppPushBanner.mark,
            tester.element(find.byType(AppPushBanner).first),
          ),
        );
        await tester.pump();
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/push_banner_$language.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
