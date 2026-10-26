import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

const _devEntryKey = Key('devEntry');

/// A stand-in for `DevRoutes.entry`, found by its key.
Widget _devEntry(BuildContext context) =>
    TextButton(key: _devEntryKey, onPressed: () {}, child: const Text('Dev'));

void main() {
  late MockConnectivityCubit cubit;

  setUp(() {
    cubit = MockConnectivityCubit();
  });

  /// Pumps the placeholder for [tab] under a mocked connectivity cubit,
  /// as the shell route provides one.
  Future<void> pumpPage(
    WidgetTester tester, {
    AppTab tab = AppTab.explore,
    Flavor flavor = Flavor.dev,
    WidgetBuilder? devEntry,
    bool isRelease = false,
    ConnectivityStatus status = ConnectivityStatus.online,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) {
    whenListen(
      cubit,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );
    return tester.pumpApp(
      BlocProvider<ConnectivityCubit>.value(
        value: cubit,
        child: TabPlaceholderPage(
          tab: tab,
          flavor: flavor,
          errorReporter: MockErrorReporter(),
          devEntry: devEntry,
          isRelease: isRelease,
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
  }

  group('TabPlaceholderPage', () {
    for (final locale in ComponentLayout.locales) {
      final l10n = lookupAppLocalizations(locale);
      for (final tab in AppTab.values) {
        testWidgets('${tab.name} (${locale.languageCode}): the large nav bar '
            'and the blush placeholder', (tester) async {
          await pumpPage(tester, tab: tab, locale: locale);

          // The tab's label is the nav bar's title.
          final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
          expect(bar.title, tab.label(l10n));
          expect(
            find.descendant(
              of: find.byType(AppAppBar),
              matching: find.text(tab.label(l10n)),
            ),
            findsOneWidget,
          );

          final empty = tester.widget<AppEmptyState>(
            find.byType(AppEmptyState),
          );
          expect(empty.icon, tab.icon);
          expect(empty.tone, AppEmptyTone.blush);
          expect(empty.title, l10n.placeholderComingSoon);
          expect(empty.body, tab.placeholderBody(l10n));
          expect(empty.primaryLabel, isNull);
          expect(find.text(l10n.placeholderComingSoon), findsOneWidget);
          expect(find.text(tab.placeholderBody(l10n)), findsOneWidget);
          expect(find.byIcon(tab.icon), findsOneWidget);

          expect(find.byType(OfflineBanner), findsOneWidget);
          expect(
            Directionality.of(tester.element(find.byType(AppEmptyState))),
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
        });
      }
    }

    testWidgets('shows the offline banner above the content when offline', (
      tester,
    ) async {
      await pumpPage(tester, status: ConnectivityStatus.offline);

      expect(find.byType(AppBanner), findsOneWidget);
      expect(
        tester.getRect(find.byType(AppBanner)).bottom,
        lessThan(tester.getRect(find.byType(AppEmptyState)).top),
      );
    });

    testWidgets('centres the empty state in the body when it fits', (
      tester,
    ) async {
      await pumpPage(tester);

      final body = tester.getRect(find.byType(SingleChildScrollView));
      final empty = tester.getRect(find.byType(AppEmptyState));
      expect(empty.center.dy, moreOrLessEquals(body.center.dy, epsilon: 1));
    });

    group('dev entry', () {
      testWidgets('is shown below the empty state when given', (tester) async {
        await pumpPage(tester, devEntry: _devEntry);

        expect(find.byKey(_devEntryKey), findsOneWidget);
        expect(
          tester.getRect(find.byKey(_devEntryKey)).top,
          greaterThan(tester.getRect(find.byType(AppEmptyState)).bottom),
        );
      });

      testWidgets('is absent when not given (prod)', (tester) async {
        await pumpPage(tester, flavor: Flavor.prod);

        expect(find.byKey(_devEntryKey), findsNothing);
      });
    });

    group('test error button', () {
      testWidgets('shows on Profile in a prod debug build', (tester) async {
        await pumpPage(tester, tab: AppTab.profile, flavor: Flavor.prod);

        expect(find.byType(TestErrorButton), findsOneWidget);
        expect(
          tester.getRect(find.byType(TestErrorButton)).top,
          greaterThan(tester.getRect(find.byType(AppEmptyState)).bottom),
        );
      });

      testWidgets('is hidden on Profile in the dev flavor', (tester) async {
        await pumpPage(tester, tab: AppTab.profile);

        expect(find.byType(TestErrorButton), findsNothing);
      });

      testWidgets('is hidden on Profile in a prod release build', (
        tester,
      ) async {
        await pumpPage(
          tester,
          tab: AppTab.profile,
          flavor: Flavor.prod,
          isRelease: true,
        );

        expect(find.byType(TestErrorButton), findsNothing);
      });

      for (final tab in AppTab.values.where((t) => t != AppTab.profile)) {
        testWidgets('is hidden on ${tab.name} in a prod debug build', (
          tester,
        ) async {
          await pumpPage(tester, tab: tab, flavor: Flavor.prod);

          expect(find.byType(TestErrorButton), findsNothing);
        });
      }
    });

    // The fullest page: offline banner, dev entry and test error button.
    for (final locale in ComponentLayout.locales) {
      for (final size in const [
        ComponentLayout.smallSize,
        ComponentLayout.largeSize,
      ]) {
        testWidgets(
          'no overflow at text scale 1.3 on '
          '${size.width.toInt()}x${size.height.toInt()} '
          '(${locale.languageCode})',
          (tester) async {
            await pumpPage(
              tester,
              tab: AppTab.profile,
              flavor: Flavor.prod,
              devEntry: _devEntry,
              status: ConnectivityStatus.offline,
              locale: locale,
              size: size,
              textScale: ComponentLayout.largeTextScale,
            );

            expectNoOverflow(tester);
            expect(find.byType(TestErrorButton), findsOneWidget);
            expect(find.byKey(_devEntryKey), findsOneWidget);
          },
        );
      }
    }

    testWidgets('the test error button keeps a 48 x 48 tap target', (
      tester,
    ) async {
      await pumpPage(tester, tab: AppTab.profile, flavor: Flavor.prod);

      expectMinTapTarget(tester, find.byType(TestErrorButton));
    });
  });
}
