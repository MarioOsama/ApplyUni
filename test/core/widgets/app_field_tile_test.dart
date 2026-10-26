import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_field_tile.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// The export's default label, and one far longer than any grid cell.
const _short = {
  'en': 'Accounting, banking & finance',
  'ar': 'المحاسبة والمصارف والتمويل',
};
const _long = {
  'en':
      'Accounting, banking, finance, actuarial science, insurance and '
      'international investment management',
  'ar':
      'المحاسبة والمصارف والتمويل والعلوم الاكتوارية والتأمين وإدارة '
      'الاستثمار الدولي',
};

const Key _key = ValueKey('tile');

/// Tolerance for positions measured through text layout.
const _px = 0.01;

String _sample(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

Widget _tile(
  BuildContext context, {
  Map<String, String> samples = _short,
  VoidCallback? onTap,
  bool enabled = true,
}) => AppFieldTile(
  key: _key,
  label: _sample(context, samples),
  icon: AppIcons.landmark,
  onTap: enabled ? onTap ?? () {} : null,
);

Finder _in(Finder matching) =>
    find.descendant(of: find.byKey(_key), matching: matching);

/// The tile's own card. `InteractiveSurface` adds only `ShapeDecoration`s.
Finder _card() => _in(
  find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration! as BoxDecoration).border != null,
  ),
);

Finder _label() => _in(find.byType(Text));

ShapeDecoration _overlay(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    _in(
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground,
      ),
    ),
  );
  return box.decoration as ShapeDecoration;
}

void main() {
  bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

  testWidgets('draws the export: white card, line hairline, r16, padding 14, '
      'blush bubble, gap 10 and the label style, in en and ar', (
    tester,
  ) async {
    await forEachLayout(tester, _tile, (layout) {
      expectNoOverflow(tester);
      final context = tester.element(_card());

      final container = tester.widget<Container>(_card());
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.white);
      expect(
        decoration.border,
        Border.all(color: AppColors.line, width: AppStrokes.hairline),
      );
      expect(decoration.borderRadius, AppRadii.cardBorder);
      expect(
        container.padding,
        EdgeInsetsDirectional.all(AppSpacing.s14),
      );

      final bubble = tester.widget<IconBubble>(_in(find.byType(IconBubble)));
      expect(bubble.icon, AppIcons.landmark);
      expect(bubble.size, AppSizes.fieldTileBubble);
      expect(bubble.iconSize, AppIconSizes.bubble);
      expect(bubble.background, AppColors.blush);
      expect(bubble.iconColor, AppColors.raspberryDeep);
      expect(bubble.borderRadius, AppRadii.bubbleBorder);
      expect(bubble.borderColor, isNull);
      expect(
        tester.getSize(_in(find.byType(IconBubble))),
        Size.square(AppSizes.fieldTileBubble),
      );

      final label = tester.widget<Text>(_label());
      expect(
        label.style,
        context.appText.fieldTileLabel.copyWith(
          color: context.appColors.textPrimary,
        ),
      );

      // Bubble at the start corner, inset by the padding (plus the
      // hairline the Container's border adds inside it); the label below
      // it after the gap, aligned to the same start edge.
      final card = tester.getRect(_card());
      final bubbleRect = tester.getRect(_in(find.byType(IconBubble)));
      final labelRect = tester.getRect(_label());
      final inset = AppSpacing.s14 + AppStrokes.hairline;
      expect(bubbleRect.top - card.top, moreOrLessEquals(inset));
      if (isRtl(layout)) {
        expect(card.right - bubbleRect.right, moreOrLessEquals(inset));
        expect(labelRect.right, moreOrLessEquals(bubbleRect.right));
      } else {
        expect(bubbleRect.left - card.left, moreOrLessEquals(inset));
        expect(labelRect.left, moreOrLessEquals(bubbleRect.left));
      }
      expect(
        labelRect.top - bubbleRect.bottom,
        moreOrLessEquals(AppSpacing.s10),
      );
      expect(
        card.bottom - labelRect.bottom,
        moreOrLessEquals(inset, epsilon: _px),
      );

      // A block element: as wide as the page's content area.
      expect(
        card.width,
        moreOrLessEquals(layout.size.width - 2 * AppSpacing.screenMargin),
      );
    });
  });

  testWidgets('a long label wraps inside a narrow grid cell, no overflow', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => Row(
        children: [
          Expanded(child: _tile(context, samples: _long)),
          SizedBox(width: AppSpacing.s10),
          const Spacer(),
        ],
      ),
      (layout) {
        expectNoOverflow(tester);
        final label = tester.widget<Text>(_label());
        expect(label.maxLines, isNull);
        expect(label.overflow, isNull);
        // More than one line: it wrapped instead of widening the tile.
        final style = tester.widget<Text>(_label()).style!;
        final lineHeight = style.fontSize! * style.height! * layout.textScale;
        expect(
          tester.getSize(_label()).height,
          greaterThan(lineHeight * 1.5),
        );
      },
    );
  });

  testWidgets('hugs its content in an unbounded width without throwing', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _tile(context),
      ),
      (_) {
        expectNoOverflow(tester);
        expect(
          tester.getSize(_card()).width,
          moreOrLessEquals(
            tester.getSize(_label()).width +
                2 * (AppSpacing.s14 + AppStrokes.hairline),
            epsilon: _px,
          ),
        );
      },
    );
  });

  testWidgets('takes taps across at least 48 and calls onTap', (tester) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (context) => _tile(context, onTap: () => taps++),
      (layout) async {
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
        await tester.tap(find.byKey(_key));
      },
    );
    expect(taps, ComponentLayout.all.length);
  });

  testWidgets('reads its label as one item, announced with a tap action and '
      'not as a button', (tester) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(tester, _tile, (layout) {
      expectLocalizedLabel(
        tester,
        find.byKey(_key),
        en: _short['en']!,
        ar: _short['ar']!,
      );
      expect(
        tester.getSemantics(_in(find.byType(InteractiveSurface))),
        containsSemantics(
          label: _sample(tester.element(_card()), _short),
          isButton: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
    });
    semantics.dispose();
  });

  testWidgets('pressed: a navy overlay clipped to the card', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: _tile(context),
      ),
      (layout) {
        final overlay = _overlay(tester);
        expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
        expect(
          overlay.shape,
          RoundedRectangleBorder(borderRadius: AppRadii.cardBorder),
        );
      },
    );
  });

  testWidgets('at rest there is no overlay', (tester) async {
    await pumpComponent(tester, _tile);
    expect(_overlay(tester).color, isNull);
  });

  testWidgets('focused: a navy ring outside the card', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: _tile(context),
      ),
      (layout) {
        final ring = _in(find.byType(PositionedDirectional));
        expect(ring, findsOneWidget);
        final expected = tester
            .getRect(_card())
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
        expect(shape, isA<RoundedRectangleBorder>());
        final side = (shape as RoundedRectangleBorder).side;
        expect(side.width, AppStateTokens.focusRingWidth);
        expect(side.color, AppColors.navy);
      },
    );
  });

  testWidgets('without onTap it is plain content: not dimmed, not '
      'announced disabled, no tap action, still one item', (tester) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        // Forced states must not show on content that can't be pressed.
        states: const {WidgetState.pressed, WidgetState.focused},
        child: _tile(context, enabled: false),
      ),
      (layout) {
        expectNoOverflow(tester);
        expect(_in(find.byType(InteractiveSurface)), findsNothing);
        final dimmed = find.ancestor(
          of: _card(),
          matching: find.byWidgetPredicate(
            (w) => w is Opacity && w.opacity < 1,
          ),
        );
        expect(dimmed, findsNothing);
        expect(_in(find.byType(PositionedDirectional)), findsNothing);
        expect(
          _in(
            find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.position == DecorationPosition.foreground,
            ),
          ),
          findsNothing,
        );
        expectLocalizedLabel(
          tester,
          find.byKey(_key),
          en: _short['en']!,
          ar: _short['ar']!,
        );
        expect(
          tester.getSemantics(_in(find.byType(Semantics)).first),
          containsSemantics(
            label: _sample(tester.element(_card()), _short),
            isButton: false,
            hasEnabledState: false,
            isEnabled: false,
            hasTapAction: false,
            isFocusable: false,
          ),
        );
      },
    );
    semantics.dispose();
  });

  testWidgets('without onTap it keeps the look and size of a tappable tile', (
    tester,
  ) async {
    Future<Size> sizeOf({required bool enabled}) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpComponent(
        tester,
        (context) => _tile(context, enabled: enabled),
      );
      return tester.getSize(_card());
    }

    final plain = await sizeOf(enabled: false);
    final tappable = await sizeOf(enabled: true);
    expect(plain, tappable);
    final decoration =
        tester.widget<Container>(_card()).decoration! as BoxDecoration;
    expect(decoration.color, AppColors.white);
  });
}
