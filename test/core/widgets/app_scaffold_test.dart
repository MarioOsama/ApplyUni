import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_banner.dart';
import 'package:apply_uni_app/core/widgets/app_scaffold.dart';
import 'package:apply_uni_app/core/widgets/offline_banner.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

const _navKey = Key('nav');
const _actionKey = Key('action');
const _topKey = Key('top');
const _bodyKey = Key('body');
const _probeKey = Key('probe');
const _lastKey = Key('last');
const _tabBarKey = Key('tabBar');

// An iPhone-like status bar and home indicator, in logical pixels (the
// pump helpers use a device pixel ratio of 1).
const _insets = FakeViewPadding(top: 54, bottom: 34);

/// Stands in for `AppAppBar` (built in parallel): like the real frame it
/// paints white through the top inset and pads its content below it.
class _NavBarStub extends StatelessWidget {
  const _NavBarStub() : super(key: _navKey);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          top: MediaQuery.paddingOf(context).top,
        ),
        child: const SizedBox(height: AppSizes.minTapTarget),
      ),
    );
  }
}

/// Stands in for `AppActionBar` or `AppTabBar`: white through the bottom
/// inset, content above it.
class _BottomBarStub extends StatelessWidget {
  const _BottomBarStub({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        child: const SizedBox(height: AppSizes.minTapTarget),
      ),
    );
  }
}

/// Records the padding the body sees, to catch insets applied twice.
class _InsetProbe extends StatelessWidget {
  const _InsetProbe(this.onPadding, {this.onViewInsets});

  final ValueChanged<EdgeInsets> onPadding;
  final ValueChanged<EdgeInsets>? onViewInsets;

  @override
  Widget build(BuildContext context) {
    onPadding(MediaQuery.paddingOf(context));
    onViewInsets?.call(MediaQuery.viewInsetsOf(context));
    return const SizedBox.expand(key: _bodyKey);
  }
}

/// A start-aligned box, so the gutter can be told apart in LTR and RTL.
Widget _startProbe() => const Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(
    key: _probeKey,
    width: AppSizes.minTapTarget,
    height: AppSizes.minTapTarget,
  ),
);

/// Content much taller than any screen, ending in a findable box.
Widget _longBody() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    _startProbe(),
    for (var i = 0; i < 40; i++)
      Text('Line $i of a body that is much longer than the screen'),
    const SizedBox(key: _lastKey, height: AppSizes.minTapTarget),
  ],
);

/// Equal up to float rounding: the tokens are ScreenUtil-scaled, so a sum
/// of them can differ from the laid-out edge in the last bits.
Matcher _near(double value) => moreOrLessEquals(value, epsilon: 1e-9);

Finder _ownScaffold() => find
    .descendant(of: find.byType(AppScaffold), matching: find.byType(Scaffold))
    .first;

/// Sets fake system insets for the rest of the test.
void _setInsets(WidgetTester tester) {
  tester.view
    ..padding = _insets
    ..viewPadding = _insets;
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetViewPadding);
}

MockConnectivityCubit _cubit(ConnectivityStatus status) {
  final cubit = MockConnectivityCubit();
  whenListen(
    cubit,
    const Stream<ConnectivityState>.empty(),
    initialState: ConnectivityState(status: status),
  );
  return cubit;
}

void main() {
  group('AppScaffold (S:Shell layout)', () {
    testWidgets('every layout: Ghost, slot order, mirrored margin, long body '
        'scrolls without overflow', (tester) {
      return forEachLayout(
        tester,
        gutter: false,
        (_) => AppScaffold(
          navBar: const _NavBarStub(),
          top: const SizedBox(key: _topKey, height: AppSizes.minTapTarget),
          actionBar: const _BottomBarStub(key: _actionKey),
          body: _longBody(),
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(
            tester.widget<Scaffold>(_ownScaffold()).backgroundColor,
            AppColors.ghost,
          );

          final width = layout.size.width;
          final margin = AppSpacing.screenMargin;
          final nav = tester.getRect(find.byKey(_navKey));
          final top = tester.getRect(find.byKey(_topKey));
          final probe = tester.getRect(find.byKey(_probeKey));
          final action = tester.getRect(find.byKey(_actionKey));

          // navBar → top → body → actionBar.
          expect(nav.top, _near(0));
          expect(top.top, _near(nav.bottom + AppSpacing.s8));
          expect(probe.top, _near(top.bottom + AppSpacing.s8));
          expect(action.bottom, _near(layout.size.height));

          // The screen margin on the start side, mirrored in Arabic.
          if (layout.locale.languageCode == 'ar') {
            expect(probe.right, _near(width - margin));
          } else {
            expect(probe.left, _near(margin));
          }
          expect(top.left, _near(margin));
          expect(top.right, _near(width - margin));
        },
      );
    });

    testWidgets('a background replaces Ghost (the White auth screens)', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => const AppScaffold(
          background: AppColors.white,
          body: SizedBox.shrink(),
        ),
      );

      expect(
        tester.widget<Scaffold>(_ownScaffold()).backgroundColor,
        AppColors.white,
      );
    });

    testWidgets('scrollable: the body scrolls between the fixed bars', (
      tester,
    ) async {
      await tester.pumpApp(
        AppScaffold(
          navBar: const _NavBarStub(),
          actionBar: const _BottomBarStub(key: _actionKey),
          body: _longBody(),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(AppScaffold),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
      final navBefore = tester.getRect(find.byKey(_navKey));
      final actionBefore = tester.getRect(find.byKey(_actionKey));

      await tester.scrollUntilVisible(find.byKey(_lastKey), 200);

      // The last line is reachable above the action bar, and the bars
      // didn't move.
      expect(
        tester.getRect(find.byKey(_lastKey)).bottom,
        lessThanOrEqualTo(actionBefore.top),
      );
      expect(tester.getRect(find.byKey(_navKey)), navBefore);
      expect(tester.getRect(find.byKey(_actionKey)), actionBefore);
    });

    testWidgets('not scrollable: the body fills the space between the bars', (
      tester,
    ) async {
      await tester.pumpApp(
        AppScaffold(
          navBar: const _NavBarStub(),
          actionBar: const _BottomBarStub(key: _actionKey),
          scrollable: false,
          body: _InsetProbe((_) {}),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(AppScaffold),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
      );
      final body = tester.getRect(find.byKey(_bodyKey));
      final margin = AppSpacing.screenMargin;
      expect(body.top, _near(tester.getRect(find.byKey(_navKey)).bottom));
      expect(body.bottom, _near(tester.getRect(find.byKey(_actionKey)).top));
      expect(body.left, _near(margin));
      expect(body.right, _near(ComponentLayout.designSize.width - margin));
    });

    testWidgets('not scrollable: a long ListView body has no overflow in '
        'every layout', (tester) {
      return forEachLayout(
        tester,
        gutter: false,
        (_) => AppScaffold(
          navBar: const _NavBarStub(),
          actionBar: const _BottomBarStub(key: _actionKey),
          scrollable: false,
          body: ListView(
            children: [
              for (var i = 0; i < 40; i++)
                Text('Line $i of a body that is much longer than the screen'),
            ],
          ),
        ),
        (_) => expectNoOverflow(tester),
      );
    });
  });

  group('AppScaffold safe area (no outer SafeArea)', () {
    for (final (hasNav, hasAction) in [
      (true, true),
      (true, false),
      (false, true),
      (false, false),
    ]) {
      testWidgets('navBar: $hasNav, actionBar: $hasAction: the bars own '
          'their inset, the scaffold clears the others, the body sees none', (
        tester,
      ) async {
        _setInsets(tester);
        EdgeInsets? bodyPadding;
        await tester.pumpApp(
          AppScaffold(
            navBar: hasNav ? const _NavBarStub() : null,
            actionBar: hasAction ? const _BottomBarStub(key: _actionKey) : null,
            scrollable: false,
            body: _InsetProbe((p) => bodyPadding = p),
          ),
        );

        final height = ComponentLayout.designSize.height;
        final body = tester.getRect(find.byKey(_bodyKey));

        if (hasNav) {
          // The nav bar starts at the screen's top edge and pads the
          // inset itself; the body sits flush below it.
          final nav = tester.getRect(find.byKey(_navKey));
          expect(nav.top, _near(0));
          expect(nav.height, _near(_insets.top + AppSizes.minTapTarget));
          expect(body.top, _near(nav.bottom));
        } else {
          expect(body.top, _near(_insets.top));
        }
        if (hasAction) {
          // The action bar reaches the bottom edge the same way.
          final action = tester.getRect(find.byKey(_actionKey));
          expect(action.bottom, _near(height));
          expect(
            action.height,
            _near(_insets.bottom + AppSizes.minTapTarget),
          );
          expect(body.bottom, _near(action.top));
        } else {
          expect(body.bottom, _near(height - _insets.bottom));
        }
        // No double padding further down the tree.
        expect(bodyPadding, EdgeInsets.zero);
      });
    }

    testWidgets('keyboard up: the action bar rides on it and the body sees '
        'no keyboard inset', (tester) async {
      _setInsets(tester);
      const keyboard = FakeViewPadding(bottom: 300);
      tester.view.viewInsets = keyboard;
      // The engine reports the home-indicator padding as covered by the
      // keyboard.
      tester.view.padding = FakeViewPadding(top: _insets.top);
      addTearDown(tester.view.resetViewInsets);
      EdgeInsets? bodyPadding;
      EdgeInsets? bodyViewInsets;
      await tester.pumpApp(
        AppScaffold(
          navBar: const _NavBarStub(),
          actionBar: const _BottomBarStub(key: _actionKey),
          scrollable: false,
          body: _InsetProbe(
            (p) => bodyPadding = p,
            onViewInsets: (v) => bodyViewInsets = v,
          ),
        ),
      );

      final height = ComponentLayout.designSize.height;
      final action = tester.getRect(find.byKey(_actionKey));
      expect(action.bottom, _near(height - keyboard.bottom));
      expect(action.height, _near(AppSizes.minTapTarget));
      expect(tester.getRect(find.byKey(_bodyKey)).bottom, _near(action.top));
      expect(bodyPadding, EdgeInsets.zero);
      expect(bodyViewInsets, EdgeInsets.zero);
    });

    testWidgets('without bars, the top slot and body clear both insets', (
      tester,
    ) async {
      _setInsets(tester);
      EdgeInsets? bodyPadding;
      await tester.pumpApp(
        AppScaffold(
          top: const SizedBox(key: _topKey, height: AppSizes.minTapTarget),
          scrollable: false,
          body: _InsetProbe((p) => bodyPadding = p),
        ),
      );

      final height = ComponentLayout.designSize.height;
      expect(
        tester.getRect(find.byKey(_topKey)).top,
        _near(_insets.top + AppSpacing.s8),
      );
      expect(
        tester.getRect(find.byKey(_bodyKey)).bottom,
        height - _insets.bottom,
      );
      expect(bodyPadding, EdgeInsets.zero);
    });

    testWidgets('scrollable without bars: content stops above the home '
        'indicator', (tester) async {
      _setInsets(tester);
      await tester.pumpApp(AppScaffold(body: _longBody()));

      final height = ComponentLayout.designSize.height;
      expect(tester.getRect(find.byKey(_probeKey)).top, _near(_insets.top));
      final viewport = tester.getRect(
        find.descendant(
          of: find.byType(AppScaffold),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      expect(viewport.top, _near(_insets.top));
      expect(viewport.bottom, _near(height - _insets.bottom));
    });

    testWidgets('inside a shell Scaffold, the tab bar keeps the bottom inset '
        'and the page adds none', (tester) async {
      _setInsets(tester);
      EdgeInsets? bodyPadding;
      // Stands in for AppShellScaffold, which hosts the tab bar as
      // Scaffold.bottomNavigationBar.
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: const _BottomBarStub(key: _tabBarKey),
          body: AppScaffold(
            navBar: const _NavBarStub(),
            scrollable: false,
            body: _InsetProbe((p) => bodyPadding = p),
          ),
        ),
      );

      final height = ComponentLayout.designSize.height;
      final tabBar = tester.getRect(find.byKey(_tabBarKey));
      expect(tabBar.bottom, _near(height));
      expect(tabBar.height, _near(_insets.bottom + AppSizes.minTapTarget));
      expect(tester.getRect(find.byKey(_bodyKey)).bottom, _near(tabBar.top));
      expect(tester.getRect(find.byKey(_navKey)).top, _near(0));
      expect(bodyPadding, EdgeInsets.zero);
    });
  });

  group('AppScaffold top slot with the offline banner', () {
    Widget page(MockConnectivityCubit cubit) =>
        BlocProvider<ConnectivityCubit>.value(
          value: cubit,
          child: AppScaffold(
            navBar: const _NavBarStub(),
            top: const OfflineBanner(),
            scrollable: false,
            body: _InsetProbe((_) {}),
          ),
        );

    testWidgets('offline: the bar is inset by the screen margin, with an s8 '
        'gap above and below', (tester) {
      final cubit = _cubit(ConnectivityStatus.offline);
      return forEachLayout(tester, gutter: false, (_) => page(cubit), (
        layout,
      ) {
        expectNoOverflow(tester);
        final width = layout.size.width;
        final margin = AppSpacing.screenMargin;
        final banner = tester.getRect(find.byType(AppBanner));
        expect(banner.left, _near(margin));
        expect(banner.right, _near(width - margin));
        expect(
          banner.top,
          _near(tester.getRect(find.byKey(_navKey)).bottom + AppSpacing.s8),
        );
        expect(
          tester.getRect(find.byKey(_bodyKey)).top,
          _near(banner.bottom + AppSpacing.s8),
        );
      });
    });

    testWidgets('online: the slot and its gap collapse, so the body starts '
        'right below the nav bar', (tester) async {
      await tester.pumpApp(page(_cubit(ConnectivityStatus.online)));

      expect(find.byType(AppBanner), findsNothing);
      expect(
        tester.getRect(find.byKey(_bodyKey)).top,
        tester.getRect(find.byKey(_navKey)).bottom,
      );
    });
  });
}
