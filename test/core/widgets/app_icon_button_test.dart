import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/app_icon_button.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

enum _Variant { outlined, floating }

const _outlinedKey = Key('outlined');
const _floatingKey = Key('floating');

Key _keyOf(_Variant variant) => switch (variant) {
  _Variant.outlined => _outlinedKey,
  _Variant.floating => _floatingKey,
};

/// Builds one button of [variant], labelled from the active language.
Widget _button(
  BuildContext context,
  _Variant variant, {
  IconData icon = AppIcons.heart,
  VoidCallback? onPressed,
  bool? selected,
}) {
  final label = context.l10n.actionSave;
  return switch (variant) {
    _Variant.outlined => AppIconButton.outlined(
      key: _outlinedKey,
      icon: icon,
      semanticLabel: label,
      onPressed: onPressed,
      selected: selected,
    ),
    _Variant.floating => AppIconButton.floating(
      key: _floatingKey,
      icon: icon,
      semanticLabel: label,
      onPressed: onPressed,
      selected: selected,
    ),
  };
}

/// Both variants, enabled, side by side. The floating one sits on navy, as
/// on a photo.
Widget _both(BuildContext context, {IconData icon = AppIcons.heart}) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    _button(context, _Variant.outlined, icon: icon, onPressed: () {}),
    ColoredBox(
      color: AppColors.navy,
      child: _button(context, _Variant.floating, icon: icon, onPressed: () {}),
    ),
  ],
);

double _visualSize(_Variant variant) => switch (variant) {
  _Variant.outlined => AppSizes.iconButton,
  _Variant.floating => AppSizes.floatingButton,
};

Finder _visual(_Variant variant) => find.descendant(
  of: find.byKey(_keyOf(variant)),
  matching: find.byWidgetPredicate(
    (w) => w is DecoratedBox && w.decoration is BoxDecoration,
  ),
);

BoxDecoration _decoration(WidgetTester tester, _Variant variant) =>
    tester.widget<DecoratedBox>(_visual(variant)).decoration as BoxDecoration;

Finder _icon(_Variant variant) => find.descendant(
  of: find.byKey(_keyOf(variant)),
  matching: find.byType(Icon),
);

Finder _surface(_Variant variant) => find.descendant(
  of: find.byKey(_keyOf(variant)),
  matching: find.byType(InteractiveSurface),
);

/// The pressed overlay `InteractiveSurface` paints over the visual.
ShapeDecoration _overlay(WidgetTester tester, _Variant variant) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.byKey(_keyOf(variant)),
      matching: find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground,
      ),
    ),
  );
  return box.decoration as ShapeDecoration;
}

void main() {
  testWidgets('outlined: a 56 circle with a navy outline and a 22 navy '
      'glyph; floating: a 44 white circle, no border', (tester) async {
    await forEachLayout(tester, _both, (layout) {
      expectNoOverflow(tester);
      for (final variant in _Variant.values) {
        final reason = '$variant';
        expect(
          tester.getSize(_visual(variant)),
          Size.square(_visualSize(variant)),
          reason: reason,
        );
        final decoration = _decoration(tester, variant);
        expect(decoration.shape, BoxShape.circle, reason: reason);

        final icon = tester.widget<Icon>(_icon(variant));
        expect(icon.size, AppIconSizes.rowLarge, reason: reason);
        expect(icon.color, AppColors.navy, reason: reason);
        // The glyph sits in the middle of the circle.
        expect(
          tester.getCenter(_icon(variant)),
          offsetMoreOrLessEquals(tester.getCenter(_visual(variant))),
          reason: reason,
        );
      }

      final outlined = _decoration(tester, _Variant.outlined);
      expect(outlined.color, isNull);
      expect(
        outlined.border,
        Border.all(color: AppColors.navy, width: AppStrokes.outline),
      );

      final floating = _decoration(tester, _Variant.floating);
      expect(floating.color, AppColors.white);
      expect(floating.border, isNull);
      expect(floating.boxShadow, isNull);

      // The surface treats both as light controls (the overlay is not the
      // white one used on navy).
      for (final variant in _Variant.values) {
        expect(
          tester.widget<InteractiveSurface>(_surface(variant)).filled,
          isFalse,
        );
      }
    });
  });

  testWidgets('floating takes an iconSize; the circle keeps its size', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => ColoredBox(
        color: AppColors.navy,
        child: AppIconButton.floating(
          key: _floatingKey,
          icon: AppIcons.share,
          semanticLabel: context.l10n.actionShare,
          onPressed: () {},
          iconSize: AppIconSizes.row,
        ),
      ),
      (layout) {
        expectNoOverflow(tester);
        expect(
          tester.widget<Icon>(_icon(_Variant.floating)).size,
          AppIconSizes.row,
        );
        expect(
          tester.getSize(_visual(_Variant.floating)),
          Size.square(AppSizes.floatingButton),
        );
      },
    );
  });

  testWidgets('without an iconSize both variants draw rowLarge', (
    tester,
  ) async {
    await pumpComponent(tester, _both);
    for (final variant in _Variant.values) {
      expect(
        tester.widget<AppIconButton>(find.byKey(_keyOf(variant))).iconSize,
        isNull,
      );
      expect(tester.widget<Icon>(_icon(variant)).size, AppIconSizes.rowLarge);
    }
  });

  testWidgets('hit area is at least 48 while the visual keeps its own size', (
    tester,
  ) async {
    await forEachLayout(tester, _both, (layout) {
      for (final variant in _Variant.values) {
        expectMinTapTarget(tester, find.byKey(_keyOf(variant)));
        final visual = _visualSize(variant);
        // Sizes scale with the screen, so the floor wins only where the
        // visual is smaller than 48.
        final hit = math.max(AppSizes.minTapTarget, visual);
        expect(
          tester.getSize(find.byKey(_keyOf(variant))),
          Size.square(hit),
          reason: '$variant',
        );
        expect(
          tester.getSize(_visual(variant)),
          Size.square(visual),
          reason: '$variant',
        );
      }
      // On the design frame and the small phone the floating circle is
      // drawn under 48, yet still takes taps across 48 (FR-041).
      if (layout.size != ComponentLayout.largeSize) {
        expect(AppSizes.floatingButton, lessThan(AppSizes.minTapTarget));
      }
    });
  });

  testWidgets('taps across the whole hit area call onPressed', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (context) => _button(context, _Variant.floating, onPressed: () => taps++),
    );
    final hit = tester.getRect(find.byKey(_floatingKey));
    final visual = tester.getRect(_visual(_Variant.floating));
    final corner = hit.topLeft + const Offset(1, 1);
    // A corner of the hit area lies outside the round visual.
    expect(visual.contains(corner), isFalse);
    await tester.tapAt(corner);
    await tester.tap(find.byKey(_floatingKey));
    expect(taps, 2);
  });

  testWidgets('announces the localized label as an enabled button', (
    tester,
  ) async {
    await forEachLayout(tester, _both, (layout) {
      for (final variant in _Variant.values) {
        final button = find.byKey(_keyOf(variant));
        expectLocalizedLabel(
          tester,
          button,
          en: AppLocalizationsEn().actionSave,
          ar: AppLocalizationsAr().actionSave,
        );
        expect(
          tester.getSemantics(_surface(variant)),
          containsSemantics(
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
          reason: '$variant',
        );
      }
    });
  });

  testWidgets('disabled without onPressed: dimmed and announced disabled', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final variant in _Variant.values) _button(context, variant),
        ],
      ),
      (layout) {
        for (final variant in _Variant.values) {
          final opacity = tester.widget<Opacity>(
            find.descendant(
              of: find.byKey(_keyOf(variant)),
              matching: find.byType(Opacity),
            ),
          );
          expect(opacity.opacity, AppStateTokens.disabledOpacity);
          expect(
            tester.getSemantics(_surface(variant)),
            containsSemantics(
              isButton: true,
              hasEnabledState: true,
              isEnabled: false,
              hasTapAction: false,
            ),
            reason: '$variant',
          );
        }
      },
    );
  });

  testWidgets('pressed draws the light overlay on the circle', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: _both(context),
      ),
      (layout) {
        for (final variant in _Variant.values) {
          final overlay = _overlay(tester, variant);
          expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
          expect(overlay.shape, const CircleBorder());
        }
      },
    );
  });

  testWidgets('at rest there is no overlay', (tester) async {
    await pumpComponent(tester, _both);
    for (final variant in _Variant.values) {
      expect(_overlay(tester, variant).color, isNull);
    }
  });

  testWidgets('focused draws a circular navy ring outside the visual', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: _both(context),
      ),
      (layout) {
        for (final variant in _Variant.values) {
          final ring = find.descendant(
            of: find.byKey(_keyOf(variant)),
            matching: find.byType(PositionedDirectional),
          );
          expect(ring, findsOneWidget);
          final expected = tester
              .getRect(_visual(variant))
              .inflate(AppStateTokens.focusRingGap);
          final actual = tester.getRect(ring);
          expect(actual.topLeft, offsetMoreOrLessEquals(expected.topLeft));
          expect(
            actual.bottomRight,
            offsetMoreOrLessEquals(expected.bottomRight),
          );
          final shape =
              (tester
                          .widget<DecoratedBox>(
                            find.descendant(
                              of: ring,
                              matching: find.byType(DecoratedBox),
                            ),
                          )
                          .decoration
                      as ShapeDecoration)
                  .shape;
          expect(shape, isA<CircleBorder>());
          final side = (shape as CircleBorder).side;
          expect(side.width, AppStateTokens.focusRingWidth);
          expect(side.color, AppColors.navy);
        }
      },
    );
  });

  testWidgets('a directional icon mirrors in Arabic; others do not', (
    tester,
  ) async {
    Finder mirror(_Variant variant) => find.descendant(
      of: _icon(variant),
      matching: find.byType(Transform),
    );

    await forEachLayout(
      tester,
      (context) => _both(context, icon: AppIcons.chevronLeft),
      (layout) {
        final rtl = layout.locale.languageCode == 'ar';
        for (final variant in _Variant.values) {
          expect(
            mirror(variant),
            rtl ? findsOneWidget : findsNothing,
            reason: '$variant',
          );
        }
      },
    );

    await forEachLayout(tester, _both, (layout) {
      for (final variant in _Variant.values) {
        expect(mirror(variant), findsNothing, reason: '$variant');
      }
    });
  });

  group('selected (spec 006, F.7 and C.4)', () {
    // Both variants as toggles, side by side on navy-free ground.
    Widget toggles(BuildContext context, {required bool selected}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(
          context,
          _Variant.outlined,
          onPressed: () {},
          selected: selected,
        ),
        _button(
          context,
          _Variant.floating,
          onPressed: () {},
          selected: selected,
        ),
      ],
    );

    testWidgets('on: outlined is raspberry on blush, floating is white on '
        'navy; the circles keep their sizes', (tester) async {
      await forEachLayout(
        tester,
        (context) => toggles(context, selected: true),
        (layout) {
          expectNoOverflow(tester);
          final outlined = _decoration(tester, _Variant.outlined);
          expect(outlined.color, AppColors.blush);
          expect(
            outlined.border,
            Border.all(color: AppColors.raspberry, width: AppStrokes.outline),
          );
          expect(
            tester.widget<Icon>(_icon(_Variant.outlined)).color,
            AppColors.raspberry,
          );

          final floating = _decoration(tester, _Variant.floating);
          expect(floating.color, AppColors.navy);
          expect(floating.border, isNull);
          expect(
            tester.widget<Icon>(_icon(_Variant.floating)).color,
            AppColors.white,
          );

          for (final variant in _Variant.values) {
            expect(
              tester.getSize(_visual(variant)),
              Size.square(_visualSize(variant)),
              reason: '$variant',
            );
          }
        },
      );
    });

    testWidgets('off looks like a plain button', (tester) async {
      await pumpComponent(
        tester,
        (context) => toggles(context, selected: false),
      );
      final outlined = _decoration(tester, _Variant.outlined);
      expect(outlined.color, isNull);
      expect(
        outlined.border,
        Border.all(color: AppColors.navy, width: AppStrokes.outline),
      );
      expect(_decoration(tester, _Variant.floating).color, AppColors.white);
      for (final variant in _Variant.values) {
        expect(
          tester.widget<Icon>(_icon(variant)).color,
          AppColors.navy,
          reason: '$variant',
        );
      }
    });

    testWidgets('screen readers hear the selected state; a plain button has '
        'none', (tester) async {
      final handle = tester.ensureSemantics();
      for (final selected in [true, false]) {
        await pumpComponent(
          tester,
          (context) => toggles(context, selected: selected),
        );
        for (final variant in _Variant.values) {
          expect(
            tester.getSemantics(_surface(variant)),
            containsSemantics(
              isButton: true,
              hasSelectedState: true,
              isSelected: selected,
              hasTapAction: true,
            ),
            reason: '$variant selected: $selected',
          );
        }
      }
      await pumpComponent(tester, _both);
      for (final variant in _Variant.values) {
        expect(
          tester.getSemantics(_surface(variant)),
          containsSemantics(hasSelectedState: false),
          reason: '$variant',
        );
      }
      handle.dispose();
    });
  });
}
