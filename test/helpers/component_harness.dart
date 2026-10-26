/// The shared harness for the design-system component tests (spec 002,
/// T024, "Component test standard" in `tasks.md`).
///
/// Every helper here can fail, and `component_harness_test.dart` proves it.
/// A harness that only ever passes would let every component test pass
/// vacuously.
///
/// Typical use (the component and l10n key are illustrative), one
/// `testWidgets` covering both languages and all three screens:
///
/// ```dart
/// testWidgets('back button: no overflow, tap target, label', (tester) {
///   return forEachLayout(
///     tester,
///     (context) => AppIconButton(icon: AppIcons.back, onPressed: () {}),
///     (layout) {
///       expectNoOverflow(tester);
///       expectMinTapTarget(tester, find.byType(AppIconButton));
///       expectLocalizedLabel(
///         tester,
///         find.byType(AppIconButton),
///         en: AppLocalizationsEn().back,
///         ar: AppLocalizationsAr().back,
///       );
///     },
///   );
/// });
/// ```
library;

import 'dart:async';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

/// One screen, text scale and language that a component is checked in.
@immutable
final class ComponentLayout {
  /// Creates a [ComponentLayout].
  const ComponentLayout({
    required this.locale,
    required this.size,
    required this.textScale,
  });

  /// The language, and with it the text direction.
  final Locale locale;

  /// The logical screen size.
  final Size size;

  /// The system text scale.
  final double textScale;

  /// The Claude Design frame at the default text scale.
  static const Size designSize = Size(402, 874);

  /// The smallest supported phone; with text scale 1.3 it is where
  /// overflow shows up first.
  static const Size smallSize = Size(360, 640);

  /// The largest guaranteed phone (FR-046), where ScreenUtil scales up.
  static const Size largeSize = Size(440, 956);

  /// The text scale the overflow checks use (CLAUDE.md §8).
  static const double largeTextScale = 1.3;

  /// The screens and text scales every component is checked at.
  static const List<(Size, double)> screens = [
    (designSize, 1),
    (smallSize, largeTextScale),
    (largeSize, largeTextScale),
  ];

  /// The app's languages: English (LTR) and Arabic (RTL).
  static const List<Locale> locales = [Locale('en'), Locale('ar')];

  /// Every language × screen pair, `en` first: six layouts.
  static final List<ComponentLayout> all = [
    for (final locale in locales)
      for (final (size, textScale) in screens)
        ComponentLayout(locale: locale, size: size, textScale: textScale),
  ];

  @override
  String toString() =>
      '${locale.languageCode} '
      '${size.width.toStringAsFixed(0)}x${size.height.toStringAsFixed(0)} '
      '@$textScale';

  @override
  bool operator ==(Object other) =>
      other is ComponentLayout &&
      other.locale == locale &&
      other.size == size &&
      other.textScale == textScale;

  @override
  int get hashCode => Object.hash(locale, size, textScale);
}

/// Pumps the widget [builder] returns on a Ghost page, inside the app shell
/// of `pumpApp` (ScreenUtil, theme, localizations, text scale).
///
/// The component sits centred, under loose constraints, so it gets its own
/// size rather than the screen's. With [gutter] (the default) it is also
/// inset by the screen margin, as on a real page; turn it off for
/// full-bleed parts such as bars. [background] replaces the Ghost page
/// colour, for components designed on white.
///
/// [builder] gets a context below the localizations, so it can read
/// `context.l10n` and pick sample text per language.
///
/// With [animated] true it pumps one frame and then [AppMotion.stateChange]
/// instead of settling. Use it for anything with a spinner or shimmer,
/// because `pumpAndSettle` never finishes there.
Future<void> pumpComponent(
  WidgetTester tester,
  WidgetBuilder builder, {
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.designSize,
  double textScale = 1.0,
  Color? background,
  bool animated = false,
  bool gutter = true,
}) async {
  await tester.pumpApp(
    Scaffold(
      backgroundColor: background ?? AppColors.ghost,
      body: SafeArea(
        child: Center(
          child: Builder(
            builder: (context) => gutter
                ? Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.screenMargin,
                    ),
                    child: builder(context),
                  )
                : builder(context),
          ),
        ),
      ),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
    settle: !animated,
  );
  if (animated) await tester.pump(AppMotion.stateChange);
}

/// Pumps [builder] once per [layouts] (by default [ComponentLayout.all]:
/// `en` and `ar` × 402 × 874 @ 1.0, 360 × 640 @ 1.3 and 440 × 956 @ 1.3) and
/// runs [body] after each pump, all inside one `testWidgets`.
///
/// - The tree is unmounted before each layout, so no State and no render
///   object carries over. That matters for [expectNoOverflow]: a Flex
///   reports overflow only once per render object, so a reused tree would
///   hide the second overflow.
/// - A [TestFailure] from [body] is rethrown with the layout in front, for
///   example `[ar 360x640 @1.3] …`, so a failure names its case.
/// - The view's size and pixel ratio are reset when the run ends, pass or
///   fail, so the last layout doesn't leak into the rest of the test.
///
/// [background], [animated] and [gutter] work as in [pumpComponent].
Future<void> forEachLayout(
  WidgetTester tester,
  WidgetBuilder builder,
  FutureOr<void> Function(ComponentLayout layout) body, {
  Iterable<ComponentLayout>? layouts,
  Color? background,
  bool animated = false,
  bool gutter = true,
}) async {
  try {
    for (final layout in layouts ?? ComponentLayout.all) {
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpComponent(
        tester,
        builder,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        background: background,
        animated: animated,
        gutter: gutter,
      );
      try {
        await body(layout);
      } on TestFailure catch (failure, stackTrace) {
        Error.throwWithStackTrace(
          TestFailure('[$layout] ${failure.message}'),
          stackTrace,
        );
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  } finally {
    tester.view
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  }
}

/// Fails if anything threw while laying out or painting, overflow included.
///
/// It consumes the pending exception (`tester.takeException()`), so call
/// it after the pump that should be clean. Overflow is reported at paint
/// time, which every pump helper here includes. A Flex of zero height
/// skips painting and so reports nothing; give probe rows a height.
void expectNoOverflow(WidgetTester tester, {String? reason}) {
  final exception = tester.takeException();
  expect(
    exception,
    isNull,
    reason:
        '${reason == null ? '' : '$reason: '}'
        'expected no overflow or layout error, got: $exception',
  );
}

/// Fails unless every widget [finder] matches has a hit area of at least
/// [AppSizes.minTapTarget] on both axes (CLAUDE.md §8, FR-041).
///
/// Point [finder] at the widget that owns the gesture (the component, or
/// its `InteractiveSurface`), not at the visual child: a 44 visual inside a
/// 48 hit area is correct. It fails when [finder] matches nothing, so a
/// mistyped finder can't pass.
void expectMinTapTarget(WidgetTester tester, Finder finder) {
  expect(finder, findsWidgets, reason: 'no tappable to measure');
  const min = AppSizes.minTapTarget;
  final count = finder.evaluate().length;
  for (var i = 0; i < count; i++) {
    final size = tester.getSize(finder.at(i));
    expect(
      size.width,
      greaterThanOrEqualTo(min),
      reason: 'hit area width of match $i is ${size.width}, under $min',
    );
    expect(
      size.height,
      greaterThanOrEqualTo(min),
      reason: 'hit area height of match $i is ${size.height}, under $min',
    );
  }
}

/// Fails unless the semantics label of [finder] is [en] when English is
/// pumped and [ar] when Arabic is.
///
/// It checks the language currently pumped, read from the widget's own
/// `Localizations`, so it covers both languages only when the test pumps
/// both: call it inside [forEachLayout]. A label hardcoded in English then
/// fails the `ar` cases.
///
/// [finder] can be the whole component: the label is read from the topmost
/// semantics node inside it, even when padding or constraints wrap its
/// `Semantics`. When the subtree has no node of its own (its semantics are
/// merged upward), the node it is merged into is used. Merged child labels
/// count, as a screen reader announces them; the label must match exactly.
void expectLocalizedLabel(
  WidgetTester tester,
  Finder finder, {
  required String en,
  required String ar,
}) {
  expect(finder, findsOneWidget, reason: 'no widget to read a label from');
  final language = Localizations.localeOf(tester.element(finder)).languageCode;
  final expected = switch (language) {
    'en' => en,
    'ar' => ar,
    _ => fail('expectLocalizedLabel: unsupported language "$language"'),
  };
  expect(
    _announcedNode(tester, finder).getSemanticsData().label,
    expected,
    reason: 'semantics label in "$language"',
  );
}

/// The semantics node a screen reader focuses for [finder]'s subtree.
///
/// `tester.getSemantics` alone walks up from the finder's first render
/// object, so a component whose outer render object is a `Padding` around
/// its `Semantics` would yield the page's node instead.
SemanticsNode _announcedNode(WidgetTester tester, Finder finder) {
  final subtree = find.descendant(
    of: finder,
    matching: find.byWidgetPredicate((_) => true),
    matchRoot: true,
  );
  // Elements come in depth-first order, so the first node is the topmost.
  for (final element in subtree.evaluate()) {
    final own = element.renderObject?.debugSemantics;
    if (own == null) continue;
    var node = own;
    while (node.isMergedIntoParent) {
      final parent = node.parent;
      if (parent == null) break;
      node = parent;
    }
    return node;
  }
  return tester.getSemantics(finder);
}
