import 'dart:math' as math;

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';

/// One layout a screen is checked at.
typedef _Layout = ({Size size, double textScale, Locale locale});

/// A screen under test, and how to open it.
class _PageCase {
  const _PageCase(
    this.name,
    this.open,
    this.shows, {
    this.skipsTextContrast,
    this.checksRealContrast,
  });

  final String name;

  /// Pumps the screen at the given layout.
  final Future<void> Function(WidgetTester tester, _Layout layout) open;

  /// Controls that must be on screen, so a case can't pass by checking a
  /// page that silently stopped rendering them.
  final List<Finder> Function() shows;

  /// The layouts where `textContrastGuideline` is skipped, or null to run
  /// it everywhere; see [_latinAtScale1].
  final bool Function(_Layout layout)? skipsTextContrast;

  /// Checks the real text colours where the guideline is skipped, or null
  /// when the page's own test already does.
  final void Function(WidgetTester tester)? checksRealContrast;
}

// The offline banner's icon; the banner itself is in the tree even online.
Finder _banner() => find.byIcon(AppIcons.wifiOff);

// A small phone, the Claude Design frame and a large phone (SC-009).
const _sizes = [Size(360, 780), Size(402, 874), Size(430, 932)];
const _textScales = [1.0, 1.3];
const _locales = [Locale('en'), Locale('ar')];

/// The dev build's tab entry as T065 specifies it, so the guidelines check a
/// realistic control rather than a stand-in.
DevRoutes _devRoutes() => DevRoutes(
  routes: const [],
  tabSubRoutes: (_) => const [],
  entry: (context) =>
      AppButton.outline(label: context.l10n.devToolsLabel, onPressed: () {}),
);

/// Opens [tab] in the shell through the real router, as the app shows it:
/// the large nav bar, the placeholder and the tab bar together.
Future<void> Function(WidgetTester, _Layout) _openTab(
  AppTab tab, {
  Flavor flavor = Flavor.prod,
  DevRoutes? dev,
}) => (tester, layout) async {
  // One router per test: rootNavigatorKey is a static GlobalKey.
  final router = AppRouter.create(
    flavor: flavor,
    errorReporter: const NoopErrorReporter(),
    dev: dev,
  );
  addTearDown(router.dispose);
  await tester.pumpRouterApp(
    router,
    size: layout.size,
    textScale: layout.textScale,
    locale: layout.locale,
  );
  if (tab != AppTab.explore) {
    router.go(tab.path);
    await tester.pumpAndSettle();
  }
};

// The guideline takes the most frequent "dark" pixel in a text's rect as
// its colour. Thin Latin strokes at text scale 1.0 leave that pixel an
// anti-aliased grey, so in some layouts it reports far less than the real
// contrast:
// - AppEmptyState's 15-pt body, Navy on Ghost (about 14:1), read as 1.4-2.1;
// - the tab bar's 11-pt inactive labels, Slate on White (about 4.7:1), read
//   as 1.4-2.9.
// Text scale 1.3 and Arabic pass in every layout, which fits that reading.
// So the guideline is skipped only in the layouts where it misreads, and
// the real colours are checked there instead.
bool _latinAtScale1(_Layout layout) =>
    layout.textScale == 1.0 && layout.locale.languageCode == 'en';

/// WCAG AA for normal-size text, the guideline's own threshold.
const double _minTextContrast = 4.5;

/// The WCAG contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Expects every text under [of] to reach [_minTextContrast] on
/// [background], using the colour each text is really drawn in.
void _expectTextContrast(WidgetTester tester, Finder of, Color background) {
  final texts = tester.widgetList<RichText>(
    // Through Text, so icons (also drawn as RichText glyphs) are left out.
    find.descendant(
      of: find.descendant(of: of, matching: find.byType(Text)),
      matching: find.byType(RichText),
    ),
  );
  expect(texts, isNotEmpty);
  for (final text in texts) {
    final color =
        text.text.style?.color ??
        fail('"${text.text.toPlainText()}" has no colour');
    expect(
      _contrast(color, background),
      greaterThanOrEqualTo(_minTextContrast),
      reason: text.text.toPlainText(),
    );
  }
}

/// What the guideline misreads on a tab screen, from the real colours: the
/// tab labels on the bar's white surface (asserted in app_tab_bar_test.dart)
/// and the placeholder's texts on the page background.
void _expectTabTextContrast(WidgetTester tester) {
  _expectTextContrast(tester, find.byType(AppTabBar), AppColors.white);
  final page = tester.widget<Scaffold>(
    find
        .ancestor(
          of: find.byType(AppEmptyState),
          matching: find.byType(Scaffold),
        )
        .first,
  );
  _expectTextContrast(
    tester,
    find.byType(AppEmptyState),
    page.backgroundColor ?? fail('the page has no background colour'),
  );
}

final List<_PageCase> _pages = [
  // Prod, the shipping config. isRelease defaults to kReleaseMode, which is
  // false under flutter test, so Profile shows the test error button.
  for (final tab in AppTab.values)
    _PageCase(
      '${tab.name} tab prod (debug)',
      _openTab(tab),
      () => [
        _banner(),
        find.byType(AppTabBar),
        if (tab == AppTab.profile) find.byType(TestErrorButton),
      ],
      // Saved on the 430 screen is the one Latin 1.0 layout it reads right.
      skipsTextContrast: (layout) =>
          _latinAtScale1(layout) &&
          !(tab == AppTab.saved && layout.size.width == 430),
      checksRealContrast: _expectTabTextContrast,
    ),
  _PageCase(
    'explore tab dev',
    _openTab(AppTab.explore, flavor: Flavor.dev, dev: _devRoutes()),
    () => [_banner(), find.byType(AppTabBar), find.byType(AppButton)],
    skipsTextContrast: _latinAtScale1,
    checksRealContrast: _expectTabTextContrast,
  ),
  // NotFoundPage has no offline banner, so the cubit is unused.
  _PageCase(
    'NotFoundPage',
    (tester, layout) => tester.pumpApp(
      const NotFoundPage(),
      size: layout.size,
      textScale: layout.textScale,
      locale: layout.locale,
    ),
    // The back control and "Go home" (T063).
    () => [find.byType(AppAppBar), find.byType(AppButton)],
    // It misreads on the two smaller screens. AppEmptyState alone fails the
    // same way; the body's colours are asserted as tokens in
    // not_found_page_test.dart.
    skipsTextContrast: (layout) =>
        _latinAtScale1(layout) && layout.size.width < 430,
  ),
];

void main() {
  late MockConnectivityCubit connectivityCubit;

  setUp(() {
    connectivityCubit = MockConnectivityCubit();
    // Offline, so the banner is visible and is checked with the page.
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(
        status: ConnectivityStatus.offline,
      ),
    );
    // The router's shell reads it from the service locator.
    sl.registerFactory<ConnectivityCubit>(() => connectivityCubit);
  });

  tearDown(() => sl.unregister<ConnectivityCubit>());

  group('responsive layout and accessibility (SC-009, FR-035, FR-036)', () {
    for (final page in _pages) {
      for (final size in _sizes) {
        for (final textScale in _textScales) {
          for (final locale in _locales) {
            final layout = (
              size: size,
              textScale: textScale,
              locale: locale,
            );
            final name =
                '${page.name} at ${size.width.toInt()}x'
                '${size.height.toInt()}, text scale $textScale, '
                '${locale.languageCode}';

            testWidgets(name, (tester) async {
              final semantics = tester.ensureSemantics();
              // Disposed in finally so a failed expectation doesn't also
              // report a leaked semantics handle.
              try {
                await page.open(tester, layout);

                expect(tester.takeException(), isNull, reason: 'overflow');
                for (final finder in page.shows()) {
                  expect(finder, findsOneWidget);
                }
                await expectLater(
                  tester,
                  meetsGuideline(androidTapTargetGuideline),
                );
                await expectLater(
                  tester,
                  meetsGuideline(labeledTapTargetGuideline),
                );
                if (page.skipsTextContrast?.call(layout) ?? false) {
                  page.checksRealContrast?.call(tester);
                } else {
                  await expectLater(
                    tester,
                    meetsGuideline(textContrastGuideline),
                  );
                }
              } finally {
                semantics.dispose();
              }
            });
          }
        }
      }
    }
  });
}
