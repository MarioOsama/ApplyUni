/// Shared setup for the notifications goldens (spec 008, T054).
///
/// Goldens run only on Linux: Windows and macOS rasterize text and
/// anti-aliasing differently, so a baseline made there never matches CI
/// (research R16).
///
/// The matrix is the two extremes of the page test standard: the design frame
/// (402 x 874 at text scale 1.0) and the smallest phone with large text
/// (360 x 640 at 1.3), each in English and Arabic.
library;

import 'dart:io';

import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/notifications/notifications_mocks.dart';
import '../../helpers/pump_app.dart';

/// True off Linux, where goldens are skipped.
final bool goldenSkip = !Platform.isLinux;

/// A fixed "now": the rows' ages are the same on every run.
final DateTime goldenNow = DateTime(2026, 12, 3, 12);

/// One screen and text scale a frame is drawn at, with the suffix its PNGs
/// carry.
typedef GoldenLayout = (Size size, double scale, String suffix);

/// The two extremes (see the library comment).
const List<GoldenLayout> goldenLayouts = [
  (Size(402, 874), 1.0, '402x874_1_0'),
  (Size(360, 640), 1.3, '360x640_1_3'),
];

/// Loads the date symbols the rows' times need and hides the debug banner,
/// which would otherwise be painted in a corner of every full-screen capture.
Future<void> initGolden() async {
  WidgetsApp.debugAllowBannerOverride = false;
  await initializeDateFormatting('en');
  await initializeDateFormatting('ar');
}

/// Registers one `testWidgets` per language and layout for the frame [name];
/// the PNG is `goldens/<name>_<language>_<suffix>.png`.
///
/// [run] pumps the frame and returns the finder to capture, or null for the
/// whole screen.
void goldenMatrix(
  String name,
  Future<Finder?> Function(WidgetTester tester, Locale locale, GoldenLayout l)
  run,
) {
  for (final language in ['en', 'ar']) {
    for (final layout in goldenLayouts) {
      testWidgets(
        '$name golden ($language, ${layout.$3})',
        (tester) async {
          final target = await run(tester, Locale(language), layout);
          expect(tester.takeException(), isNull, reason: 'overflow or error');
          await expectLater(
            target ?? find.byType(MaterialApp),
            matchesGoldenFile('goldens/${name}_${language}_${layout.$3}.png'),
          );
          // Ends every timer and animation the frame started.
          await tester.pumpWidget(const SizedBox.shrink());
        },
        skip: goldenSkip,
      );
    }
  }
}

/// A notification with the fixed sample text of [language].
AppNotification sampleNotification(
  String language,
  int index, {
  required bool read,
  DateTime? sentAt,
}) {
  final en = language == 'en';
  final titles = en
      ? [
          'Document needed',
          'Your application was received',
          'New programme matches your search',
          'Welcome to Apply Uni',
          'Check your phone number',
        ]
      : [
          'مستند مطلوب',
          'تم استلام طلبك',
          'برنامج جديد يناسب بحثك',
          'مرحباً بك في أبلاي يوني',
          'تحقق من رقم هاتفك',
        ];
  final bodies = en
      ? [
          'Please upload a clear copy of your passport’s photo page.',
          'We sent it to the university and will tell you what happens next.',
          'Computer Science at a university you saved has open seats.',
          'Find a programme and apply in a few taps.',
          'We could not reach you on the number in your profile.',
        ]
      : [
          'يرجى رفع نسخة واضحة من صفحة الصورة في جواز سفرك.',
          'أرسلناه إلى الجامعة وسنخبرك بما سيحدث بعد ذلك.',
          'يوجد مقاعد متاحة في علوم الحاسوب بجامعة حفظتها.',
          'اعثر على برنامج وقدّم بخطوات قليلة.',
          'لم نتمكن من الوصول إليك على الرقم في ملفك الشخصي.',
        ];
  return AppNotification(
    id: index + 1,
    title: titles[index],
    body: bodies[index],
    sentAt: sentAt,
    isRead: read,
  );
}

/// The list's rows: two unread ("New"), then three read ("Earlier", the last
/// with no time).
NotificationsListState sampleContent(
  String language, {
  int? highlightId,
  bool notificationsOff = false,
}) => NotificationsListState(
  view: NotificationsListView.content,
  newItems: [
    sampleNotification(
      language,
      0,
      read: false,
      sentAt: goldenNow.subtract(const Duration(hours: 1)),
    ),
    sampleNotification(
      language,
      1,
      read: false,
      sentAt: goldenNow.subtract(const Duration(hours: 5)),
    ),
  ],
  earlierItems: [
    sampleNotification(
      language,
      2,
      read: true,
      sentAt: goldenNow.subtract(const Duration(days: 2)),
    ),
    sampleNotification(language, 3, read: true, sentAt: DateTime(2026, 10, 12)),
    sampleNotification(language, 4, read: true),
  ],
  highlightId: highlightId,
  notificationsOff: notificationsOff,
);

/// Pumps the real [NotificationsPage] over a stub cubit that holds [state],
/// then emits each of [later].
///
/// [settle] false pumps one frame and 300 ms more, for the shimmer, which
/// never settles.
Future<void> pumpListGolden(
  WidgetTester tester,
  NotificationsListState state, {
  required Locale locale,
  required GoldenLayout layout,
  List<NotificationsListState> later = const [],
  bool settle = true,
}) async {
  final cubit = MockNotificationsListCubit();
  when(cubit.messageShown).thenReturn(null);
  whenListen(cubit, Stream.fromIterable(later), initialState: state);
  await tester.pumpApp(
    BlocProvider<NotificationsListCubit>.value(
      value: cubit,
      child: NotificationsPage(
        onBack: () {},
        onExplore: () {},
        onOpenApplication: (_) {},
        now: () => goldenNow,
      ),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
    settle: settle,
  );
  if (!settle) await tester.pump(const Duration(milliseconds: 300));
  if (later.isNotEmpty) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }
}
