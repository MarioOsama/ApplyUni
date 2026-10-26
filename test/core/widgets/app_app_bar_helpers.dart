// Shared by the AppAppBar tests (one file per variant). Not a test itself:
// the name has no `_test` suffix, so `flutter test` doesn't run it.
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bar_frame.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/pump_app.dart';

/// The key every test gives the `AppAppBar` under test.
const appBarKey = Key('app-bar');

/// An iPhone-like status bar, in logical pixels (the pump helpers use a
/// device pixel ratio of 1).
const double statusBarInset = 54;

/// Whether [layout] is right to left.
bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

/// Finds [matching] inside the bar under test.
Finder inBar(Finder matching) =>
    find.descendant(of: find.byKey(appBarKey), matching: matching);

/// The localizations of the language currently pumped.
AppLocalizations l10nOf(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byKey(appBarKey)));

/// A context inside the bar, for reading `context.appText`.
BuildContext barContext(WidgetTester tester) =>
    tester.element(find.byKey(appBarKey));

/// The status-bar style the bar annotates.
SystemUiOverlayStyle statusBarStyle(WidgetTester tester) {
  final region = inBar(
    find.byWidgetPredicate((w) => w is AnnotatedRegion<SystemUiOverlayStyle>),
  );
  expect(region, findsOneWidget, reason: 'one status-bar annotation');
  return tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(region).value;
}

/// Fails unless [style] sets a transparent status bar with [icons] icons
/// on Android and iOS, and leaves the navigation bar alone (FR-037).
void expectStatusBarOnly(SystemUiOverlayStyle style, Brightness icons) {
  expect(style.statusBarColor, Colors.transparent);
  expect(style.statusBarIconBrightness, icons);
  // iOS names the background's brightness, the opposite of the icons'.
  expect(
    style.statusBarBrightness,
    icons == Brightness.dark ? Brightness.light : Brightness.dark,
  );
  expect(style.systemNavigationBarColor, isNull);
  expect(style.systemNavigationBarIconBrightness, isNull);
  expect(style.systemNavigationBarDividerColor, isNull);
  expect(style.systemNavigationBarContrastEnforced, isNull);
}

/// The white, hairline-bordered box of the bar's `NavBarFrame`.
Container frameBox(WidgetTester tester) => tester.widget<Container>(
  find
      .descendant(
        of: inBar(find.byType(NavBarFrame)),
        matching: find.byType(Container),
      )
      .first,
);

/// The render rect of the bar's `NavBarFrame` box.
Rect frameRect(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: inBar(find.byType(NavBarFrame)),
        matching: find.byType(Container),
      )
      .first,
);

/// The pressed overlay `InteractiveSurface` paints over [surface]'s child.
ShapeDecoration overlayOf(WidgetTester tester, Finder surface) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: surface,
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.position == DecorationPosition.foreground,
          ),
        )
        .first,
  );
  return box.decoration as ShapeDecoration;
}

/// The focus ring `InteractiveSurface` draws around [surface]'s child.
Finder focusRingOf(Finder surface) => find.descendant(
  of: surface,
  matching: find.byWidgetPredicate(
    (w) => w is PositionedDirectional && w.child is IgnorePointer,
  ),
);

/// Fails unless the focus ring around [surface] is a navy ring of the
/// focus-ring width.
void expectFocusRing(WidgetTester tester, Finder surface) {
  final ring = focusRingOf(surface);
  expect(ring, findsOneWidget);
  final decoration =
      tester
              .widget<DecoratedBox>(
                find.descendant(of: ring, matching: find.byType(DecoratedBox)),
              )
              .decoration
          as ShapeDecoration;
  final side = (decoration.shape as OutlinedBorder).side;
  expect(side.width, AppStateTokens.focusRingWidth);
  expect(side.color, AppColors.navy);
}

/// Fails unless [surface] is drawn at the disabled opacity and announced
/// as a disabled button.
void expectDisabled(WidgetTester tester, Finder surface) {
  final opacity = tester.widget<Opacity>(
    find.descendant(of: surface, matching: find.byType(Opacity)).first,
  );
  expect(opacity.opacity, AppStateTokens.disabledOpacity);
  expect(
    tester.getSemantics(surface),
    containsSemantics(
      isButton: true,
      hasEnabledState: true,
      isEnabled: false,
      hasTapAction: false,
    ),
  );
}

/// Fails unless [surface] is announced as an enabled button.
void expectEnabled(WidgetTester tester, Finder surface) {
  expect(
    tester.getSemantics(surface),
    containsSemantics(
      isButton: true,
      hasEnabledState: true,
      isEnabled: true,
      hasTapAction: true,
    ),
  );
}

/// Finds the `InteractiveSurface` that owns [part]'s gesture.
Finder surfaceOf(Finder part) =>
    find.ancestor(of: part, matching: find.byType(InteractiveSurface)).first;

/// Pumps [builder]'s bar at the top of a bare page whose view has a
/// [statusBarInset] top inset, as on a phone.
///
/// The component harness wraps its page in a `SafeArea`, which would
/// consume the inset before the bar could read it, so this pumps without
/// one, as `AppScaffold` does (no outer safe area).
Future<void> pumpWithTopInset(
  WidgetTester tester,
  WidgetBuilder builder, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.padding = const FakeViewPadding(top: statusBarInset);
  addTearDown(tester.view.resetPadding);
  await tester.pumpApp(
    Scaffold(
      backgroundColor: AppColors.ghost,
      body: Column(children: [Builder(builder: builder)]),
    ),
    locale: locale,
  );
}
