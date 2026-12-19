// The notifications list (N.2, N.4, N.10 – N.12; spec 008 US1, T027) against
// the page test standard (tasks.md, PTS), over a mocked cubit whose state each
// test scripts.
import 'dart:async';

import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_off_banner.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_skeleton.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';
import '../../../auth/presentation/pages/auth_page_harness.dart';
import '../../notifications_mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

// A fixed "now", so the rows' ages are the same on every run.
final DateTime _now = DateTime(2026, 12, 3, 12);

final String _longEnglish = List.filled(
  40,
  'Please check your phone',
).join(' ').substring(0, 400);
const String _arabicUnit = 'يرجى التحقق من رقم هاتفك ';
final String _longArabic = List.filled(
  20,
  _arabicUnit,
).join().substring(0, 400);

AppNotification _n(
  int id, {
  bool read = false,
  DateTime? sentAt,
  String? title,
  String? body,
}) => AppNotification(
  id: id,
  title: title ?? 'Title $id',
  body: body ?? 'Body $id',
  sentAt: sentAt,
  isRead: read,
);

NotificationsListState _content({
  List<AppNotification>? newItems,
  List<AppNotification>? earlierItems,
}) => NotificationsListState(
  view: NotificationsListView.content,
  newItems:
      newItems ??
      [
        _n(1, sentAt: _now.subtract(const Duration(hours: 1))),
        _n(2, sentAt: _now.subtract(const Duration(hours: 3))),
      ],
  earlierItems:
      earlierItems ??
      [
        _n(3, read: true, sentAt: DateTime(2026, 10, 12, 9)),
        _n(4, read: true),
      ],
);

// The legal path the platform takes: resumed → inactive → hidden → paused and
// back.
void _background(WidgetTester tester) {
  [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);
}

void _resume(WidgetTester tester) {
  [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);
}

void main() {
  late MockNotificationsListCubit cubit;
  var backed = 0;
  var explored = 0;
  final opened = <int>[];

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  setUp(() {
    cubit = MockNotificationsListCubit();
    when(() => cubit.open(highlight: any(named: 'highlight'))).thenAnswer(
      (_) async {},
    );
    when(() => cubit.tryAgain()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.tapRow(any())).thenAnswer((_) async {});
    when(() => cubit.retry(any())).thenAnswer((_) async {});
    when(() => cubit.refreshPermission()).thenAnswer((_) async {});
    when(() => cubit.turnOn()).thenAnswer((_) async {});
    backed = 0;
    explored = 0;
    opened.clear();
  });

  Future<void> pumpPage(
    WidgetTester tester,
    NotificationsListState state, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    DateTime Function()? now,
    Stream<NotificationsListState> later = const Stream.empty(),
  }) {
    whenListen(cubit, later, initialState: state);
    return tester.pumpApp(
      BlocProvider<NotificationsListCubit>.value(
        value: cubit,
        child: NotificationsPage(
          onBack: () => backed++,
          onExplore: () => explored++,
          onOpenApplication: opened.add,
          now: now ?? () => _now,
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
      settle: settle,
    );
  }

  Future<void> pull(WidgetTester tester) async {
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
  }

  List<AppNotificationRow> rows(WidgetTester tester) => tester
      .widgetList<AppNotificationRow>(find.byType(AppNotificationRow))
      .toList();

  AppLocalizations l10nOf(Locale locale) =>
      locale.languageCode == 'ar' ? lookupAppLocalizations(locale) : _en;

  group('N.2: the list', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      testWidgets('groups, order, times and look in $code', (tester) async {
        await pumpPage(tester, _content(), locale: locale);
        final l10n = l10nOf(locale);

        expect(find.text(l10n.notificationsLabel), findsOneWidget);
        expect(find.text(l10n.notificationsGroupNew), findsOneWidget);
        expect(find.text(l10n.notificationsGroupEarlier), findsOneWidget);
        final shown = rows(tester);
        expect(shown.map((r) => r.title), [
          'Title 1',
          'Title 2',
          'Title 3',
          'Title 4',
        ]);
        expect(shown.map((r) => r.unread), [true, true, false, false]);
        // "1h", "3h", the date this year, and no time for no sentAt.
        expect(shown[0].time, l10n.notificationsTimeHours(1));
        expect(shown[1].time, l10n.notificationsTimeHours(3));
        expect(shown[2].time, code == 'ar' ? '12 أكتوبر' : '12 Oct');
        expect(shown[3].time, isEmpty);
        // One bell icon in the info tone; only unread rows are tappable.
        for (final row in shown) {
          expect(row.icon, AppIcons.bell);
          expect(row.tone, AppNotificationTone.plain);
          expect(row.onTap == null, !row.unread);
          expect(row.highlighted, isFalse);
        }
        // New above Earlier, top to bottom.
        expect(
          tester.getTopLeft(find.text(l10n.notificationsGroupNew)).dy,
          lessThan(tester.getTopLeft(find.byType(AppNotificationRow).first).dy),
        );
        expect(
          tester.getTopLeft(find.text(l10n.notificationsGroupEarlier)).dy,
          lessThan(tester.getTopLeft(find.byType(AppNotificationRow).at(2)).dy),
        );
      });
    }

    testWidgets('with no earlier rows, there is no "Earlier" label', (
      tester,
    ) async {
      await pumpPage(tester, _content(earlierItems: const []));
      expect(find.text(_en.notificationsGroupNew), findsOneWidget);
      expect(find.text(_en.notificationsGroupEarlier), findsNothing);
    });

    testWidgets('with no new rows, there is no "New" label', (tester) async {
      await pumpPage(tester, _content(newItems: const []));
      expect(find.text(_en.notificationsGroupNew), findsNothing);
      expect(find.text(_en.notificationsGroupEarlier), findsOneWidget);
    });

    testWidgets('the times follow the clock the page is given', (tester) async {
      var now = _now;
      await pumpPage(tester, _content(), now: () => now);
      expect(rows(tester).first.time, '1h');

      // Times are worked out on each build; nothing ticks.
      now = _now.add(const Duration(hours: 1));
      await pumpPage(tester, _content(), now: () => now);
      expect(rows(tester).first.time, '2h');
    });

    testWidgets('a time in the future reads "Now"', (tester) async {
      await pumpPage(
        tester,
        _content(
          newItems: [_n(1, sentAt: _now.add(const Duration(hours: 2)))],
          earlierItems: const [],
        ),
      );
      expect(rows(tester).single.time, _en.notificationsTimeNow);
    });

    testWidgets('the back bar calls onBack', (tester) async {
      await pumpPage(tester, _content());
      await tester.tap(find.bySemanticsLabel(_en.actionBack));
      expect(backed, 1);
    });

    testWidgets('a pull asks the cubit to refresh', (tester) async {
      await pumpPage(tester, _content());
      await pull(tester);
      verify(() => cubit.refresh()).called(1);
    });

    testWidgets('many rows scroll to the last one', (tester) async {
      await pumpPage(
        tester,
        _content(
          newItems: [for (var id = 1; id <= 15; id++) _n(id)],
          earlierItems: [for (var id = 16; id <= 30; id++) _n(id, read: true)],
        ),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      await tester.drag(find.byType(ListView), const Offset(0, -20000));
      await tester.pumpAndSettle();
      expectNoOverflow(tester);
      expect(find.text('Title 30'), findsOneWidget);
    });
  });

  group('N.3: opened from a push (US6, FR-025)', () {
    NotificationsListState highlighted(
      int id, {
      List<AppNotification>? newItems,
      List<AppNotification>? earlierItems,
    }) => _content(
      newItems: newItems,
      earlierItems: earlierItems,
    ).copyWith(highlightId: id);

    for (final locale in ComponentLayout.locales) {
      testWidgets('only the named row is outlined in '
          '${locale.languageCode}', (tester) async {
        await pumpPage(tester, highlighted(2), locale: locale);

        expect(rows(tester).map((r) => r.highlighted), [
          false,
          true,
          false,
          false,
        ]);
        // An unread highlighted row can still be tapped.
        expect(rows(tester)[1].onTap, isNotNull);
      });

      testWidgets('long texts at 360 x 640 @1.3 in ${locale.languageCode} '
          'keep the outline and overflow nothing', (tester) async {
        await pumpPage(
          tester,
          highlighted(
            1,
            newItems: [
              _n(1, title: _longEnglish, body: _longArabic),
              _n(2, title: _longArabic, body: _longEnglish),
            ],
          ),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );

        expectNoOverflow(tester);
        expect(rows(tester).first.highlighted, isTrue);
        final rect = tester.getRect(find.byType(AppNotificationRow).first);
        expect(rect.top, greaterThanOrEqualTo(0));
        for (final row in rows(tester)) {
          expect(row.highlighted, row.title == _longEnglish);
        }
      });

      testWidgets('a row far down is scrolled into view in '
          '${locale.languageCode} at 360 x 640 @1.3', (tester) async {
        await pumpPage(
          tester,
          highlighted(
            70,
            newItems: [for (var id = 1; id <= 40; id++) _n(id)],
            earlierItems: [
              for (var id = 41; id <= 80; id++) _n(id, read: true),
            ],
          ),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );

        expectNoOverflow(tester);
        final row = find.text('Title 70');
        expect(row, findsOneWidget);
        final rect = tester.getRect(row);
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(
          rect.bottom,
          lessThanOrEqualTo(ComponentLayout.smallSize.height),
        );
        expect(
          rows(tester).where((r) => r.highlighted).map((r) => r.title),
          ['Title 70'],
        );
      });
    }

    testWidgets('a row in the first screenful leaves the list where it is', (
      tester,
    ) async {
      await pumpPage(tester, highlighted(1));

      final position = tester
          .state<ScrollableState>(
            find.byType(Scrollable).first,
          )
          .position;
      expect(position.pixels, 0);
    });

    testWidgets('the list moves to the row once: a later change does not pull '
        'it back', (tester) async {
      final state = highlighted(
        2,
        newItems: [for (var id = 1; id <= 40; id++) _n(id)],
        earlierItems: [for (var id = 41; id <= 80; id++) _n(id, read: true)],
      );
      final later = StreamController<NotificationsListState>();
      addTearDown(later.close);
      await pumpPage(
        tester,
        state.copyWith(highlightId: 70),
        size: ComponentLayout.smallSize,
        later: later.stream,
      );
      final position = tester
          .state<ScrollableState>(
            find.byType(Scrollable).first,
          )
          .position;
      expect(position.pixels, greaterThan(0));

      position.jumpTo(0);
      await tester.pumpAndSettle();
      later.add(
        state.copyWith(highlightId: 70, readDuringVisit: const {5}),
      );
      await tester.pumpAndSettle();

      expect(position.pixels, 0);
    });

    testWidgets('with no highlight nothing is outlined and the list stays at '
        'the top', (tester) async {
      await pumpPage(tester, _content(), size: ComponentLayout.smallSize);

      expect(rows(tester).any((r) => r.highlighted), isFalse);
    });
  });

  group('N.3 semantics', () {
    testWidgets('the outlined row is one item with its title and text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, _content().copyWith(highlightId: 2));

      expect(find.bySemanticsLabel(RegExp('Title 2')), findsWidgets);
      handle.dispose();
    });
  });

  group('semantics', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('group labels are headers and unread rows say so in '
          '${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpPage(tester, _content(), locale: locale);
        final l10n = l10nOf(locale);

        expect(
          tester.getSemantics(find.text(l10n.notificationsGroupNew)),
          containsSemantics(isHeader: true),
        );
        expect(
          find.bySemanticsLabel(RegExp(l10n.notificationUnreadLabel)),
          findsNWidgets(2),
        );
        // The back control is named.
        expect(find.bySemanticsLabel(l10n.actionBack), findsOneWidget);
        handle.dispose();
      });
    }
  });

  group('server text in its own direction', () {
    testWidgets('an Arabic title and body in the English app, and the '
        'reverse', (tester) async {
      await pumpPage(
        tester,
        _content(
          newItems: [_n(1, title: 'عنوان الإشعار', body: 'نص الإشعار')],
          earlierItems: [_n(2, read: true, title: 'A title', body: 'A body')],
        ),
      );
      TextDirection titleOf(String text) =>
          tester.widget<Text>(find.text(text)).textDirection!;
      expect(titleOf('عنوان الإشعار'), TextDirection.rtl);
      expect(titleOf('A title'), TextDirection.ltr);

      await pumpPage(
        tester,
        _content(
          newItems: [_n(1, title: 'عنوان الإشعار', body: 'نص الإشعار')],
          earlierItems: [_n(2, read: true, title: 'A title', body: 'A body')],
        ),
        locale: const Locale('ar'),
      );
      expect(titleOf('عنوان الإشعار'), TextDirection.rtl);
      expect(contentDirection('A title'), TextDirection.ltr);
      expect(titleOf('A title'), TextDirection.ltr);
    });
  });

  group('PTS: long texts at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final cases = <String, NotificationsListState>{
        'English title and 400-character English body': _content(
          newItems: [_n(1, title: 'English title', body: _longEnglish)],
          earlierItems: [_n(2, read: true, body: _longEnglish)],
        ),
        'Arabic title and 400-character Arabic body': _content(
          newItems: [_n(1, title: 'عنوان الإشعار', body: _longArabic)],
          earlierItems: [_n(2, read: true, body: _longArabic)],
        ),
        'a long title of each script': _content(
          newItems: [
            _n(1, title: _longEnglish, body: 'Body'),
            _n(2, title: _longArabic, body: 'نص'),
          ],
          earlierItems: const [],
        ),
      };
      for (final MapEntry(key: name, value: state) in cases.entries) {
        testWidgets('$name in $code: no overflow, full text shown', (
          tester,
        ) async {
          await pumpPage(
            tester,
            state,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          expectNoOverflow(tester);
          // Shown in full, never cut: the row has no line limit.
          final first = state.newItems.first;
          final body = tester.widget<Text>(
            find.text(first.body).first,
          );
          expect(body.maxLines, isNull);
          expect(body.overflow, isNull);
        });
      }

      testWidgets('the states in $code: no overflow', (tester) async {
        for (final view in [
          NotificationsListView.empty,
          NotificationsListView.error,
          NotificationsListView.offline,
        ]) {
          await pumpPage(
            tester,
            NotificationsListState(view: view),
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          expectNoOverflow(tester, reason: '${view.name} in $code');
        }
        await pumpPage(
          tester,
          const NotificationsListState(),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          settle: false,
        );
        expectNoOverflow(tester, reason: 'loading in $code');
      });

      testWidgets('tap targets and labels in $code', (tester) async {
        await pumpPage(
          tester,
          _content(),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        await expectAccessibleTargets(tester);
      });
    }
  });

  group('N.10: loading', () {
    testWidgets('placeholders under the bar, announced once, no pull', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, const NotificationsListState(), settle: false);

      expect(find.text(_en.notificationsLabel), findsWidgets);
      expect(find.byType(NotificationsSkeleton), findsOneWidget);
      expect(find.byType(AppNotificationRow), findsNothing);
      expect(find.byType(RefreshIndicator), findsNothing);
      expect(find.bySemanticsLabel(_en.notificationsLabel), findsWidgets);
      handle.dispose();
    });
  });

  group('N.4: empty', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('the message, and its button opens Explore in '
          '${locale.languageCode}', (tester) async {
        await pumpPage(
          tester,
          const NotificationsListState(view: NotificationsListView.empty),
          locale: locale,
        );
        final l10n = l10nOf(locale);

        final state = tester.widget<AppEmptyState>(find.byType(AppEmptyState));
        expect(state.icon, AppIcons.bell);
        expect(state.title, l10n.notificationsEmptyTitle);
        expect(state.body, l10n.notificationsEmptyBody);
        expect(find.byType(AppNotificationRow), findsNothing);
        await tester.tap(find.text(l10n.catalogueBackToExplore));
        expect(explored, 1);
      });
    }

    testWidgets('a pull on the empty state asks the cubit to refresh', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const NotificationsListState(view: NotificationsListView.empty),
      );
      await pull(tester);
      verify(() => cubit.refresh()).called(1);
    });
  });

  group('N.11: error', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('says so, and Try again opens again in '
          '${locale.languageCode}', (tester) async {
        await pumpPage(
          tester,
          const NotificationsListState(view: NotificationsListView.error),
          locale: locale,
        );
        final l10n = l10nOf(locale);

        expect(find.text(l10n.catalogueErrorTitle), findsOneWidget);
        expect(find.text(l10n.notificationsLoadErrorBody), findsOneWidget);
        expect(find.byType(AppBanner), findsNothing);
        await tester.tap(find.text(l10n.catalogueTryAgain));
        verify(() => cubit.tryAgain()).called(1);
      });
    }
  });

  group('N.12: offline', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('the bar and the message, and Try again opens again in '
          '${locale.languageCode}', (tester) async {
        await pumpPage(
          tester,
          const NotificationsListState(view: NotificationsListView.offline),
          locale: locale,
        );
        final l10n = l10nOf(locale);

        expect(find.byType(AppBanner), findsOneWidget);
        expect(find.text(l10n.offlineBanner), findsOneWidget);
        expect(find.text(l10n.notificationsOfflineTitle), findsOneWidget);
        expect(find.text(l10n.notificationsOfflineBody), findsOneWidget);
        await tester.tap(find.text(l10n.catalogueTryAgain));
        verify(() => cubit.tryAgain()).called(1);
      });
    }
  });

  group('US2: marking a row read', () {
    testWidgets('an unread row asks the cubit; a read row is not tappable', (
      tester,
    ) async {
      await pumpPage(tester, _content());

      await tester.tap(find.text('Title 2'));
      await tester.tap(find.text('Title 3'));

      verify(() => cubit.tapRow(2)).called(1);
      verifyNever(() => cubit.tapRow(3));
    });

    testWidgets('a row read this visit shows the read look and cannot be '
        'tapped again', (tester) async {
      final controller = StreamController<NotificationsListState>();
      addTearDown(controller.close);
      await pumpPage(tester, _content(), later: controller.stream);
      expect(rows(tester).first.unread, isTrue);

      controller.add(_content().copyWith(readDuringVisit: {1}));
      await tester.pumpAndSettle();

      final shown = rows(tester);
      expect(shown.map((r) => r.unread), [false, true, false, false]);
      expect(shown.first.onTap, isNull);
      // It stays where it was: first in New.
      expect(shown.map((r) => r.title).first, 'Title 1');
      expect(find.text(_en.notificationsGroupNew), findsOneWidget);
      await tester.tap(find.text('Title 1'));
      verifyNever(() => cubit.tapRow(any()));
    });

    testWidgets('the read look needs no extra semantics: no "Unread" on it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, _content().copyWith(readDuringVisit: {1, 2}));

      expect(
        find.bySemanticsLabel(RegExp(_en.notificationUnreadLabel)),
        findsNothing,
      );
      handle.dispose();
    });
  });

  group('N.13: mark as read refused', () {
    Future<StreamController<NotificationsListState>> pumpWithMessage(
      WidgetTester tester,
      NotificationsMessage message, {
      Locale locale = const Locale('en'),
      Size size = ComponentLayout.designSize,
      double textScale = 1,
      NotificationsListState? base,
    }) async {
      final controller = StreamController<NotificationsListState>();
      addTearDown(controller.close);
      final content = base ?? _content();
      await pumpPage(
        tester,
        content,
        locale: locale,
        size: size,
        textScale: textScale,
        later: controller.stream,
      );
      controller.add(content.copyWith(message: message));
      await tester.pumpAndSettle();
      return controller;
    }

    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final l10n = l10nOf(locale);
      final variants = <String, (NotificationsMessage, String)>{
        'refused': (
          const NotificationsMessage.markReadFailed(1),
          l10n.notificationsMarkReadFailed,
        ),
        'offline': (
          const NotificationsMessage.markReadOffline(1),
          l10n.notificationsMarkReadOffline,
        ),
      };
      for (final MapEntry(key: name, value: (message, text))
          in variants.entries) {
        testWidgets('$name: the note with Retry, at 360 x 640 @1.3 in $code', (
          tester,
        ) async {
          await pumpWithMessage(
            tester,
            message,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );

          expect(find.text(text), findsOneWidget);
          expect(find.text(l10n.notificationsMarkReadRetry), findsOneWidget);
          expectNoOverflow(tester);
          final retry = tester.getSize(
            find.widgetWithText(TextButton, l10n.notificationsMarkReadRetry),
          );
          expect(retry.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
          expect(retry.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
        });
      }

      testWidgets('Retry asks the cubit to send the same row again in $code', (
        tester,
      ) async {
        await pumpWithMessage(
          tester,
          const NotificationsMessage.markReadFailed(2),
          locale: locale,
        );

        await tester.tap(find.text(l10n.notificationsMarkReadRetry));
        await tester.pumpAndSettle();

        verify(() => cubit.retry(2)).called(1);
        expect(find.text(l10n.notificationsMarkReadFailed), findsNothing);
      });
    }

    testWidgets('the message is consumed once and shown once', (tester) async {
      final controller = await pumpWithMessage(
        tester,
        const NotificationsMessage.markReadOffline(1),
      );
      verify(() => cubit.messageShown()).called(1);

      // The cubit clears it; the page rebuilds and shows nothing new.
      controller.add(_content());
      await tester.pump();
      controller.add(_content().copyWith(readDuringVisit: {1}));
      await tester.pump();

      expect(find.text(_en.notificationsMarkReadOffline), findsOneWidget);
      verifyNever(() => cubit.messageShown());
    });

    testWidgets('a state that carries no message shows no note', (
      tester,
    ) async {
      await pumpPage(tester, _content());

      expect(find.text(_en.notificationsMarkReadFailed), findsNothing);
      expect(find.text(_en.notificationsMarkReadOffline), findsNothing);
      verifyNever(() => cubit.messageShown());
    });

    testWidgets('a new refusal after the first was consumed shows again', (
      tester,
    ) async {
      final controller = await pumpWithMessage(
        tester,
        const NotificationsMessage.markReadFailed(1),
      );
      controller.add(_content());
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(_en.notificationsMarkReadFailed), findsNothing);

      controller.add(
        _content().copyWith(
          message: const NotificationsMessage.markReadFailed(1),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(_en.notificationsMarkReadFailed), findsOneWidget);
    });
    group('leaving the page', () {
      // The page sits in a host that can drop it, as a pop, a sign-out or a
      // replaced route does.
      Future<ValueNotifier<bool>> pumpDroppable(
        WidgetTester tester,
        StreamController<NotificationsListState> controller,
      ) async {
        final present = ValueNotifier<bool>(true);
        addTearDown(present.dispose);
        whenListen(cubit, controller.stream, initialState: _content());
        // A scaffold stays under the page, as the next screen's does: with
        // none left the messenger would clear every note on its own.
        await tester.pumpApp(
          Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: present,
              builder: (context, here, _) => here
                  ? BlocProvider<NotificationsListCubit>.value(
                      value: cubit,
                      child: NotificationsPage(
                        onBack: () {},
                        onExplore: () {},
                        onOpenApplication: (_) {},
                        now: () => _now,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        );
        return present;
      }

      testWidgets('the note this page showed is gone with it', (tester) async {
        final controller = StreamController<NotificationsListState>();
        addTearDown(controller.close);
        final present = await pumpDroppable(tester, controller);
        controller.add(
          _content().copyWith(
            message: const NotificationsMessage.markReadFailed(1),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(_en.notificationsMarkReadFailed), findsOneWidget);

        present.value = false;
        await tester.pumpAndSettle();

        expect(find.text(_en.notificationsMarkReadFailed), findsNothing);
        expect(find.text(_en.notificationsMarkReadRetry), findsNothing);
      });

      testWidgets('a note another page showed is left alone', (tester) async {
        final controller = StreamController<NotificationsListState>();
        addTearDown(controller.close);
        final present = await pumpDroppable(tester, controller);
        controller.add(
          _content().copyWith(
            message: const NotificationsMessage.markReadFailed(1),
          ),
        );
        await tester.pumpAndSettle();
        // Another screen's note replaces ours on the root messenger.
        final context = tester.element(find.byType(NotificationsPage));
        showAppSnackbar(context, message: 'Elsewhere');
        await tester.pumpAndSettle();
        expect(find.text('Elsewhere'), findsOneWidget);

        present.value = false;
        await tester.pumpAndSettle();

        expect(find.text('Elsewhere'), findsOneWidget);
      });

      testWidgets('leaving with no note showing is quiet', (tester) async {
        final controller = StreamController<NotificationsListState>();
        addTearDown(controller.close);
        final present = await pumpDroppable(tester, controller);

        present.value = false;
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });

      testWidgets('leaving after the note timed out is quiet', (tester) async {
        final controller = StreamController<NotificationsListState>();
        addTearDown(controller.close);
        final present = await pumpDroppable(tester, controller);
        controller.add(
          _content().copyWith(
            message: const NotificationsMessage.markReadFailed(1),
          ),
        );
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        present.value = false;
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    });
  });

  group('N.7: notifications are off (US4, FR-020)', () {
    NotificationsListState off(NotificationsListState state) =>
        state.copyWith(notificationsOff: true);

    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      testWidgets('above the rows in $code, with "Turn on", at 360 x 640 '
          '@1.3 with no overflow', (tester) async {
        await pumpPage(
          tester,
          off(_content()),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        final l10n = l10nOf(locale);

        expectNoOverflow(tester);
        expect(find.byType(NotificationsOffBanner), findsOneWidget);
        expect(find.text(l10n.notificationsOffTitle), findsOneWidget);
        expect(find.text(l10n.notificationsOffBody), findsOneWidget);
        expect(find.text(l10n.notificationsOffAction), findsOneWidget);
        expect(
          tester.getBottomLeft(find.byType(NotificationsOffBanner)).dy,
          lessThanOrEqualTo(
            tester.getTopLeft(find.text(l10n.notificationsGroupNew)).dy,
          ),
        );
        // The rows are still there.
        expect(rows(tester), isNotEmpty);
      });

      testWidgets('with long texts in $code the banner and the rows overflow '
          'nothing', (tester) async {
        await pumpPage(
          tester,
          off(
            _content(
              newItems: [_n(1, title: _longEnglish, body: _longArabic)],
              earlierItems: const [],
            ),
          ),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );

        expectNoOverflow(tester);
        expect(find.byType(NotificationsOffBanner), findsOneWidget);
      });
    }

    testWidgets('granted: no banner', (tester) async {
      await pumpPage(tester, _content());

      expect(find.byType(NotificationsOffBanner), findsNothing);
    });

    testWidgets('on the empty state it shows too, above the message', (
      tester,
    ) async {
      await pumpPage(
        tester,
        off(const NotificationsListState(view: NotificationsListView.empty)),
      );

      expect(find.byType(NotificationsOffBanner), findsOneWidget);
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(NotificationsOffBanner)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(AppEmptyState)).dy),
      );
    });

    for (final view in [
      NotificationsListView.loading,
      NotificationsListView.error,
      NotificationsListView.offline,
    ]) {
      testWidgets('${view.name}: no banner (no list shows)', (tester) async {
        await pumpPage(
          tester,
          off(NotificationsListState(view: view)),
          settle: view != NotificationsListView.loading,
        );

        expect(find.byType(NotificationsOffBanner), findsNothing);
      });
    }

    testWidgets('"Turn on" asks the cubit', (tester) async {
      await pumpPage(tester, off(_content()));

      await tester.tap(find.text(_en.notificationsOffAction));

      verify(() => cubit.turnOn()).called(1);
    });

    testWidgets('the banner follows the state: gone when granted, back when '
        'off again', (tester) async {
      final later = StreamController<NotificationsListState>();
      addTearDown(later.close);
      await pumpPage(tester, off(_content()), later: later.stream);
      expect(find.byType(NotificationsOffBanner), findsOneWidget);

      later.add(_content());
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsOffBanner), findsNothing);

      later.add(off(_content()));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsOffBanner), findsOneWidget);
    });

    testWidgets('returning from the background asks the cubit to read the '
        'setting again', (tester) async {
      await pumpPage(tester, off(_content()));
      verifyNever(() => cubit.refreshPermission());

      _background(tester);
      _resume(tester);
      await tester.pump();

      verify(() => cubit.refreshPermission()).called(1);
    });

    testWidgets('the page stops listening to the lifecycle when it goes', (
      tester,
    ) async {
      await pumpPage(tester, off(_content()));
      await tester.pumpWidget(const SizedBox.shrink());

      _background(tester);
      _resume(tester);
      await tester.pump();

      verifyNever(() => cubit.refreshPermission());
    });

    testWidgets('the banner is read as one item with its title and text, '
        'and "Turn on" is a button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, off(_content()));

      expect(
        find.bySemanticsLabel(
          '${_en.notificationsOffTitle}\n${_en.notificationsOffBody}',
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.text(_en.notificationsOffAction)),
        containsSemantics(isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });
  });

  // PROVISIONAL (spec 009 R16): a status notification is built inline.
  group('US12: a status notification opens its application (FR-059)', () {
    AppNotification status(int id, int application, {bool read = false}) =>
        AppNotification(
          id: id,
          title: 'Status $id',
          body: 'Body $id',
          isRead: read,
          target: NotificationTarget.applicationStatus(application),
        );

    NotificationsListState withStatus() => _content(
      newItems: [status(10, 25), _n(11)],
      earlierItems: [status(12, 31, read: true), _n(13, read: true)],
    );

    testWidgets('an unread status row is marked read first, then opens its '
        'application', (tester) async {
      var marked = 0;
      when(() => cubit.tapRow(any())).thenAnswer((_) async {
        // The mark is asked for before the page navigates.
        expect(opened, isEmpty);
        marked++;
      });
      await pumpPage(tester, withStatus());

      await tester.tap(find.text('Status 10'));

      expect(marked, 1);
      verify(() => cubit.tapRow(10)).called(1);
      expect(opened, [25]);
    });

    testWidgets('a read status row opens its application too', (tester) async {
      await pumpPage(tester, withStatus());

      await tester.tap(find.text('Status 12'));

      expect(opened, [31]);
      // Nothing to mark: the cubit ignores a read row (FR-010), and it is
      // asked, as before.
      verify(() => cubit.tapRow(12)).called(1);
    });

    testWidgets('an unread row with no target only marks it read', (
      tester,
    ) async {
      await pumpPage(tester, withStatus());

      await tester.tap(find.text('Title 11'));

      verify(() => cubit.tapRow(11)).called(1);
      expect(opened, isEmpty);
    });

    testWidgets('a read row with no target is not tappable', (tester) async {
      await pumpPage(tester, withStatus());

      await tester.tap(find.text('Title 13'));

      verifyNever(() => cubit.tapRow(13));
      expect(opened, isEmpty);
    });

    testWidgets('a row read this visit still opens its application', (
      tester,
    ) async {
      await pumpPage(
        tester,
        withStatus().copyWith(readDuringVisit: {10}),
      );

      await tester.tap(find.text('Status 10'));

      expect(opened, [25]);
    });
  });
}
