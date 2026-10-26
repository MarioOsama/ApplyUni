import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

const _visualKey = Key('visual');
const _label = 'Close';

/// The surface's shape. Built lazily: radii scale, so they can only be read
/// inside the ScreenUtil subtree. The side checks that the overlay drops it.
RoundedRectangleBorder _shape() => RoundedRectangleBorder(
  borderRadius: AppRadii.cardBorder,
  side: const BorderSide(color: AppColors.line),
);

/// The design's 44 floating button visual (smaller than the tap floor).
Widget _smallVisual() => Builder(
  builder: (_) =>
      SizedBox.square(key: _visualKey, dimension: AppSizes.floatingButton),
);

Finder _inSurface(Finder matching) =>
    find.descendant(of: find.byType(InteractiveSurface), matching: matching);

final Finder _ring = _inSurface(find.byType(PositionedDirectional));

ShapeDecoration _ringDecoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find.descendant(of: _ring, matching: find.byType(DecoratedBox)),
            )
            .decoration
        as ShapeDecoration;

ShapeDecoration _overlay(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    _inSurface(
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground,
      ),
    ),
  );
  return box.decoration as ShapeDecoration;
}

FocusNode _focusNode(WidgetTester tester) =>
    Focus.of(tester.element(find.byKey(_visualKey)));

void _resetHighlightStrategyAfterTest() {
  // The focus manager is global: leave it as the next test expects.
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

Future<void> _pumpSurface(
  WidgetTester tester, {
  required Locale locale,
  VoidCallback? onTap,
  bool filled = false,
  bool button = true,
  bool? selected,
  Set<WidgetState>? forced,
  Size size = const Size(402, 874),
  Widget Function()? child,
  bool insetFocusRing = false,
  OutlinedBorder Function()? shape,
}) {
  return tester.pumpApp(
    Center(
      child: Builder(
        builder: (_) {
          Widget surface = InteractiveSurface(
            onTap: onTap,
            filled: filled,
            shape: (shape ?? _shape)(),
            semanticLabel: _label,
            button: button,
            selected: selected,
            insetFocusRing: insetFocusRing,
            child: (child ?? _smallVisual)(),
          );
          if (forced != null) {
            surface = ForcedInteractionState(states: forced, child: surface);
          }
          return surface;
        },
      ),
    ),
    locale: locale,
    size: size,
  );
}

void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    group('InteractiveSurface (${locale.languageCode})', () {
      group('pressed overlay', () {
        testWidgets(
          'is absent at rest and follows the shape without its side',
          (
            tester,
          ) async {
            await _pumpSurface(tester, locale: locale, onTap: () {});

            final overlay = _overlay(tester);
            expect(overlay.color, isNull);
            expect(overlay.shape, _shape().copyWith(side: BorderSide.none));
          },
        );

        testWidgets('is navy 8% on a light control while the pointer is down', (
          tester,
        ) async {
          var taps = 0;
          await _pumpSurface(tester, locale: locale, onTap: () => taps++);

          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(_visualKey)),
          );
          await tester.pump(kPressTimeout);
          expect(_overlay(tester).color, AppStateTokens.pressedOverlayOnLight);

          await gesture.up();
          await tester.pump();
          expect(_overlay(tester).color, isNull);
          expect(taps, 1);
        });

        testWidgets('is white 12% on a filled control', (tester) async {
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            filled: true,
          );

          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(_visualKey)),
          );
          await tester.pump(kPressTimeout);
          expect(_overlay(tester).color, AppStateTokens.pressedOverlayOnFilled);
          await gesture.up();
        });

        testWidgets('clears when the press is cancelled by dragging away', (
          tester,
        ) async {
          var taps = 0;
          await _pumpSurface(tester, locale: locale, onTap: () => taps++);

          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(_visualKey)),
          );
          await tester.pump(kPressTimeout);
          await gesture.moveBy(const Offset(0, 200));
          await tester.pump();
          expect(_overlay(tester).color, isNull);
          await gesture.up();
          expect(taps, 0);
        });

        testWidgets('does not stick after being disabled mid-press', (
          tester,
        ) async {
          final onTap = ValueNotifier<VoidCallback?>(() {});
          addTearDown(onTap.dispose);
          await tester.pumpApp(
            Center(
              child: ValueListenableBuilder<VoidCallback?>(
                valueListenable: onTap,
                builder: (_, callback, _) => InteractiveSurface(
                  onTap: callback,
                  shape: _shape(),
                  child: _smallVisual(),
                ),
              ),
            ),
            locale: locale,
          );

          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(_visualKey)),
          );
          await tester.pump(kPressTimeout);
          expect(_overlay(tester).color, isNotNull);

          onTap.value = null;
          await tester.pump();
          onTap.value = () {};
          await tester.pump();
          expect(_overlay(tester).color, isNull);
          await gesture.up();
        });
      });

      group('disabled', () {
        testWidgets('draws at disabledOpacity; enabled draws opaque', (
          tester,
        ) async {
          await _pumpSurface(tester, locale: locale);
          final opacity = _inSurface(find.byType(Opacity));
          expect(
            tester.widget<Opacity>(opacity).opacity,
            AppStateTokens.disabledOpacity,
          );

          await _pumpSurface(tester, locale: locale, onTap: () {});
          expect(tester.widget<Opacity>(opacity).opacity, 1);
        });

        testWidgets('is announced disabled, with no tap action', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await _pumpSurface(tester, locale: locale);

          expect(
            tester.getSemantics(find.byType(InteractiveSurface)),
            containsSemantics(
              label: _label,
              isButton: true,
              hasEnabledState: true,
              isEnabled: false,
              hasTapAction: false,
              isFocusable: false,
            ),
          );
          semantics.dispose();
        });

        testWidgets('takes no keyboard focus and shows no press', (
          tester,
        ) async {
          _resetHighlightStrategyAfterTest();
          await _pumpSurface(tester, locale: locale);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focusNode(tester).hasFocus, isFalse);
          expect(_ring, findsNothing);

          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(_visualKey)),
          );
          await tester.pump(kPressTimeout);
          expect(_overlay(tester).color, isNull);
          await gesture.up();
        });

        testWidgets('keeps focus out of focusable children too', (
          tester,
        ) async {
          _resetHighlightStrategyAfterTest();
          final inner = FocusNode();
          addTearDown(inner.dispose);
          await _pumpSurface(
            tester,
            locale: locale,
            child: () => Focus(focusNode: inner, child: _smallVisual()),
          );

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(inner.hasFocus, isFalse);
        });
      });

      group('focus ring', () {
        testWidgets('shows on keyboard focus, outset by the gap, and Enter '
            'activates', (tester) async {
          _resetHighlightStrategyAfterTest();
          var taps = 0;
          await _pumpSurface(tester, locale: locale, onTap: () => taps++);
          expect(_ring, findsNothing);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focusNode(tester).hasFocus, isTrue);
          expect(_ring, findsOneWidget);

          final gap = AppStateTokens.focusRingGap;
          expect(
            tester.getRect(_ring),
            tester.getRect(find.byKey(_visualKey)).inflate(gap),
          );
          final ring =
              tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: _ring,
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .decoration
                  as ShapeDecoration;
          final ringShape = ring.shape as RoundedRectangleBorder;
          expect(ringShape.side.width, AppStateTokens.focusRingWidth);
          expect(ringShape.side.color, AppColors.navy);
          expect(ringShape.side.strokeAlign, BorderSide.strokeAlignOutside);
          // Corners grow with the gap so the ring stays parallel to the edge.
          expect(
            ringShape.borderRadius,
            AppRadii.cardBorder + BorderRadius.circular(gap),
          );

          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(taps, 1);
        });

        testWidgets('inset: drawn inside the box, the gap in from its edge', (
          tester,
        ) async {
          _resetHighlightStrategyAfterTest();
          // A row-sized visual with one rounded corner, given as start so
          // the ring has to resolve it for the text direction.
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            insetFocusRing: true,
            shape: () => RoundedRectangleBorder(
              borderRadius: BorderRadiusDirectional.only(
                topStart: AppRadii.card,
              ),
            ),
            child: () => SizedBox(
              key: _visualKey,
              width: AppSizes.cardCompactWidth,
              height: AppSizes.buttonHeight,
            ),
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_ring, findsOneWidget);

          final gap = AppStateTokens.focusRingGap;
          final box = tester.getRect(find.byKey(_visualKey));
          final ringRect = tester.getRect(_ring);
          expect(ringRect, box.deflate(gap));
          // With the stroke inside the ring rect, the whole stroke is in
          // the box.
          expect(box.intersect(ringRect), ringRect);

          final ringShape =
              _ringDecoration(tester).shape as RoundedRectangleBorder;
          expect(ringShape.side.width, AppStateTokens.focusRingWidth);
          expect(ringShape.side.color, AppColors.navy);
          expect(ringShape.side.strokeAlign, BorderSide.strokeAlignInside);
          // The start corner shrinks by the gap; square corners stay
          // square rather than going negative.
          final inner = AppRadii.card - Radius.circular(gap);
          expect(
            ringShape.borderRadius,
            locale.languageCode == 'ar'
                ? BorderRadius.only(topRight: inner)
                : BorderRadius.only(topLeft: inner),
          );
        });

        testWidgets('inset is off by default: the ring sits outside', (
          tester,
        ) async {
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            forced: {WidgetState.focused},
          );
          final box = tester.getRect(find.byKey(_visualKey));
          final ringRect = tester.getRect(_ring);
          expect(ringRect, box.inflate(AppStateTokens.focusRingGap));
          expect(
            (_ringDecoration(tester).shape as RoundedRectangleBorder)
                .side
                .strokeAlign,
            BorderSide.strokeAlignOutside,
          );
        });

        testWidgets('stays hidden on touch focus', (tester) async {
          _resetHighlightStrategyAfterTest();
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.alwaysTouch;
          await _pumpSurface(tester, locale: locale, onTap: () {});

          _focusNode(tester).requestFocus();
          await tester.pump();
          expect(_focusNode(tester).hasFocus, isTrue);
          expect(_ring, findsNothing);

          // The same focus, now from a keyboard, shows it.
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.alwaysTraditional;
          await tester.pump();
          expect(_ring, findsOneWidget);
        });
      });

      group('hit area', () {
        testWidgets('a 44 visual stays 44, centred in a 48 hit area', (
          tester,
        ) async {
          var taps = 0;
          await _pumpSurface(tester, locale: locale, onTap: () => taps++);

          final surface = tester.getRect(find.byType(InteractiveSurface));
          final visual = tester.getRect(find.byKey(_visualKey));
          expect(visual.size, Size.square(AppSizes.floatingButton));
          expect(surface.size, const Size.square(AppSizes.minTapTarget));
          expect(visual.center, surface.center);

          // Just inside the 48 box, outside the 44 visual: still a tap.
          final edge = surface.topLeft + const Offset(1, 1);
          expect(visual.contains(edge), isFalse);
          await tester.tapAt(edge);
          expect(taps, 1);

          // Just outside the 48 box: not a tap.
          await tester.tapAt(surface.topLeft - const Offset(1, 1));
          expect(taps, 1);
        });

        testWidgets('the semantic rect is the 48 hit area', (tester) async {
          final semantics = tester.ensureSemantics();
          await _pumpSurface(tester, locale: locale, onTap: () {});

          expect(
            tester.getSemantics(find.byType(InteractiveSurface)).rect.size,
            const Size.square(AppSizes.minTapTarget),
          );
          semantics.dispose();
        });

        testWidgets('the 48 floor holds unscaled on a 360-wide phone', (
          tester,
        ) async {
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            size: const Size(360, 640),
          );

          final visual = tester.getSize(find.byKey(_visualKey));
          expect(visual.width, lessThan(AppSizes.minTapTarget));
          expect(
            tester.getSize(find.byType(InteractiveSurface)),
            const Size.square(AppSizes.minTapTarget),
          );
        });

        testWidgets('a visual larger than 48 is not enlarged', (tester) async {
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            child: () => SizedBox(
              key: _visualKey,
              width: AppSizes.cardCompactWidth,
              height: AppSizes.buttonHeight,
            ),
          );

          expect(
            tester.getSize(find.byType(InteractiveSurface)),
            tester.getSize(find.byKey(_visualKey)),
          );
        });

        testWidgets('tight constraints reach the visual unchanged', (
          tester,
        ) async {
          // A childless ColoredBox takes the smallest size it may: it would
          // collapse to zero if the surface loosened the constraints.
          await tester.pumpApp(
            Center(
              child: Builder(
                builder: (_) => SizedBox(
                  width: AppSizes.cardCompactWidth,
                  height: AppSizes.buttonHeight,
                  child: InteractiveSurface(
                    onTap: () {},
                    shape: _shape(),
                    child: const ColoredBox(
                      key: _visualKey,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ),
            ),
            locale: locale,
          );

          expect(
            tester.getSize(find.byKey(_visualKey)),
            Size(AppSizes.cardCompactWidth, AppSizes.buttonHeight),
          );
        });
      });

      group('semantics', () {
        testWidgets('announce the label, button role and selected state', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            selected: true,
          );

          expect(
            tester.getSemantics(find.byType(InteractiveSurface)),
            containsSemantics(
              label: _label,
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
              isFocusable: true,
              hasSelectedState: true,
              isSelected: true,
            ),
          );
          semantics.dispose();
        });

        testWidgets('drop the button role when button is false', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            button: false,
          );

          expect(
            tester.getSemantics(find.byType(InteractiveSurface)),
            containsSemantics(isButton: false, hasTapAction: true),
          );
          semantics.dispose();
        });
      });

      group('forced states', () {
        testWidgets('forced pressed draws the overlay with no pointer', (
          tester,
        ) async {
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            forced: {WidgetState.pressed},
          );
          expect(_overlay(tester).color, AppStateTokens.pressedOverlayOnLight);
          expect(_ring, findsNothing);
        });

        testWidgets('forced focused draws the ring with no focus', (
          tester,
        ) async {
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            filled: true,
            forced: {WidgetState.focused},
          );
          expect(_focusNode(tester).hasFocus, isFalse);
          expect(_ring, findsOneWidget);
          expect(_overlay(tester).color, isNull);
        });

        testWidgets('a disabled surface ignores forced states', (tester) async {
          await _pumpSurface(
            tester,
            locale: locale,
            forced: {WidgetState.pressed, WidgetState.focused},
          );
          expect(_overlay(tester).color, isNull);
          expect(_ring, findsNothing);
        });

        testWidgets('removing the forced state clears it', (tester) async {
          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            forced: {WidgetState.pressed},
          );
          expect(_overlay(tester).color, isNotNull);

          await _pumpSurface(
            tester,
            locale: locale,
            onTap: () {},
            forced: {},
          );
          expect(_overlay(tester).color, isNull);
        });
      });
    });
  }

  group('ForcedInteractionState', () {
    testWidgets('of() is empty when nothing forces a state', (tester) async {
      late Set<WidgetState> states;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            states = ForcedInteractionState.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(states, isEmpty);
    });

    test('notifies only when the set changes', () {
      ForcedInteractionState forced(Set<WidgetState> states) =>
          ForcedInteractionState(states: states, child: const SizedBox());

      expect(
        forced({WidgetState.pressed}).updateShouldNotify(
          forced({WidgetState.pressed}),
        ),
        isFalse,
      );
      expect(
        forced({WidgetState.pressed}).updateShouldNotify(
          forced({WidgetState.focused}),
        ),
        isTrue,
      );
    });
  });
}
