import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_shell_scaffold.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/pump_app.dart';

const double _homeInset = 34;
const _childKey = Key('child');
const _aboveKey = Key('above');

List<AppTabItem> _tabs(BuildContext context) {
  final l10n = context.l10n;
  return [
    AppTabItem(icon: AppIcons.compass, label: l10n.tabExplore),
    AppTabItem(icon: AppIcons.heart, label: l10n.tabSaved),
    AppTabItem(icon: AppIcons.fileText, label: l10n.tabApplications),
    AppTabItem(icon: AppIcons.circleUser, label: l10n.tabProfile),
  ];
}

/// Builds the shell with [inset] as the bottom safe area. The harness's
/// `SafeArea` strips the real one, so it is reported again here, as both
/// padding and view padding: Scaffold's bottom slot reads the latter.
///
/// [seenInset] receives the bottom padding the child sees.
WidgetBuilder _shell({
  double inset = 0,
  int current = 0,
  ValueChanged<int>? onTabSelected,
  ValueChanged<double>? seenInset,
  Widget? aboveTabBar,
  Widget Function(BuildContext, Widget)? bottomBuilder,
}) =>
    (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: EdgeInsets.only(bottom: inset),
        viewPadding: EdgeInsets.only(bottom: inset),
      ),
      child: AppShellScaffold(
        currentIndex: current,
        onTabSelected: onTabSelected ?? (_) {},
        tabs: _tabs(context),
        aboveTabBar: aboveTabBar,
        bottomBuilder: bottomBuilder,
        child: Builder(
          builder: (context) {
            seenInset?.call(MediaQuery.paddingOf(context).bottom);
            return const SizedBox.expand(key: _childKey);
          },
        ),
      ),
    );

void main() {
  for (final inset in [0.0, _homeInset]) {
    testWidgets('inset $inset: the child fills the space above the tab bar, '
        'which sits at the bottom and alone pads the inset', (tester) async {
      late double seen;
      await forEachLayout(
        tester,
        _shell(inset: inset, current: 2, seenInset: (v) => seen = v),
        gutter: false,
        (layout) {
          expectNoOverflow(tester);
          final screen = tester.getRect(find.byType(AppShellScaffold));
          final child = tester.getRect(find.byKey(_childKey));
          final bar = tester.getRect(find.byType(AppTabBar));

          expect(child.top, moreOrLessEquals(screen.top));
          expect(child.bottom, moreOrLessEquals(bar.top));
          expect(bar.bottom, moreOrLessEquals(screen.bottom));
          expect(bar.width, moreOrLessEquals(screen.width));
          expect(
            bar.height,
            greaterThanOrEqualTo(AppSizes.tabBarContent + inset),
          );
          // The body never sees the inset, so a tab page's scaffold can't
          // pad it a second time.
          expect(seen, 0);
        },
      );
    });
  }

  testWidgets('the tab bar is the Scaffold bottomNavigationBar and gets the '
      'plain values', (tester) async {
    await pumpComponent(tester, _shell(current: 3), gutter: false);
    final scaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(AppShellScaffold),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.backgroundColor, AppColors.ghost);
    final bar = scaffold.bottomNavigationBar;
    if (bar is! AppTabBar) {
      fail('bottomNavigationBar is not an AppTabBar: $bar');
    }
    expect(bar.currentIndex, 3);
    expect(
      bar.items,
      _tabs(tester.element(find.byType(AppShellScaffold))),
    );
  });

  testWidgets('tapping a tab calls onTabSelected with its index, the current '
      'one included', (tester) async {
    final tapped = <int>[];
    await pumpComponent(
      tester,
      _shell(current: 1, onTabSelected: tapped.add),
      gutter: false,
    );
    final surfaces = find.descendant(
      of: find.byType(AppTabBar),
      matching: find.byType(InteractiveSurface),
    );
    for (var i = 0; i < 4; i++) {
      await tester.tap(surfaces.at(i));
    }
    expect(tapped, [0, 1, 2, 3]);
  });

  testWidgets('in ar the first tab is on the right', (tester) async {
    await forEachLayout(tester, _shell(), gutter: false, (layout) {
      final surfaces = find.descendant(
        of: find.byType(AppTabBar),
        matching: find.byType(InteractiveSurface),
      );
      final first = tester.getCenter(surfaces.first).dx;
      final last = tester.getCenter(surfaces.last).dx;
      final width = tester.getSize(find.byType(AppShellScaffold)).width;
      if (layout.locale.languageCode == 'ar') {
        expect(first, greaterThan(width / 2));
        expect(first, greaterThan(last));
      } else {
        expect(first, lessThan(width / 2));
        expect(first, lessThan(last));
      }
    });
  });

  group('aboveTabBar', () {
    for (final inset in [0.0, _homeInset]) {
      testWidgets('inset $inset: sits between the child and the tab bar and '
          'sees no inset', (tester) async {
        late double above;
        await forEachLayout(
          tester,
          _shell(
            inset: inset,
            aboveTabBar: Builder(
              builder: (context) {
                above = MediaQuery.paddingOf(context).bottom;
                return const SizedBox(key: _aboveKey, height: 60);
              },
            ),
          ),
          gutter: false,
          (layout) {
            expectNoOverflow(tester);
            final child = tester.getRect(find.byKey(_childKey));
            final slot = tester.getRect(find.byKey(_aboveKey));
            final bar = tester.getRect(find.byType(AppTabBar));
            final screen = tester.getRect(find.byType(AppShellScaffold));
            expect(child.bottom, moreOrLessEquals(slot.top));
            expect(slot.bottom, moreOrLessEquals(bar.top));
            expect(slot.width, moreOrLessEquals(screen.width));
            expect(bar.bottom, moreOrLessEquals(screen.bottom));
            expect(
              bar.height,
              greaterThanOrEqualTo(AppSizes.tabBarContent + inset),
            );
            expect(above, 0);
          },
        );
      });
    }

    testWidgets('one that builds to nothing leaves the child down to the '
        'tab bar', (tester) async {
      await pumpComponent(
        tester,
        _shell(aboveTabBar: const SizedBox.shrink()),
        gutter: false,
      );
      expect(
        tester.getRect(find.byKey(_childKey)).bottom,
        moreOrLessEquals(tester.getRect(find.byType(AppTabBar)).top),
      );
    });
  });

  group('bottomBuilder', () {
    const barKey = Key('replacement');

    /// Something that pads the inset itself, as a replacing bar must.
    Widget replacement(BuildContext context, Widget defaultBottom) => Material(
      key: barKey,
      color: AppColors.white,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: const SizedBox(height: 56),
      ),
    );

    for (final inset in [0.0, _homeInset]) {
      testWidgets('inset $inset: what it returns replaces the tab bar, in '
          'the bottom slot, with the body above it', (tester) async {
        late double seen;
        await forEachLayout(
          tester,
          _shell(
            inset: inset,
            seenInset: (v) => seen = v,
            bottomBuilder: replacement,
          ),
          gutter: false,
          (layout) {
            expectNoOverflow(tester);
            final child = tester.getRect(find.byKey(_childKey));
            final bar = tester.getRect(find.byKey(barKey));
            final screen = tester.getRect(find.byType(AppShellScaffold));
            expect(find.byType(AppTabBar), findsNothing);
            expect(child.bottom, moreOrLessEquals(bar.top));
            expect(bar.bottom, moreOrLessEquals(screen.bottom));
            expect(bar.height, moreOrLessEquals(56 + inset));
            // The body still sees no inset: the bar pads it.
            expect(seen, 0);
          },
        );
      });
    }

    testWidgets('it gets the default bottom, so it can return it', (
      tester,
    ) async {
      Widget? given;
      await pumpComponent(
        tester,
        _shell(
          aboveTabBar: const SizedBox(key: _aboveKey, height: 60),
          bottomBuilder: (context, defaultBottom) {
            given = defaultBottom;
            return defaultBottom;
          },
        ),
        gutter: false,
      );
      expect(given, isNotNull);
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(find.byKey(_aboveKey), findsOneWidget);
    });

    testWidgets('a snackbar floats above what it returns', (tester) async {
      // The shell's scaffold is the root one, as in the app; the harness's
      // own scaffold would take the snackbar instead.
      await tester.pumpApp(
        Builder(builder: _shell(bottomBuilder: replacement)),
      );
      ScaffoldMessenger.of(
        tester.element(find.byType(AppShellScaffold)),
      ).showSnackBar(
        const SnackBar(
          content: Text('Hello'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Hello')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(barKey)).top),
      );
    });
  });
}
