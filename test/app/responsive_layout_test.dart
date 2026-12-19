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
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/applications/applications_samples.dart';
import '../features/auth/auth_samples.dart';
import '../features/saved/saved_samples.dart';
import '../helpers/fake_explore.dart';
import '../helpers/fake_profile.dart';
import '../helpers/mocks.dart';
import '../helpers/no_applications.dart';
import '../helpers/no_documents.dart';
import '../helpers/no_saved.dart';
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
  AuthState authState = const AuthState.unauthenticated(),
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
    authState: authState,
  );
  if (tab != AppTab.explore) {
    router.go(tab.path);
    await tester.pumpAndSettle();
  }
};

// The guideline takes the most frequent "dark" pixel in a text's rect as
// its colour. Thin strokes leave that pixel an anti-aliased grey, so in some
// layouts it reports far less than the real contrast:
// - AppEmptyState's 15-pt body, Navy on Ghost (about 14:1), read as 1.4-2.1;
// - the tab bar's 11-pt inactive labels, Slate on White (about 4.7:1), read
//   as 1.4-2.9 on Windows, and 1.7-3.9 on Linux CI, there also in Arabic and
//   at text scale 1.3.
// Which layouts it misreads depends on the OS's text rasterizer, so the tab
// screens never use it: [_expectAllTextContrast] checks every text's real
// colour on its real background instead. NotFoundPage reads right on both
// OSes outside the Latin 1.0 layouts, so it keeps the guideline there.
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

/// The colour [element] is drawn on: the nearest opaque fill above it. A
/// gradient counts as its lowest-contrast stop, which the caller gets by
/// checking each one.
List<Color> _backgroundsOf(Element element) {
  List<Color>? found;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    final fill = switch (widget) {
      ColoredBox(:final color) => [color],
      DecoratedBox(decoration: BoxDecoration(:final gradient?)) =>
        gradient.colors,
      DecoratedBox(decoration: BoxDecoration(:final color?)) => [color],
      Material(:final color?) => [color],
      Scaffold(:final backgroundColor?) => [backgroundColor],
      _ => null,
    };
    // Translucent fills (overlays, transparent Material) let the colour
    // below show through, so keep walking up.
    if (fill == null || fill.any((c) => c.a < 1)) return true;
    found = fill;
    return false;
  });
  return found ?? fail('no opaque background above ${element.widget}');
}

/// Expects every text on screen to reach [_minTextContrast] on the fill it
/// is drawn on, from the colours really used rather than from pixels.
///
/// It fails unless the tab bar's labels are among the texts checked, so a
/// screen that stopped rendering can't pass with nothing to check.
void _expectAllTextContrast(WidgetTester tester) {
  // Through Text, so icons (also drawn as RichText glyphs) are left out.
  final texts = find.descendant(
    of: find.byType(Text),
    matching: find.byType(RichText),
  );
  final tabLabels = find.descendant(
    of: find.byType(AppTabBar),
    matching: texts,
  );
  expect(tabLabels, findsNWidgets(AppTab.values.length));
  // The avatar's initials are the design's white on the brand gradient
  // (4.1:1 at its lightest stop, bold and decorative: the avatar is read by
  // its own label, and its tokens are asserted in app_initials_avatar_test).
  final avatarTexts = find
      .descendant(of: find.byType(AppInitialsAvatar), matching: texts)
      .evaluate()
      .toSet();
  for (final element in texts.evaluate()) {
    if (avatarTexts.contains(element)) continue;
    final text = (element.widget as RichText).text;
    final color =
        text.style?.color ?? fail('"${text.toPlainText()}" has no colour');
    for (final background in _backgroundsOf(element)) {
      expect(
        _contrast(color, background),
        greaterThanOrEqualTo(_minTextContrast),
        reason: '"${text.toPlainText()}" on $background',
      );
    }
  }
}

final List<_PageCase> _pages = [
  // Prod, the shipping config. isRelease defaults to kReleaseMode, which is
  // false under flutter test, so Profile shows the test error button. Signed
  // in, so Profile is the sign-out page (A.11), which has the button.
  for (final tab in AppTab.values)
    _PageCase(
      '${tab.name} tab prod (debug)',
      _openTab(
        tab,
        authState: const AuthState.authenticated(student: sampleStudent),
      ),
      () => [
        _banner(),
        find.byType(AppTabBar),
        if (tab == AppTab.profile) find.byType(TestErrorButton),
      ],
      skipsTextContrast: (_) => true,
      checksRealContrast: _expectAllTextContrast,
    ),
  _PageCase(
    'explore tab dev',
    (tester, layout) async {
      await _openTab(AppTab.explore, flavor: Flavor.dev, dev: _devRoutes())(
        tester,
        layout,
      );
      // The entry ends Explore's scroll, under the chips, the fields and
      // the universities.
      await tester.scrollUntilVisible(
        find.byType(AppButton),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
    },
    () => [_banner(), find.byType(AppTabBar), find.byType(AppButton)],
    skipsTextContrast: (_) => true,
    checksRealContrast: _expectAllTextContrast,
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
    registerFakeExplore();
    registerNoDocuments();
    // Offline like the shell's cubit above, so Profile's own banner shows.
    registerFakeProfile(
      connectivity: () => Stream.value(ConnectivityStatus.offline),
    );
    // The Saved tab shows a list, so its rows and Compare are checked.
    registerNoSaved(null, [
      SavedSamples.row(1),
      SavedSamples.row(2, name: 'Diploma in Accountancy'),
    ]);
    // The Applications tab shows cards, so their wrapping is checked too.
    registerNoApplications(null, [
      ApplicationsSamples.application(universityCount: 5),
      ApplicationsSamples.application(id: 2, universityCount: 1),
    ]);
  });

  tearDown(() async {
    await sl.unregister<ConnectivityCubit>();
    await unregisterFakeExplore();
    await unregisterNoSaved();
    await unregisterNoApplications();
  });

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
