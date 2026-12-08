import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/widgets/app_push_banner.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/load_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_foreground_push_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/push_banner_host.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';

class _MockWatch extends Mock implements WatchForegroundPushUseCase {}

class _MockLoad extends Mock implements LoadNotificationsUseCase {}

const _forced = LoadNotificationsParams(force: true);

const _first = PushMessage(
  notificationId: 102,
  title: 'Document needed',
  body: 'Please upload a clear copy of your passport.',
);
const _second = PushMessage(
  notificationId: 103,
  title: 'We could not reach you',
  body: 'Tap to check your number.',
);

/// The in-app banner host (spec 008 T045, R13, FR-023, FR-032): which pushes
/// it shows, drops or only refreshes for, the 4 s, the replacement, the swipe
/// and the tap, in `en` and `ar`. Time is the test clock's.
void main() {
  late _MockWatch watch;
  late _MockLoad load;
  late StreamController<PushMessage> messages;
  late ValueNotifier<bool> signedIn;
  late bool listOpen;
  late List<PushMessage> tapped;
  late int pageTaps;

  setUp(() {
    watch = _MockWatch();
    load = _MockLoad();
    messages = StreamController<PushMessage>.broadcast();
    signedIn = ValueNotifier(true);
    listOpen = false;
    tapped = [];
    pageTaps = 0;
    when(() => watch(const NoParams())).thenAnswer((_) => messages.stream);
    when(
      () => load(_forced),
    ).thenAnswer((_) async => const Left(Failure.unknown()));
  });

  tearDown(() async {
    await messages.close();
    signedIn.dispose();
  });

  Future<void> pumpHost(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool supportsAnnounce = false,
    double statusBar = 0,
    bool disableAnimations = false,
  }) async {
    tester.view
      ..physicalSize = size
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
          // Where the app puts it: around the navigator, above every route.
          builder: (context, navigator) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              supportsAnnounce: supportsAnnounce,
              disableAnimations: disableAnimations,
              padding: EdgeInsets.only(top: statusBar),
            ),
            child: ValueListenableBuilder<bool>(
              valueListenable: signedIn,
              builder: (_, isSignedIn, _) => PushBannerHost(
                signedIn: isSignedIn,
                watchMessages: watch,
                loadNotifications: load,
                isListOpen: () => listOpen,
                onTap: tapped.add,
                child: navigator!,
              ),
            ),
          ),
          home: Scaffold(
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => pageTaps++,
              child: const SizedBox.expand(child: Text('Page')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> push(WidgetTester tester, PushMessage message) async {
    messages.add(message);
    await tester.pump();
    // A ticker's clock starts at its first frame: this frame is the start of
    // the entrance, so the next pump counts from it.
    await tester.pump(const Duration(milliseconds: 1));
  }

  Finder banner() => find.byType(AppPushBanner);

  group('a signed-in student, away from the list', () {
    testWidgets('refreshes the list (forced) and shows the banner with the '
        'title and the text', (tester) async {
      await pumpHost(tester);
      expect(banner(), findsNothing);

      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      verify(() => load(_forced)).called(1);
      expect(banner(), findsOneWidget);
      expect(find.text('Document needed'), findsOneWidget);
      expect(
        find.text('Please upload a clear copy of your passport.'),
        findsOneWidget,
      );
      // Nothing else on screen was disturbed.
      expect(find.text('Page'), findsOneWidget);
      await tester.pump(PushBannerHost.visibleFor);
    });

    testWidgets('hides by itself after 4 seconds, not before', (tester) async {
      await pumpHost(tester);
      await push(tester, _first);

      await tester.pump(const Duration(milliseconds: 3900));
      expect(banner(), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      expect(banner(), findsNothing);
      expect(PushBannerHost.visibleFor, const Duration(seconds: 4));
    });

    testWidgets('a newer message replaces it and restarts the 4 seconds', (
      tester,
    ) async {
      await pumpHost(tester);
      await push(tester, _first);
      await tester.pump(const Duration(seconds: 3));

      await push(tester, _second);
      await tester.pump(const Duration(milliseconds: 200));

      expect(banner(), findsOneWidget);
      expect(find.text('Document needed'), findsNothing);
      expect(find.text('We could not reach you'), findsOneWidget);
      // Both messages refreshed the list.
      verify(() => load(_forced)).called(2);

      // 3 s after the second message the first one's 4 s are long over, and
      // the second is still up.
      await tester.pump(const Duration(milliseconds: 2900));
      expect(banner(), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(banner(), findsNothing);
    });

    testWidgets('a swipe up dismisses it and nothing is left pending', (
      tester,
    ) async {
      await pumpHost(tester);
      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.fling(banner(), const Offset(0, -300), 1500);
      await tester.pumpAndSettle();

      expect(banner(), findsNothing);
      expect(tapped, isEmpty);
      // The 4 s timer was cancelled: the test would fail on a pending timer.
    });

    testWidgets('a tap hands the message to onTap and removes the banner', (
      tester,
    ) async {
      await pumpHost(tester);
      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.byType(InteractiveSurface));
      await tester.pump();

      expect(tapped, [_first]);
      expect(banner(), findsNothing);
    });

    testWidgets('a message after a dismissed banner shows a new banner', (
      tester,
    ) async {
      await pumpHost(tester);
      await push(tester, _first);
      await tester.fling(banner(), const Offset(0, -300), 1500);
      await tester.pumpAndSettle();

      await push(tester, _second);
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('We could not reach you'), findsOneWidget);
      await tester.pump(PushBannerHost.visibleFor);
    });

    testWidgets('the page under the banner keeps its taps', (tester) async {
      await pumpHost(tester);
      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tapAt(const Offset(200, 500));
      await tester.pump();

      expect(pageTaps, 1);
      expect(banner(), findsOneWidget);
      await tester.pump(PushBannerHost.visibleFor);
    });

    testWidgets('a push with only a title shows one line; with only a text, '
        "the text takes the title's line", (tester) async {
      await pumpHost(tester);

      await push(tester, const PushMessage(notificationId: 1, title: 'Only'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Only'), findsOneWidget);
      expect(
        tester
            .widgetList<Text>(
              find.descendant(of: banner(), matching: find.byType(Text)),
            )
            .length,
        1,
      );

      await push(tester, const PushMessage(notificationId: 2, body: 'Just'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Just'), findsOneWidget);
      expect(find.text('Only'), findsNothing);
      await tester.pump(PushBannerHost.visibleFor);
    });

    testWidgets('a push with neither title nor text only refreshes', (
      tester,
    ) async {
      await pumpHost(tester);

      await push(tester, const PushMessage(notificationId: 9));

      verify(() => load(_forced)).called(1);
      expect(banner(), findsNothing);
    });

    testWidgets('a stream error changes nothing and later messages still '
        'show', (tester) async {
      await pumpHost(tester);

      messages.addError(StateError('plugin'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      expect(banner(), findsOneWidget);
      await tester.pump(PushBannerHost.visibleFor);
    });

    testWidgets('the subscription ends with the host', (tester) async {
      await pumpHost(tester);
      expect(messages.hasListener, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());

      expect(messages.hasListener, isFalse);
    });
  });

  group('on the list', () {
    testWidgets('refreshes it and shows no banner (FR-023)', (tester) async {
      listOpen = true;
      await pumpHost(tester);

      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      verify(() => load(_forced)).called(1);
      expect(banner(), findsNothing);
    });

    testWidgets('is asked per message: it shows again once the list is '
        'closed', (tester) async {
      listOpen = true;
      await pumpHost(tester);
      await push(tester, _first);
      expect(banner(), findsNothing);

      listOpen = false;
      await push(tester, _second);
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('We could not reach you'), findsOneWidget);
      await tester.pump(PushBannerHost.visibleFor);
    });
  });

  group('nobody signed in (FR-032)', () {
    testWidgets('a message is dropped: no refresh and no banner', (
      tester,
    ) async {
      signedIn.value = false;
      await pumpHost(tester);

      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      verifyNever(() => load(_forced));
      expect(banner(), findsNothing);
    });

    testWidgets('a sign-in starts it working without a new subscription', (
      tester,
    ) async {
      signedIn.value = false;
      await pumpHost(tester);
      await push(tester, _first);
      verifyNever(() => load(_forced));

      signedIn.value = true;
      await tester.pump();
      await push(tester, _second);
      await tester.pump(const Duration(milliseconds: 200));

      verify(() => load(_forced)).called(1);
      expect(find.text('We could not reach you'), findsOneWidget);
      await tester.pump(PushBannerHost.visibleFor);
    });

    testWidgets('signing out takes a banner on screen away at once, and its '
        'timer with it', (tester) async {
      await pumpHost(tester);
      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));
      expect(banner(), findsOneWidget);

      signedIn.value = false;
      await tester.pump();

      expect(banner(), findsNothing);
    });
  });

  group('screen readers', () {
    late List<Map<Object?, Object?>> announced;

    setUp(() => announced = []);

    Future<void> listen(WidgetTester tester) async {
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            (message) async {
              final event = message as Map<Object?, Object?>;
              if (event['type'] == 'announce') {
                announced.add(event['data']! as Map<Object?, Object?>);
              }
              return null;
            },
          );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            ),
      );
    }

    testWidgets("the banner is announced once, in the app's language, with "
        'the title as sent', (tester) async {
      await listen(tester);
      for (final (locale, expected) in [
        (
          const Locale('en'),
          AppLocalizationsEn().notificationsBannerLabel('Document needed'),
        ),
        (
          const Locale('ar'),
          AppLocalizationsAr().notificationsBannerLabel('Document needed'),
        ),
      ]) {
        announced.clear();
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpHost(tester, locale: locale, supportsAnnounce: true);

        await push(tester, _first);
        await tester.pump(const Duration(milliseconds: 200));

        expect(announced, hasLength(1), reason: '$locale');
        expect(announced.single['message'], expected, reason: '$locale');
        expect(expected, contains('Document needed'));
        await tester.pump(PushBannerHost.visibleFor);
      }
    });

    testWidgets("the banner's own label is the same text, and the newest "
        'message is announced too', (tester) async {
      await listen(tester);
      final handle = tester.ensureSemantics();
      await pumpHost(tester, supportsAnnounce: true);

      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.bySemanticsLabel(
          RegExp('New notification: Document needed'),
        ),
        findsOneWidget,
      );
      await push(tester, _second);
      await tester.pump(const Duration(milliseconds: 200));

      expect(announced.map((a) => a['message']), [
        'New notification: Document needed',
        'New notification: We could not reach you',
      ]);
      await tester.pump(PushBannerHost.visibleFor);
      handle.dispose();
    });

    testWidgets('a platform that cannot announce gets no announcement', (
      tester,
    ) async {
      await listen(tester);
      await pumpHost(tester);

      await push(tester, _first);
      await tester.pump(const Duration(milliseconds: 200));

      expect(announced, isEmpty);
      await tester.pump(PushBannerHost.visibleFor);
    });

    testWidgets('no announcement while the list is open or nobody is signed '
        'in', (tester) async {
      await listen(tester);
      listOpen = true;
      await pumpHost(tester, supportsAnnounce: true);
      await push(tester, _first);
      listOpen = false;
      signedIn.value = false;
      await tester.pump();
      await push(tester, _second);

      expect(announced, isEmpty);
    });
  });

  group('layout (PTS)', () {
    final long = <String, PushMessage>{
      'en': PushMessage(
        notificationId: 1,
        title: 'مستند مطلوب لإكمال طلبك إلى البرنامج التأسيسي الدولي الجديد',
        body: List.filled(
          15,
          'Please upload a clear copy of your passport.',
        ).join(' ').substring(0, 400),
      ),
      'ar': PushMessage(
        notificationId: 1,
        title: 'Document needed to finish your application to the programme',
        body: List.filled(
          15,
          'يرجى رفع نسخة واضحة من جواز سفرك الآن.',
        ).join(' ').substring(0, 400),
      ),
    };

    testWidgets('under the status bar, inset by the margin, no overflow with '
        'a 400-character text at 360 x 640 and text scale 1.3, in en and ar', (
      tester,
    ) async {
      const statusBar = 47.0;
      for (final locale in ComponentLayout.locales) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpHost(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          statusBar: statusBar,
        );

        await push(tester, long[locale.languageCode]!);
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull, reason: '$locale');
        final rect = tester.getRect(banner());
        expect(rect.top, greaterThanOrEqualTo(statusBar), reason: '$locale');
        expect(rect.left, moreOrLessEquals(AppSpacing.s10), reason: '$locale');
        expect(
          ComponentLayout.smallSize.width - rect.right,
          moreOrLessEquals(AppSpacing.s10),
          reason: '$locale',
        );
        expect(
          tester.getSize(find.byType(InteractiveSurface)).height,
          greaterThanOrEqualTo(AppSizes.minTapTarget),
          reason: '$locale',
        );
        await tester.pump(PushBannerHost.visibleFor);
      }
    });

    testWidgets('settles under the bar after dropping in; with reduced '
        'motion it is there at once', (tester) async {
      await pumpHost(tester, statusBar: 47);

      await push(tester, _first);
      final start = tester.getRect(banner()).top;
      await tester.pump(const Duration(milliseconds: 200));
      final end = tester.getRect(banner()).top;
      expect(start, lessThan(end));
      expect(end, greaterThanOrEqualTo(47));
      await tester.pump(PushBannerHost.visibleFor);

      await pumpHost(tester, statusBar: 47, disableAnimations: true);
      await push(tester, _second);
      expect(tester.getRect(banner()).top, moreOrLessEquals(end));
      await tester.pump(PushBannerHost.visibleFor);
    });
  });
}
