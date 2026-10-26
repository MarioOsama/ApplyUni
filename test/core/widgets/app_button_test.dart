import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

enum _V { primary, navy, outline, text }

/// A label that fits on one line in every layout.
const _short = {'en': 'Apply', 'ar': 'قدّم'};

/// A label far longer than any phone, to force wrapping.
const _long = {
  'en':
      'Apply for this programme now and upload the documents you have '
      'ready, the rest can follow later',
  'ar':
      'قدّم على هذا البرنامج الآن وارفع المستندات الجاهزة لديك، ويمكن إرسال '
      'الباقي لاحقاً',
};

const _semantic = {
  'en': 'Apply to Istanbul University',
  'ar': 'قدّم إلى جامعة إسطنبول',
};

String _sample(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

/// Geometry tolerance: text layout runs in single precision, so positions
/// derived from a paragraph differ from double maths in the 6th digit.
Matcher _close(double value) => moreOrLessEquals(value, epsilon: 0.01);

bool _isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

Key _keyOf(_V v, [String suffix = '']) => ValueKey('$v$suffix');

AppButton _button(
  _V v, {
  required String label,
  Key? key,
  VoidCallback? onPressed,
  IconData? icon,
  bool isLoading = false,
  bool expand = true,
  String? semanticLabel,
}) {
  return switch (v) {
    _V.primary => AppButton.primary(
      key: key,
      label: label,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      expand: expand,
      semanticLabel: semanticLabel,
    ),
    _V.navy => AppButton.navy(
      key: key,
      label: label,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      expand: expand,
      semanticLabel: semanticLabel,
    ),
    _V.outline => AppButton.outline(
      key: key,
      label: label,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      expand: expand,
      semanticLabel: semanticLabel,
    ),
    _V.text => AppButton.text(
      key: key,
      label: label,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      expand: expand,
      semanticLabel: semanticLabel,
    ),
  };
}

/// The tokens each variant must draw, read from the live theme.
typedef _Expected = ({
  TextStyle style,
  Color foreground,
  double minHeight,
  double paddingX,
  double iconSize,
  double gap,
  bool filled,
});

_Expected _expected(BuildContext context, _V v) {
  final text = context.appText;
  return switch (v) {
    _V.primary || _V.navy => (
      style: text.button.copyWith(color: AppColors.white),
      foreground: AppColors.white,
      minHeight: AppSizes.buttonHeight,
      paddingX: AppSpacing.s24,
      iconSize: AppIconSizes.row,
      gap: AppSpacing.s8,
      filled: true,
    ),
    _V.outline => (
      style: text.buttonSecondary.copyWith(color: AppColors.navy),
      foreground: AppColors.navy,
      minHeight: AppSizes.buttonSecondaryHeight,
      // C:Button's 22 padding sits inside the 1.5 border (border-box).
      paddingX: AppSpacing.s22 + AppStrokes.outline,
      iconSize: AppIconSizes.row,
      gap: AppSpacing.s8,
      filled: false,
    ),
    _V.text => (
      style: text.buttonText.copyWith(color: AppColors.navy),
      foreground: AppColors.navy,
      minHeight: AppSizes.floatingButton,
      paddingX: 0,
      iconSize: AppIconSizes.inline,
      gap: AppSpacing.s6,
      filled: false,
    ),
  };
}

Finder _in(Key key, Finder matching) =>
    find.descendant(of: find.byKey(key), matching: matching);

/// The button's own fill and border (not the overlay or focus ring).
Finder _visual(Key key) => _in(
  key,
  find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.position == DecorationPosition.background &&
        w.decoration is ShapeDecoration &&
        w.child is Padding,
  ),
);

ShapeDecoration _decoration(WidgetTester tester, Key key) =>
    tester.widget<DecoratedBox>(_visual(key)).decoration as ShapeDecoration;

/// The pressed overlay [InteractiveSurface] draws over the button.
ShapeDecoration _overlay(WidgetTester tester, Key key) =>
    tester
            .widget<DecoratedBox>(
              _in(
                key,
                find.byWidgetPredicate(
                  (w) =>
                      w is DecoratedBox &&
                      w.position == DecorationPosition.foreground,
                ),
              ),
            )
            .decoration
        as ShapeDecoration;

Finder _label(Key key) => _in(key, find.byType(Text));

Widget _column(List<Widget> children) =>
    Column(mainAxisSize: MainAxisSize.min, children: children);

void main() {
  testWidgets('every variant draws its fill, border, style, height, padding '
      'and icon, in en and ar', (tester) async {
    await forEachLayout(
      tester,
      (context) => _column([
        for (final v in _V.values)
          _button(
            v,
            key: _keyOf(v),
            label: _sample(context, _short),
            icon: AppIcons.heart,
            onPressed: () {},
            expand: false,
          ),
      ]),
      (layout) {
        expectNoOverflow(tester);
        for (final v in _V.values) {
          final key = _keyOf(v);
          final expected = _expected(tester.element(find.byKey(key)), v);

          final decoration = _decoration(tester, key);
          expect(decoration.shape, isA<StadiumBorder>(), reason: '$v');
          final side = (decoration.shape as StadiumBorder).side;
          switch (v) {
            case _V.primary:
              expect(decoration.gradient, AppGradients.primary);
              expect(decoration.color, isNull);
              expect(side, BorderSide.none);
            case _V.navy:
              expect(decoration.color, AppColors.navy);
              expect(decoration.gradient, isNull);
              expect(side, BorderSide.none);
            case _V.outline:
              expect(decoration.color, isNull);
              expect(decoration.gradient, isNull);
              expect(side.color, AppColors.navy);
              expect(side.width, AppStrokes.outline);
            case _V.text:
              expect(decoration.color, isNull);
              expect(decoration.gradient, isNull);
              expect(side, BorderSide.none);
          }

          expect(tester.widget<Text>(_label(key)).style, expected.style);

          // The design height is a floor that large text can grow.
          final visualRect = tester.getRect(_visual(key));
          expect(
            visualRect.height,
            greaterThanOrEqualTo(expected.minHeight - precisionErrorTolerance),
            reason: '$v',
          );
          if (layout.textScale == 1) {
            expect(
              visualRect.height,
              _close(expected.minHeight),
              reason: '$v',
            );
          }

          // Content width hugs the icon and label: the icon sits the
          // padding in from the start edge, the label the padding in from
          // the end edge, and the gap separates them. Start and end swap
          // sides in Arabic.
          final rtl = _isRtl(layout);
          final labelRect = tester.getRect(_label(key));
          final iconRect = tester.getRect(_in(key, find.byType(Icon)));
          final startInset = rtl
              ? visualRect.right - iconRect.right
              : iconRect.left - visualRect.left;
          final endInset = rtl
              ? labelRect.left - visualRect.left
              : visualRect.right - labelRect.right;
          final gap = rtl
              ? iconRect.left - labelRect.right
              : labelRect.left - iconRect.right;
          expect(startInset, _close(expected.paddingX), reason: '$v start');
          expect(endInset, _close(expected.paddingX), reason: '$v end');
          expect(gap, _close(expected.gap), reason: '$v gap');

          // The icon keeps its token size at every text scale (getRect
          // includes any transform, unlike Icon.size).
          final icon = tester.widget<Icon>(_in(key, find.byType(Icon)));
          expect(icon.size, expected.iconSize, reason: '$v');
          expect(icon.color, expected.foreground, reason: '$v');
          expect(iconRect.width, _close(expected.iconSize), reason: '$v');
          expect(iconRect.height, _close(expected.iconSize), reason: '$v');
        }
      },
    );
  });

  testWidgets('the primary gradient begins top-start: top-left in en, '
      'top-right in ar', (tester) async {
    await forEachLayout(
      tester,
      (context) => _button(
        _V.primary,
        key: _keyOf(_V.primary),
        label: _sample(context, _short),
        onPressed: () {},
      ),
      (layout) {
        final box = _visual(_keyOf(_V.primary));
        final gradient =
            _decoration(tester, _keyOf(_V.primary)).gradient! as LinearGradient;
        // The decoration resolves the directional alignment with the
        // ambient direction when it paints.
        final direction = Directionality.of(tester.element(box));
        expect(
          direction,
          _isRtl(layout) ? TextDirection.rtl : TextDirection.ltr,
        );
        expect(
          gradient.begin.resolve(direction),
          _isRtl(layout) ? Alignment.topRight : Alignment.topLeft,
        );
        expect(
          gradient.end.resolve(direction),
          _isRtl(layout) ? Alignment.bottomLeft : Alignment.bottomRight,
        );
      },
    );
  });

  testWidgets('expand fills the available width; expand: false hugs the '
      'content', (tester) async {
    await forEachLayout(
      tester,
      (context) => _column([
        for (final v in _V.values) ...[
          _button(
            v,
            key: _keyOf(v, 'full'),
            label: _sample(context, _short),
            onPressed: () {},
          ),
          _button(
            v,
            key: _keyOf(v, 'hug'),
            label: _sample(context, _short),
            onPressed: () {},
            expand: false,
          ),
        ],
      ]),
      (layout) {
        final available = layout.size.width - 2 * AppSpacing.screenMargin;
        for (final v in _V.values) {
          expect(
            tester.getSize(_visual(_keyOf(v, 'full'))).width,
            _close(available),
            reason: '$v',
          );
          expect(
            tester.getSize(_visual(_keyOf(v, 'hug'))).width,
            lessThan(available / 2),
            reason: '$v',
          );
        }
      },
    );
  });

  testWidgets('a content-width button inside a Row (unbounded width) lays '
      'out', (tester) async {
    await forEachLayout(
      tester,
      (context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final v in [_V.outline, _V.text])
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _short),
              icon: AppIcons.refreshCw,
              onPressed: () {},
              expand: false,
            ),
        ],
      ),
      (_) {
        expectNoOverflow(tester);
        expect(find.byType(AppButton), findsNWidgets(2));
      },
    );
  });

  group('loading', () {
    for (final expand in [true, false]) {
      testWidgets('keeps the idle size, shows the spinner in the label '
          'colour and hides the label (expand: $expand)', (tester) async {
        await forEachLayout(
          tester,
          (context) => _column([
            for (final v in _V.values) ...[
              _button(
                v,
                key: _keyOf(v, 'idle'),
                label: _sample(context, _short),
                icon: AppIcons.heart,
                onPressed: () {},
                expand: expand,
              ),
              _button(
                v,
                key: _keyOf(v, 'loading'),
                label: _sample(context, _short),
                icon: AppIcons.heart,
                onPressed: () {},
                isLoading: true,
                expand: expand,
              ),
            ],
          ]),
          (layout) {
            expectNoOverflow(tester);
            for (final v in _V.values) {
              final idle = _keyOf(v, 'idle');
              final loading = _keyOf(v, 'loading');
              final expected = _expected(tester.element(find.byKey(idle)), v);

              expect(
                tester.getSize(find.byKey(loading)),
                tester.getSize(find.byKey(idle)),
                reason: '$v',
              );
              expect(
                tester.getSize(_visual(loading)),
                tester.getSize(_visual(idle)),
                reason: '$v',
              );

              expect(
                _in(idle, find.byType(CircularProgressIndicator)),
                findsNothing,
              );
              final spinnerFinder = _in(
                loading,
                find.byType(CircularProgressIndicator),
              );
              final spinner = tester.widget<CircularProgressIndicator>(
                spinnerFinder,
              );
              expect(spinner.color, expected.foreground, reason: '$v');
              expect(spinner.strokeWidth, AppStateTokens.loadingStroke);
              expect(
                tester.getSize(spinnerFinder),
                Size.square(AppStateTokens.loadingIndicatorSize),
              );

              // The label and icon are laid out (that keeps the size) but
              // not shown.
              final visibility = tester.widget<Visibility>(
                _in(loading, find.byType(Visibility)),
              );
              expect(visibility.visible, isFalse);
              expect(visibility.maintainSize, isTrue);

              // Loading is not disabled: no dimming.
              expect(
                tester
                    .widget<Opacity>(
                      _in(
                        loading,
                        find.descendant(
                          of: find.byType(InteractiveSurface),
                          matching: find.byType(Opacity),
                        ),
                      ).first,
                    )
                    .opacity,
                1,
              );
            }
          },
          animated: true,
        );
      });
    }

    testWidgets('ignores taps and announces "Loading" with no tap action', (
      tester,
    ) async {
      final taps = <_V>[];
      await forEachLayout(
        tester,
        (context) => _column([
          for (final v in _V.values)
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _short),
              onPressed: () => taps.add(v),
              isLoading: true,
            ),
        ]),
        (layout) async {
          for (final v in _V.values) {
            final key = _keyOf(v);
            await tester.tap(find.byKey(key), warnIfMissed: false);
            await tester.pump();
            expectLocalizedLabel(
              tester,
              find.byKey(key),
              en: AppLocalizationsEn().loadingLabel,
              ar: AppLocalizationsAr().loadingLabel,
            );
            // IgnorePointer blocks the semantic tap too, and screen readers
            // hear a disabled button although nothing is dimmed.
            expect(
              tester.getSemantics(_in(key, find.byType(InteractiveSurface))),
              containsSemantics(
                isButton: true,
                hasEnabledState: true,
                isEnabled: false,
                hasTapAction: false,
              ),
            );
          }
          expect(taps, isEmpty);
        },
        animated: true,
      );
    });

    testWidgets('takes no keyboard focus, so Enter does nothing', (
      tester,
    ) async {
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      var taps = 0;
      await pumpComponent(
        tester,
        (_) => AppButton.primary(
          key: const Key('b'),
          label: 'Apply',
          onPressed: () => taps++,
          isLoading: true,
        ),
        animated: true,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, 0);
      expect(
        _in(const Key('b'), find.byType(PositionedDirectional)),
        findsNothing,
      );
    });

    testWidgets('the same button taps again once loading ends', (
      tester,
    ) async {
      var taps = 0;
      var loading = true;
      await pumpComponent(
        tester,
        (_) => StatefulBuilder(
          builder: (context, setState) => _column([
            AppButton.primary(
              key: const Key('b'),
              label: 'Apply',
              onPressed: () => taps++,
              isLoading: loading,
            ),
            TextButton(
              onPressed: () => setState(() => loading = false),
              child: const Text('done'),
            ),
          ]),
        ),
        animated: true,
      );
      await tester.tap(find.byKey(const Key('b')), warnIfMissed: false);
      expect(taps, 0);
      await tester.tap(find.text('done'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('b')));
      expect(taps, 1);
    });
  });

  testWidgets('tapping an enabled button calls onPressed', (tester) async {
    final taps = <_V>[];
    await pumpComponent(
      tester,
      (_) => _column([
        for (final v in _V.values)
          _button(
            v,
            key: _keyOf(v),
            label: 'Apply',
            onPressed: () => taps.add(v),
          ),
      ]),
    );
    for (final v in _V.values) {
      await tester.tap(find.byKey(_keyOf(v)));
    }
    expect(taps, _V.values);
  });

  testWidgets('disabled (no onPressed): disabledOpacity, announced disabled, '
      'taps do nothing', (tester) async {
    await forEachLayout(
      tester,
      (context) => _column([
        for (final v in _V.values)
          _button(v, key: _keyOf(v), label: _sample(context, _short)),
      ]),
      (_) {
        for (final v in _V.values) {
          final surface = _in(_keyOf(v), find.byType(InteractiveSurface));
          expect(
            tester
                .widget<Opacity>(
                  find
                      .descendant(of: surface, matching: find.byType(Opacity))
                      .first,
                )
                .opacity,
            AppStateTokens.disabledOpacity,
            reason: '$v',
          );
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
      },
    );
  });

  testWidgets('pressed: white overlay on primary and navy, navy overlay on '
      'outline and text', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: _column([
          for (final v in _V.values)
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _short),
              onPressed: () {},
            ),
        ]),
      ),
      (_) {
        for (final v in _V.values) {
          final overlay = _overlay(tester, _keyOf(v));
          expect(
            overlay.color,
            v == _V.primary || v == _V.navy
                ? AppStateTokens.pressedOverlayOnFilled
                : AppStateTokens.pressedOverlayOnLight,
            reason: '$v',
          );
          // Clipped to the pill, like the button.
          expect(overlay.shape, AppRadii.pillShape, reason: '$v');
        }
      },
    );
  });

  testWidgets('focus: a navy ring of focusRingWidth, focusRingGap outside '
      'the pill', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: _column([
          for (final v in _V.values)
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _short),
              onPressed: () {},
              expand: false,
            ),
        ]),
      ),
      (_) {
        for (final v in _V.values) {
          final ring = _in(_keyOf(v), find.byType(PositionedDirectional));
          expect(ring, findsOneWidget, reason: '$v');
          expect(
            tester.getRect(ring),
            rectMoreOrLessEquals(
              tester
                  .getRect(_visual(_keyOf(v)))
                  .inflate(AppStateTokens.focusRingGap),
              epsilon: 0.01,
            ),
            reason: '$v',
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
          expect(shape, isA<StadiumBorder>());
          final side = (shape as StadiumBorder).side;
          expect(side.width, AppStateTokens.focusRingWidth);
          expect(side.color, AppColors.navy);
        }
      },
    );
  });

  for (final expand in [true, false]) {
    testWidgets('long labels with an icon wrap without overflow '
        '(expand: $expand)', (tester) async {
      await forEachLayout(
        tester,
        (context) => _column([
          for (final v in _V.values)
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _long),
              icon: AppIcons.upload,
              onPressed: () {},
              expand: expand,
            ),
        ]),
        (layout) {
          expectNoOverflow(tester);
          final available = layout.size.width - 2 * AppSpacing.screenMargin;
          for (final v in _V.values) {
            // The label wraps inside the button instead of widening it.
            expect(
              tester.getSize(find.byKey(_keyOf(v))).width,
              lessThanOrEqualTo(available + precisionErrorTolerance),
            );
            final expected = _expected(
              tester.element(find.byKey(_keyOf(v))),
              v,
            );
            expect(
              tester.getSize(_label(_keyOf(v))).height,
              greaterThan(expected.style.fontSize! * 2),
              reason: '$v wraps onto several lines',
            );
          }
        },
      );
    });
  }

  testWidgets('every variant has a hit area of at least 48, and the text '
      'button keeps its 44 visual', (tester) async {
    await forEachLayout(
      tester,
      (context) => _column([
        for (final v in _V.values)
          _button(
            v,
            key: _keyOf(v),
            label: 'OK',
            onPressed: () {},
            expand: false,
          ),
      ]),
      (layout) {
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
        if (layout.textScale == 1) {
          expect(
            tester.getSize(_visual(_keyOf(_V.text))).height,
            _close(AppSizes.floatingButton),
          );
          expect(
            tester
                .getSize(_in(_keyOf(_V.text), find.byType(InteractiveSurface)))
                .height,
            AppSizes.minTapTarget,
          );
        }
      },
    );
  });

  group('semantics', () {
    testWidgets('announce the visible label as a button', (tester) async {
      await forEachLayout(
        tester,
        (context) => _column([
          for (final v in _V.values)
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _short),
              icon: AppIcons.heart,
              onPressed: () {},
            ),
        ]),
        (_) {
          for (final v in _V.values) {
            expectLocalizedLabel(
              tester,
              find.byKey(_keyOf(v)),
              en: _short['en']!,
              ar: _short['ar']!,
            );
            expect(
              tester.getSemantics(
                _in(_keyOf(v), find.byType(InteractiveSurface)),
              ),
              containsSemantics(
                isButton: true,
                isEnabled: true,
                hasTapAction: true,
              ),
            );
          }
        },
      );
    });

    testWidgets('semanticLabel replaces the visible label', (tester) async {
      await forEachLayout(
        tester,
        (context) => _column([
          for (final v in _V.values)
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _short),
              semanticLabel: _sample(context, _semantic),
              onPressed: () {},
            ),
        ]),
        (_) {
          for (final v in _V.values) {
            expectLocalizedLabel(
              tester,
              find.byKey(_keyOf(v)),
              en: _semantic['en']!,
              ar: _semantic['ar']!,
            );
          }
        },
      );
    });

    testWidgets('while loading, "Loading" replaces semanticLabel too and the '
        'button is announced disabled at full opacity', (tester) async {
      await forEachLayout(
        tester,
        (context) => _column([
          for (final v in _V.values)
            _button(
              v,
              key: _keyOf(v),
              label: _sample(context, _short),
              semanticLabel: _sample(context, _semantic),
              onPressed: () {},
              isLoading: true,
            ),
        ]),
        (_) {
          for (final v in _V.values) {
            final surface = _in(_keyOf(v), find.byType(InteractiveSurface));
            expectLocalizedLabel(
              tester,
              find.byKey(_keyOf(v)),
              en: AppLocalizationsEn().loadingLabel,
              ar: AppLocalizationsAr().loadingLabel,
            );
            expect(
              tester.getSemantics(surface),
              containsSemantics(
                isButton: true,
                hasEnabledState: true,
                isEnabled: false,
                hasTapAction: false,
              ),
              reason: '$v',
            );
            final opacities = tester.widgetList<Opacity>(
              find.descendant(of: surface, matching: find.byType(Opacity)),
            );
            expect(opacities.first.opacity, 1, reason: '$v');
          }
        },
        animated: true,
      );
    });
  });
}
