import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:apply_uni_app/core/widgets/app_offline_state.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _title = {'en': "You're offline", 'ar': 'أنت غير متصل'};
const _body = {
  'en':
      'Connect to Wi-Fi or mobile data to see universities and track your '
      'applications. We will reload as soon as you are back.',
  'ar':
      'اتصل بشبكة Wi-Fi أو بيانات الجوال لعرض الجامعات ومتابعة طلباتك. '
      'سنعيد التحميل فور عودة الاتصال.',
};

String _s(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

void main() {
  testWidgets('renders a neutral wifi-off EmptyState with no action when '
      'onRetry is null', (tester) async {
    await forEachLayout(
      tester,
      (context) =>
          AppOfflineState(title: _s(context, _title), body: _s(context, _body)),
      (layout) {
        expectNoOverflow(tester);
        final state = tester.widget<AppEmptyState>(find.byType(AppEmptyState));
        expect(state.tone, AppEmptyTone.neutral);
        expect(state.icon, AppIcons.wifiOff);
        final bubble = tester.widget<IconBubble>(find.byType(IconBubble));
        expect(bubble.icon, AppIcons.wifiOff);
        expect(bubble.background, AppColors.white);
        expect(bubble.borderColor, AppColors.line);
        expect(bubble.iconColor, AppColors.navy);
        expect(find.text(_title[layout.locale.languageCode]!), findsOneWidget);
        expect(find.text(_body[layout.locale.languageCode]!), findsOneWidget);
        expect(find.byType(AppButton), findsNothing);
      },
    );
  });

  testWidgets('with onRetry, a localized Retry action calls it', (
    tester,
  ) async {
    var retries = 0;
    await forEachLayout(
      tester,
      (context) => AppOfflineState(
        title: _s(context, _title),
        body: _s(context, _body),
        onRetry: () => retries++,
      ),
      (_) async {
        expectNoOverflow(tester);
        final retry = find.byType(AppButton);
        expect(retry, findsOneWidget);
        expectLocalizedLabel(
          tester,
          retry,
          en: AppLocalizationsEn().actionRetry,
          ar: AppLocalizationsAr().actionRetry,
        );
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
        await tester.tap(retry);
      },
    );
    expect(retries, ComponentLayout.all.length);
  });

  testWidgets('a retryLabel replaces "Retry" (spec 005\'s "Try again")', (
    tester,
  ) async {
    var retries = 0;
    await forEachLayout(
      tester,
      (context) => AppOfflineState(
        title: _s(context, _title),
        body: _s(context, _body),
        onRetry: () => retries++,
        retryLabel: Localizations.localeOf(context).languageCode == 'ar'
            ? 'حاول مجدداً'
            : 'Try again',
      ),
      (layout) async {
        expectNoOverflow(tester);
        final button = find.byType(AppButton);
        expectLocalizedLabel(
          tester,
          button,
          en: 'Try again',
          ar: 'حاول مجدداً',
        );
        await tester.tap(button);
      },
    );
    expect(retries, ComponentLayout.all.length);
  });
}
