// The host that opens N.6 on Explore (spec 008 US4, T050): when it opens the
// sheet, and when it must not.
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_pre_prompt_shown_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/should_show_pre_prompt_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_pre_prompt_host.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class _MockShouldShow extends Mock implements ShouldShowPrePromptUseCase {}

class _MockMarkShown extends Mock implements MarkPrePromptShownUseCase {}

class _MockTurnOn extends Mock implements TurnOnNotificationsUseCase {}

// The router, as far as the host can tell: it only says "something changed".
class _Location extends ChangeNotifier {
  void ping() => notifyListeners();
}

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late _MockShouldShow shouldShow;
  late _MockMarkShown markShown;
  late _MockTurnOn turnOn;
  late _Location location;
  late bool exploreVisible;
  late PrePromptCubit cubit;

  setUpAll(() {
    registerFallbackValue(const ShouldShowPrePromptParams(signedIn: true));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    shouldShow = _MockShouldShow();
    markShown = _MockMarkShown();
    turnOn = _MockTurnOn();
    location = _Location();
    exploreVisible = true;
    when(() => shouldShow(any())).thenAnswer((_) async => const Right(true));
    when(() => markShown(any())).thenAnswer((_) async => const Right(unit));
    when(() => turnOn(any())).thenAnswer(
      (_) async => const Right(NotificationPermission.granted),
    );
    cubit = PrePromptCubit(
      shouldShow: shouldShow,
      markShown: markShown,
      turnOn: turnOn,
    );
  });

  tearDown(() async {
    await cubit.close();
    location.dispose();
  });

  // Explore under a nested Navigator, as it sits in a tab, with the host
  // beside it.
  Future<void> pumpHost(WidgetTester tester, {bool settle = true}) =>
      tester.pumpApp(
        BlocProvider<PrePromptCubit>.value(
          value: cubit,
          child: NotificationsPrePromptHost(
            isExploreVisible: () => exploreVisible,
            locationChanges: location,
          ),
        ),
        settle: settle,
      );

  void navigated() => location.ping();

  Finder sheet() => find.byType(PrePromptSheet);

  group('when it opens', () {
    testWidgets('Explore is showing, the sheet is due: it opens, once, and is '
        'recorded as shown', (tester) async {
      await pumpHost(tester);

      expect(sheet(), findsOneWidget);
      verify(() => markShown(const NoParams())).called(1);
      verify(() => shouldShow(any())).called(1);
    });

    testWidgets('not due (flag set, granted, a guest): nothing opens', (
      tester,
    ) async {
      when(() => shouldShow(any())).thenAnswer((_) async => const Right(false));

      await pumpHost(tester);
      navigated();
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      verifyNever(() => markShown(any()));
    });

    testWidgets('another screen is on top: nothing opens and the phone is '
        'not asked', (tester) async {
      exploreVisible = false;

      await pumpHost(tester);

      expect(sheet(), findsNothing);
      verifyNever(() => shouldShow(any()));
      verifyNever(() => markShown(any()));
    });

    testWidgets('a student who signed in on another screen sees it the next '
        'time Explore shows (US4-2a)', (tester) async {
      exploreVisible = false;
      await pumpHost(tester);
      expect(sheet(), findsNothing);

      // The apply form closes and Explore is on top again.
      exploreVisible = true;
      navigated();
      await tester.pumpAndSettle();

      expect(sheet(), findsOneWidget);
    });

    testWidgets('leaving Explore while the phone is asked: the sheet stays '
        'shut, is not recorded, and opens at the next visit', (tester) async {
      final slow = Completer<Either<Failure, bool>>();
      when(() => shouldShow(any())).thenAnswer((_) => slow.future);
      await pumpHost(tester, settle: false);
      await tester.pump();

      exploreVisible = false;
      slow.complete(const Right(true));
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      verifyNever(() => markShown(any()));

      when(() => shouldShow(any())).thenAnswer((_) async => const Right(true));
      exploreVisible = true;
      navigated();
      await tester.pumpAndSettle();

      expect(sheet(), findsOneWidget);
      verify(() => markShown(any())).called(1);
    });

    testWidgets('a burst of location changes opens one sheet', (tester) async {
      final slow = Completer<Either<Failure, bool>>();
      when(() => shouldShow(any())).thenAnswer((_) => slow.future);
      await pumpHost(tester, settle: false);
      await tester.pump();

      navigated();
      navigated();
      navigated();
      slow.complete(const Right(true));
      await tester.pumpAndSettle();

      expect(sheet(), findsOneWidget);
      verify(() => markShown(any())).called(1);
      verify(() => shouldShow(any())).called(1);
    });

    testWidgets('while the sheet is open, a location change opens no '
        'second one', (tester) async {
      await pumpHost(tester);

      navigated();
      await tester.pumpAndSettle();

      expect(sheet(), findsOneWidget);
    });

    testWidgets('it opens on the root navigator, not on the one the host sits '
        'in (decision 17)', (tester) async {
      final nested = GlobalKey<NavigatorState>();
      await tester.pumpApp(
        Navigator(
          key: nested,
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => BlocProvider<PrePromptCubit>.value(
              value: cubit,
              child: NotificationsPrePromptHost(
                isExploreVisible: () => true,
                locationChanges: location,
              ),
            ),
          ),
        ),
      );

      expect(sheet(), findsOneWidget);
      expect(nested.currentState!.canPop(), isFalse);
      final rootNavigator = Navigator.of(
        tester.element(sheet()),
        rootNavigator: true,
      );
      expect(rootNavigator.canPop(), isTrue);
    });

    testWidgets('the host draws nothing', (tester) async {
      exploreVisible = false;
      await tester.pumpApp(
        Center(
          child: BlocProvider<PrePromptCubit>.value(
            value: cubit,
            child: NotificationsPrePromptHost(
              isExploreVisible: () => exploreVisible,
              locationChanges: location,
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(NotificationsPrePromptHost)),
        Size.zero,
      );
    });
  });

  group('what closes it', () {
    testWidgets('"Turn on notifications" asks the system, once, and the '
        'sheet is gone', (tester) async {
      await pumpHost(tester);

      await tester.tap(find.text(_en.notificationsPromptAllow));
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      verify(() => turnOn(const NoParams())).called(1);
    });

    testWidgets('"Not now" asks nothing', (tester) async {
      await pumpHost(tester);

      await tester.tap(find.text(_en.notificationsPromptLater));
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      verifyNever(() => turnOn(any()));
    });

    testWidgets('back asks nothing', (tester) async {
      await pumpHost(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      verifyNever(() => turnOn(any()));
    });

    testWidgets('a swipe down asks nothing', (tester) async {
      await pumpHost(tester);

      await tester.fling(sheet(), const Offset(0, 600), 1000);
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      verifyNever(() => turnOn(any()));
    });

    testWidgets('closed by the app (a banner tap pops the sheets above the '
        'router): asks nothing', (tester) async {
      await pumpHost(tester);

      Navigator.of(
        tester.element(sheet()),
        rootNavigator: true,
      ).popUntil((route) => route is PageRoute);
      await tester.pumpAndSettle();

      expect(sheet(), findsNothing);
      verifyNever(() => turnOn(any()));
    });

    for (final close in <(String, Future<void> Function(WidgetTester))>[
      (
        'Turn on notifications',
        (t) => t.tap(find.text(_en.notificationsPromptAllow)),
      ),
      ('Not now', (t) => t.tap(find.text(_en.notificationsPromptLater))),
      ('back', (t) => t.binding.handlePopRoute()),
    ]) {
      testWidgets('after "${close.$1}" it never opens again: not on the next '
          'visit, not after more location changes (FR-019)', (tester) async {
        await pumpHost(tester);

        await close.$2(tester);
        await tester.pumpAndSettle();
        // The flag is now stored, and the real use case would say "no"; the
        // cubit's own memory says it before the phone is asked at all.
        when(
          () => shouldShow(any()),
        ).thenAnswer((_) async => const Right(true));
        navigated();
        await tester.pumpAndSettle();
        navigated();
        await tester.pumpAndSettle();

        expect(sheet(), findsNothing);
        verify(() => markShown(any())).called(1);
        verify(() => shouldShow(any())).called(1);
      });
    }
  });

  testWidgets('it stops listening when it is removed', (tester) async {
    exploreVisible = false;
    await pumpHost(tester);
    await tester.pumpWidget(const SizedBox.shrink());

    exploreVisible = true;
    navigated();
    await tester.pumpAndSettle();

    verifyNever(() => shouldShow(any()));
  });

  testWidgets('a new Listenable replaces the old one', (tester) async {
    exploreVisible = false;
    final other = _Location();
    addTearDown(other.dispose);
    Widget host(Listenable changes) => BlocProvider<PrePromptCubit>.value(
      value: cubit,
      child: NotificationsPrePromptHost(
        isExploreVisible: () => exploreVisible,
        locationChanges: changes,
      ),
    );
    await tester.pumpApp(host(location));
    await tester.pumpApp(host(other));

    exploreVisible = true;
    location.ping();
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
    other.ping();
    await tester.pumpAndSettle();
    expect(sheet(), findsOneWidget);
  });
}
