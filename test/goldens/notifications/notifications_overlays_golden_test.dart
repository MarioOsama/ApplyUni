/// Golden tests for the notifications pieces drawn over other screens (spec
/// 008, T054): N.6 the pre-prompt sheet, N.8 the in-app push banner and N.5
/// Explore's unread badge (a small count and the "9+" cap). EN and AR at
/// 402 x 874 @1.0 and 360 x 640 @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/app_push_banner.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_root.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/explore_header.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_foreground_push_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/push_banner_host.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';
import 'notifications_golden_helpers.dart';

class _MockWatch extends Mock implements WatchForegroundPushUseCase {}

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

/// Loads the bundled logo, which otherwise paints its placeholder in the
/// first frame.
Future<void> _precacheLogo(WidgetTester tester) async {
  await tester.runAsync(
    () => precacheImage(
      AppBarRoot.logo,
      tester.element(find.byType(Scaffold).first),
    ),
  );
  await tester.pump();
}

/// Explore's header with the bell badge showing [count].
Future<Finder?> _pumpBadge(
  WidgetTester tester,
  Locale locale,
  GoldenLayout layout,
  int count,
) async {
  await tester.pumpApp(
    Scaffold(
      backgroundColor: AppColors.white,
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: ExploreHeader(
          unreadCount: count,
          onBell: () {},
          onLanguage: () {},
        ),
      ),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
  );
  await _precacheLogo(tester);
  return null;
}

void main() {
  setUpAll(initGolden);

  // N.5: three unread, then twelve, which Explore caps at "9+".
  goldenMatrix(
    'n5_badge_3',
    (tester, locale, layout) => _pumpBadge(tester, locale, layout, 3),
  );
  goldenMatrix(
    'n5_badge_9_plus',
    (tester, locale, layout) => _pumpBadge(tester, locale, layout, 12),
  );

  // N.6: the sheet over a bare Ghost page, scrim and all.
  goldenMatrix('n6_pre_prompt', (tester, locale, layout) async {
    await tester.pumpApp(
      const Scaffold(backgroundColor: AppColors.ghost),
      locale: locale,
      size: layout.$1,
      textScale: layout.$2,
    );
    unawaited(showPrePromptSheet(tester.element(find.byType(Scaffold))));
    await tester.pumpAndSettle();
    return null;
  });

  // N.8: the real host, over Explore's header, with a push that has just
  // arrived. The banner is drawn under a status bar.
  goldenMatrix('n8_push_banner', (tester, locale, layout) async {
    final watch = _MockWatch();
    final load = _MockLoad();
    final messages = StreamController<PushMessage>.broadcast();
    addTearDown(messages.close);
    when(() => watch(const NoParams())).thenAnswer((_) => messages.stream);
    when(
      () => load(const LoadNotificationsParams(force: true)),
    ).thenAnswer((_) async => const Left(Failure.unknown()));

    final en = locale.languageCode == 'en';
    tester.view
      ..physicalSize = layout.$1
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(402, 874),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.light(locale),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, navigator) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(layout.$2),
              padding: const EdgeInsets.only(top: 24),
            ),
            child: PushBannerHost(
              signedIn: true,
              watchMessages: watch,
              loadNotifications: load,
              isListOpen: () => false,
              onTap: (_) {},
              child: navigator!,
            ),
          ),
          home: const Scaffold(
            backgroundColor: AppColors.white,
            body: Align(
              alignment: AlignmentDirectional.topStart,
              child: ExploreHeader(unreadCount: 4),
            ),
          ),
        ),
      ),
    );
    await _precacheLogo(tester);
    messages.add(
      PushMessage(
        notificationId: 102,
        title: en ? 'Document needed' : 'مستند مطلوب',
        body: en
            ? 'Please upload a clear copy of your passport’s photo page.'
            : 'يرجى رفع نسخة واضحة من صفحة الصورة في جواز سفرك.',
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(
      () => precacheImage(
        AppPushBanner.mark,
        tester.element(find.byType(AppPushBanner)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    return null;
  });
}
