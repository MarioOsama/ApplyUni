import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_card.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _short = {
  'en': 'Entry requirements and intakes',
  'ar': 'شروط القبول ومواعيده',
};

const _long = {
  'en':
      'Entry requirements, English language rules, scholarships, intake '
      'dates and the documents each programme needs, confirmed by your '
      'counsellor within two working days of your request.',
  'ar':
      'شروط القبول وقواعد اللغة الإنجليزية والمنح ومواعيد القبول والمستندات '
      'التي يحتاجها كل برنامج، يؤكدها مستشارك خلال يومي عمل من طلبك.',
};

const _px = 0.01;

const _plainKey = Key('plain');
const _largeKey = Key('large');
const _paddedKey = Key('padded');
const _tappableKey = Key('tappable');

String _sample(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

bool _isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

Finder _in(Key key, Finder matching) =>
    find.descendant(of: find.byKey(key), matching: matching);

/// The card's own box: fill, border and padding.
Finder _box(Key key) => _in(key, find.byType(Container)).first;

BoxDecoration _decoration(WidgetTester tester, Key key) =>
    tester.widget<Container>(_box(key)).decoration! as BoxDecoration;

/// A padding with different start and end, so mirroring shows.
EdgeInsetsGeometry get _customPadding =>
    EdgeInsetsDirectional.only(start: AppSpacing.s4, end: AppSpacing.s24);

Widget _cards(
  BuildContext context,
  Map<String, String> samples, {
  VoidCallback? onTap,
}) {
  final label = _sample(context, samples);
  return SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppCard(key: _plainKey, child: Text(label)),
        AppCard(key: _largeKey, large: true, child: Text(label)),
        AppCard(key: _paddedKey, padding: _customPadding, child: Text(label)),
        AppCard(
          key: _tappableKey,
          onTap: onTap ?? () {},
          child: Text(label),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('white, Line hairline, r16 (r18 when large), cardPadding inside '
      'the border, full width', (tester) async {
    await forEachLayout(tester, (context) => _cards(context, _short), (
      layout,
    ) {
      expectNoOverflow(tester);
      final available = layout.size.width - 2 * AppSpacing.screenMargin;
      for (final key in [_plainKey, _largeKey, _paddedKey, _tappableKey]) {
        final decoration = _decoration(tester, key);
        expect(decoration.color, AppColors.white, reason: '$key');
        expect(
          decoration.border,
          Border.all(color: AppColors.line, width: AppStrokes.hairline),
          reason: '$key',
        );
        expect(
          decoration.borderRadius,
          key == _largeKey ? AppRadii.cardLargeBorder : AppRadii.cardBorder,
          reason: '$key',
        );
        expect(
          tester.getSize(_box(key)).width,
          moreOrLessEquals(available, epsilon: _px),
          reason: '$key',
        );
      }
      for (final key in [_plainKey, _largeKey, _tappableKey]) {
        final box = tester.getRect(_box(key));
        final text = tester.getRect(_in(key, find.byType(Text)));
        final inset = AppStrokes.hairline + AppSpacing.cardPadding;
        expect(text.top - box.top, moreOrLessEquals(inset, epsilon: _px));
        expect(box.bottom - text.bottom, moreOrLessEquals(inset, epsilon: _px));
        final start = _isRtl(layout)
            ? box.right - text.right
            : text.left - box.left;
        expect(start, moreOrLessEquals(inset, epsilon: _px), reason: '$key');
      }
    });
  });

  testWidgets('a custom padding replaces the default and mirrors in ar', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _cards(context, _short), (
      layout,
    ) {
      final box = tester.getRect(_box(_paddedKey));
      final text = tester.getRect(_in(_paddedKey, find.byType(Text)));
      expect(
        tester.widget<Container>(_box(_paddedKey)).padding,
        _customPadding,
      );
      expect(
        text.top - box.top,
        moreOrLessEquals(AppStrokes.hairline, epsilon: _px),
      );
      final start = _isRtl(layout)
          ? box.right - text.right
          : text.left - box.left;
      expect(
        start,
        moreOrLessEquals(AppStrokes.hairline + AppSpacing.s4, epsilon: _px),
      );
    });
  });

  testWidgets('long content wraps inside the card without overflow', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _cards(context, _long), (
      layout,
    ) {
      expectNoOverflow(tester);
      final available = layout.size.width - 2 * AppSpacing.screenMargin;
      expect(
        tester.getSize(_box(_plainKey)).width,
        moreOrLessEquals(available, epsilon: _px),
      );
    });
  });

  testWidgets('hugs its content in an unbounded width without throwing', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: AppCard(key: _plainKey, child: Text(_sample(context, _short))),
      ),
      (_) {
        expectNoOverflow(tester);
        final text = tester.getSize(_in(_plainKey, find.byType(Text)));
        expect(
          tester.getSize(_box(_plainKey)).width,
          moreOrLessEquals(
            text.width + 2 * (AppStrokes.hairline + AppSpacing.cardPadding),
            epsilon: _px,
          ),
        );
      },
    );
  });

  testWidgets('without onTap: plain content, not dimmed, no tap action and '
      'no enabled state', (tester) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) =>
          AppCard(key: _plainKey, child: Text(_sample(context, _short))),
      (_) {
        expect(_in(_plainKey, find.byType(InteractiveSurface)), findsNothing);
        expect(_in(_plainKey, find.byType(Opacity)), findsNothing);
        expect(
          tester.getSemantics(_in(_plainKey, find.byType(Text))),
          containsSemantics(
            hasTapAction: false,
            hasEnabledState: false,
            isButton: false,
          ),
        );
      },
    );
    handle.dispose();
  });

  testWidgets('with onTap: taps call it, hit area at least 48, read as one '
      'enabled item that is not a button', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await forEachLayout(
      tester,
      (context) => AppCard(
        key: _tappableKey,
        onTap: () => taps++,
        child: Text(_sample(context, _short)),
      ),
      (_) async {
        expectMinTapTarget(tester, find.byKey(_tappableKey));
        expectLocalizedLabel(
          tester,
          find.byKey(_tappableKey),
          en: _short['en']!,
          ar: _short['ar']!,
        );
        final surface = _in(_tappableKey, find.byType(InteractiveSurface));
        expect(
          tester.getSemantics(surface),
          containsSemantics(
            isButton: false,
            hasTapAction: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        expect(
          tester
              .widget<Opacity>(
                find
                    .descendant(of: surface, matching: find.byType(Opacity))
                    .first,
              )
              .opacity,
          1,
        );
        await tester.tap(find.byKey(_tappableKey));
        await tester.pump();
      },
    );
    expect(taps, ComponentLayout.all.length);
    handle.dispose();
  });

  testWidgets('pressed: the light navy overlay, clipped to the card corners; '
      'none on a card without onTap', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppCard(
              key: _tappableKey,
              onTap: () {},
              child: Text(_sample(context, _short)),
            ),
            AppCard(
              key: _largeKey,
              large: true,
              onTap: () {},
              child: Text(_sample(context, _short)),
            ),
            AppCard(key: _plainKey, child: Text(_sample(context, _short))),
          ],
        ),
      ),
      (_) {
        Finder overlay(Key key) => _in(
          key,
          find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.position == DecorationPosition.foreground &&
                w.decoration is ShapeDecoration,
          ),
        );
        for (final (key, radius) in [
          (_tappableKey, AppRadii.cardBorder),
          (_largeKey, AppRadii.cardLargeBorder),
        ]) {
          final decoration =
              tester.widget<DecoratedBox>(overlay(key)).decoration
                  as ShapeDecoration;
          expect(decoration.color, AppStateTokens.pressedOverlayOnLight);
          expect(
            decoration.shape,
            RoundedRectangleBorder(borderRadius: radius),
          );
          expect(
            tester.getRect(overlay(key)),
            tester.getRect(_box(key)),
            reason: 'over the whole card',
          );
        }
        expect(overlay(_plainKey), findsNothing);
      },
    );
  });

  testWidgets('focus: a navy focusRingWidth ring, focusRingGap outside the '
      'card', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: AppCard(
          key: _tappableKey,
          onTap: () {},
          child: Text(
            _sample(context, _short),
            style: context.appText.rowTitle,
          ),
        ),
      ),
      (_) {
        final ring = _in(_tappableKey, find.byType(PositionedDirectional));
        expect(ring, findsOneWidget);
        expect(
          tester.getRect(ring),
          rectMoreOrLessEquals(
            tester
                .getRect(_box(_tappableKey))
                .inflate(AppStateTokens.focusRingGap),
            epsilon: _px,
          ),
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
        final side = (shape as RoundedRectangleBorder).side;
        expect(side.color, AppColors.navy);
        expect(side.width, AppStateTokens.focusRingWidth);
        // Nothing between the card and the page clips the ring.
        expect(
          find.ancestor(of: ring, matching: find.byType(ClipRRect)),
          findsNothing,
        );
      },
    );
  });
}
