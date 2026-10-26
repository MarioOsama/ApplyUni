import 'package:apply_uni_app/app/dev/dev_flow_page.dart';
import 'package:apply_uni_app/app/dev/dev_tab_sub_page.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/pump_app.dart';

const _parentKey = Key('parent');

/// The screens the five states are checked at, both at text scale 1.3.
const List<Size> _screens = [
  ComponentLayout.smallSize,
  ComponentLayout.largeSize,
];

/// The switcher's chip labels, in the page's order.
const _stateLabels = ['List', 'Loading', 'Empty', 'Error', 'Offline'];

/// Pumps a router whose `/sub` route shows [page] above a plain parent
/// page, so the page has something to pop back to.
Future<void> _pumpUnderParent(
  WidgetTester tester,
  Widget page, {
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.designSize,
  double textScale = 1,
}) {
  final router = GoRouter(
    initialLocation: '/sub',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(key: _parentKey),
        routes: [GoRoute(path: 'sub', builder: (_, _) => page)],
      ),
    ],
  );
  addTearDown(router.dispose);
  return tester.pumpRouterApp(
    router,
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

Finder _chip(String label) => find.widgetWithText(AppChip, label);

/// Taps the chip for [label] and lets the body switch. The loading state's
/// shimmer never settles, so this pumps a fixed time instead.
Future<void> _select(WidgetTester tester, String label) async {
  await tester.tap(_chip(label));
  await tester.pump();
  await tester.pump(AppMotion.stateChange);
}

/// Fails unless the body shows exactly the state named [label].
void _expectState(WidgetTester tester, String label) {
  expect(
    find.byType(AppListCard),
    label == 'List' ? findsOneWidget : findsNothing,
  );
  expect(
    find.byType(AppSkeletonCard),
    label == 'Loading' ? findsNWidgets(3) : findsNothing,
  );
  // AppErrorState and AppOfflineState are built on AppEmptyState, so the
  // empty state is told apart by the absence of the other two.
  expect(
    find.byType(AppEmptyState),
    const ['Empty', 'Error', 'Offline'].contains(label)
        ? findsOneWidget
        : findsNothing,
  );
  expect(
    find.byType(AppErrorState),
    label == 'Error' ? findsOneWidget : findsNothing,
  );
  expect(
    find.byType(AppOfflineState),
    label == 'Offline' ? findsOneWidget : findsNothing,
  );
  for (final other in _stateLabels) {
    expect(
      tester.widget<AppChip>(_chip(other)).selected,
      other == label,
      reason: 'only the $label chip is selected',
    );
  }
}

void main() {
  group('DevTabSubPage', () {
    for (final locale in ComponentLayout.locales) {
      final l10n = lookupAppLocalizations(locale);
      for (final size in _screens) {
        for (final label in _stateLabels) {
          final name =
              '${locale.languageCode} '
              '${size.width.toStringAsFixed(0)}x'
              '${size.height.toStringAsFixed(0)} @1.3';
          testWidgets('$label builds with no overflow ($name)', (t) async {
            await _pumpUnderParent(
              t,
              const DevTabSubPage(tab: AppTab.saved),
              locale: locale,
              size: size,
              textScale: ComponentLayout.largeTextScale,
            );
            expect(
              find.text('${AppTab.saved.label(l10n)} test sub-screen'),
              findsOneWidget,
            );

            await _select(t, label);

            expectNoOverflow(t, reason: '$label state');
            _expectState(t, label);
          });
        }
      }
    }

    testWidgets('starts on the list, and the switcher changes the body', (
      t,
    ) async {
      await _pumpUnderParent(t, const DevTabSubPage(tab: AppTab.explore));

      _expectState(t, 'List');
      expect(find.byType(AppListRow), findsNWidgets(4));
      // The back bar shows the row count on the list only.
      expect(t.widget<AppAppBar>(find.byType(AppAppBar)).trailing, '4');

      await _select(t, 'Empty');
      _expectState(t, 'Empty');
      expect(t.widget<AppAppBar>(find.byType(AppAppBar)).trailing, isNull);

      // Tapping the selected chip keeps it selected: the chips are a radio
      // group, so the page always shows one state.
      await _select(t, 'Empty');
      _expectState(t, 'Empty');

      await _select(t, 'Loading');
      _expectState(t, 'Loading');

      await _select(t, 'Error');
      _expectState(t, 'Error');
      // Retry goes back to the list.
      await t.tap(
        find.text(lookupAppLocalizations(const Locale('en')).actionRetry),
      );
      await t.pumpAndSettle();
      _expectState(t, 'List');

      await _select(t, 'Offline');
      _expectState(t, 'Offline');
    });

    testWidgets('the back control pops to the parent route', (t) async {
      await _pumpUnderParent(t, const DevTabSubPage(tab: AppTab.profile));
      expect(find.byKey(_parentKey), findsNothing);

      await t.tap(find.byIcon(AppIcons.chevronLeft));
      await t.pumpAndSettle();

      expect(find.byType(DevTabSubPage), findsNothing);
      expect(find.byKey(_parentKey), findsOneWidget);
    });
  });

  group('DevFlowPage', () {
    testWidgets('shows a modal bar with close and a primary action bar', (
      t,
    ) async {
      for (final locale in ComponentLayout.locales) {
        for (final size in _screens) {
          await t.pumpWidget(const SizedBox.shrink());
          await _pumpUnderParent(
            t,
            const DevFlowPage(),
            locale: locale,
            size: size,
            textScale: ComponentLayout.largeTextScale,
          );

          expectNoOverflow(t, reason: '${locale.languageCode} $size');
          final bar = t.widget<AppAppBar>(find.byType(AppAppBar));
          expect(bar.close, isTrue);
          expect(bar.title, 'Flow test');
          expect(find.byIcon(AppIcons.x), findsOneWidget);
          expect(find.byType(AppActionBar), findsOneWidget);
        }
      }
    });

    testWidgets('close pops the flow', (t) async {
      await _pumpUnderParent(t, const DevFlowPage());

      await t.tap(find.byIcon(AppIcons.x));
      await t.pumpAndSettle();

      expect(find.byType(DevFlowPage), findsNothing);
      expect(find.byKey(_parentKey), findsOneWidget);
    });

    testWidgets('the primary action pops the flow', (t) async {
      await _pumpUnderParent(t, const DevFlowPage());

      await t.tap(find.widgetWithText(AppButton, 'Done'));
      await t.pumpAndSettle();

      expect(find.byType(DevFlowPage), findsNothing);
      expect(find.byKey(_parentKey), findsOneWidget);
    });

    testWidgets('close goes home when the flow was deep-linked', (t) async {
      // A top-level flow route opened directly has nothing below it to pop.
      final router = GoRouter(
        initialLocation: '/flow',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(key: _parentKey),
          ),
          GoRoute(path: '/flow', builder: (_, _) => const DevFlowPage()),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpRouterApp(router);

      await t.tap(find.byIcon(AppIcons.x));
      await t.pumpAndSettle();

      expect(find.byType(DevFlowPage), findsNothing);
      expect(find.byKey(_parentKey), findsOneWidget);
    });
  });
}
