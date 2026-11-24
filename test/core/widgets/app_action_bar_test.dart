import 'dart:math' as math;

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
import 'package:apply_uni_app/core/widgets/app_action_bar.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_icon_button.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

enum _V { primary, navy, contact }

/// The home-indicator inset of the design frame (iPhone 16 Pro).
const double _homeInset = 34;

/// Sample text per language: as in the export, and far longer than a line.
const _label = {
  'en': 'Apply for this programme',
  'ar': 'قدّم على هذا البرنامج',
};
const _secondary = {'en': 'Contact ApplyUni', 'ar': 'تواصل مع ApplyUni'};
const _caption = {
  'en': 'Free · about 3 minutes',
  'ar': 'مجاني · حوالي 3 دقائق',
};
const _long = {
  'en':
      'Send your application to all three selected universities and '
      'programmes now',
  'ar':
      'أرسل طلبك الآن إلى الجامعات والبرامج الثلاث التي اخترتها دفعة واحدة '
      'دون انتظار',
};

String _sample(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

/// Builds an action bar of [variant] with the optional parts asked for.
/// A null callback stays null, so `enabled: false` disables the main
/// button and `secondaryEnabled: false` the secondary one.
WidgetBuilder _bar(
  _V variant, {
  double inset = 0,
  bool save = false,
  bool secondary = false,
  bool caption = false,
  bool long = false,
  bool enabled = true,
  bool secondaryEnabled = true,
  bool loading = false,
  VoidCallback? onPressed,
  VoidCallback? onSave,
  VoidCallback? onSecondary,
  Set<WidgetState>? forced,
}) => (context) {
  final label = _sample(context, long ? _long : _label);
  final main = enabled ? onPressed ?? () {} : null;
  final saveCallback = save ? onSave ?? () {} : null;
  final secondaryLabel = secondary
      ? _sample(context, long ? _long : _secondary)
      : null;
  final secondaryCallback = secondaryEnabled ? onSecondary ?? () {} : null;
  final captionText = caption
      ? _sample(context, long ? _long : _caption)
      : null;
  Widget bar = switch (variant) {
    _V.primary => AppActionBar.primary(
      label: label,
      onPressed: main,
      isLoading: loading,
      onSave: saveCallback,
      secondaryLabel: secondaryLabel,
      onSecondary: secondaryCallback,
      caption: captionText,
    ),
    _V.navy => AppActionBar.navy(
      label: label,
      onPressed: main,
      isLoading: loading,
      onSave: saveCallback,
      secondaryLabel: secondaryLabel,
      onSecondary: secondaryCallback,
      caption: captionText,
    ),
    _V.contact => AppActionBar.contact(
      label: label,
      onPressed: main,
      isLoading: loading,
      onSave: saveCallback,
      secondaryLabel: secondaryLabel,
      onSecondary: secondaryCallback,
      caption: captionText,
    ),
  };
  if (forced != null) bar = ForcedInteractionState(states: forced, child: bar);
  // The harness's SafeArea strips the real inset, so report it again.
  return MediaQuery(
    data: MediaQuery.of(context).copyWith(
      padding: EdgeInsets.only(bottom: inset),
      viewPadding: EdgeInsets.only(bottom: inset),
    ),
    child: bar,
  );
};

Finder _inBar(Finder matching) =>
    find.descendant(of: find.byType(AppActionBar), matching: matching);

/// The bar's white box (the buttons draw `ShapeDecoration`s).
Finder get _barBox => _inBar(
  find.byWidgetPredicate(
    (w) => w is DecoratedBox && w.decoration is BoxDecoration,
  ),
).first;

/// The bar's content column, inside its padding.
Finder get _content => _inBar(find.byType(Column)).first;

/// The main button: the AppButton (primary, navy) or the contact surface.
Finder _main(_V variant) => switch (variant) {
  _V.contact =>
    find
        .ancestor(
          of: _inBar(find.byIcon(AppIcons.messageCircle)),
          matching: find.byType(InteractiveSurface),
        )
        .first,
  _ => _inBar(find.byType(AppButton)).first,
};

/// The contact button's pill (its outline decoration).
Finder get _contactPill => find
    .descendant(
      of: _main(_V.contact),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.position == DecorationPosition.background &&
            w.decoration is ShapeDecoration,
      ),
    )
    .first;

Finder get _secondaryButton => _inBar(find.byType(AppButton)).last;

bool _rtl(WidgetTester tester) =>
    Directionality.of(tester.element(find.byType(AppActionBar))) ==
    TextDirection.rtl;

void main() {
  for (final variant in _V.values) {
    group('$variant', () {
      testWidgets('white bar with a top Line hairline; padding screenMargin '
          'at the sides, hairline + s12 on top', (tester) async {
        await forEachLayout(tester, _bar(variant), gutter: false, (_) {
          expectNoOverflow(tester);
          final decoration =
              tester.widget<DecoratedBox>(_barBox).decoration as BoxDecoration;
          expect(decoration.color, AppColors.white);
          expect(
            decoration.border,
            Border(
              top: BorderSide(
                color: AppColors.line,
                width: AppStrokes.hairline,
              ),
            ),
          );
          final bar = tester.getRect(find.byType(AppActionBar));
          final content = tester.getRect(_content);
          expect(
            content.left - bar.left,
            moreOrLessEquals(AppSpacing.screenMargin),
          );
          expect(
            bar.right - content.right,
            moreOrLessEquals(AppSpacing.screenMargin),
          );
          expect(
            content.top - bar.top,
            moreOrLessEquals(AppStrokes.hairline + AppSpacing.s12),
          );
          // With nothing else, the main button fills the content width.
          expect(tester.getRect(_main(variant)).width, content.width);
        });
      });

      for (final inset in [0.0, 5.0, _homeInset]) {
        testWidgets('inset $inset: pads max(inset, s12) below the content', (
          tester,
        ) async {
          await forEachLayout(
            tester,
            _bar(variant, inset: inset),
            gutter: false,
            (
              _,
            ) {
              final bar = tester.getRect(find.byType(AppActionBar));
              expect(
                bar.bottom - tester.getRect(_content).bottom,
                moreOrLessEquals(math.max(inset, AppSpacing.s12)),
              );
              // The white runs under the home indicator.
              expect(tester.getRect(_barBox), bar);
            },
          );
        });
      }

      testWidgets('save: hidden without onSave; with it an outlined heart '
          'announced "Save", s10 before the main button', (tester) async {
        await forEachLayout(tester, _bar(variant), gutter: false, (_) {
          expect(_inBar(find.byType(AppIconButton)), findsNothing);
        });
        await forEachLayout(tester, _bar(variant, save: true), gutter: false, (
          _,
        ) {
          final save = _inBar(find.byType(AppIconButton));
          expect(save, findsOneWidget);
          expect(tester.widget<AppIconButton>(save).icon, AppIcons.heart);
          expectLocalizedLabel(
            tester,
            save,
            en: AppLocalizationsEn().actionSave,
            ar: AppLocalizationsAr().actionSave,
          );
          final saveRect = tester.getRect(save);
          final main = tester.getRect(_main(variant));
          final content = tester.getRect(_content);
          // The save button is at the start: left in en, right in ar.
          if (_rtl(tester)) {
            expect(saveRect.right, moreOrLessEquals(content.right));
            expect(
              saveRect.left - main.right,
              moreOrLessEquals(AppSpacing.s10),
            );
          } else {
            expect(saveRect.left, moreOrLessEquals(content.left));
            expect(
              main.left - saveRect.right,
              moreOrLessEquals(AppSpacing.s10),
            );
          }
        });
      });

      testWidgets('secondary: hidden without a label; with one an outline '
          'button s8 below the main row, disabled without onSecondary', (
        tester,
      ) async {
        await forEachLayout(tester, _bar(variant), gutter: false, (_) {
          expect(
            _inBar(find.byType(AppButton)),
            findsNWidgets(variant == _V.contact ? 0 : 1),
          );
        });
        await forEachLayout(
          tester,
          _bar(variant, secondary: true),
          gutter: false,
          (_) {
            final button = tester.widget<AppButton>(_secondaryButton);
            final context = tester.element(_secondaryButton);
            expect(button.label, _sample(context, _secondary));
            expect(button.onPressed, isNotNull);
            // The outline variant: its 52 height and navy outline.
            final pill =
                tester
                        .widget<DecoratedBox>(
                          find
                              .descendant(
                                of: _secondaryButton,
                                matching: find.byType(DecoratedBox),
                              )
                              .last,
                        )
                        .decoration
                    as ShapeDecoration;
            expect(
              (pill.shape as StadiumBorder).side,
              BorderSide(color: AppColors.navy, width: AppStrokes.outline),
            );
            expect(
              tester.getRect(_secondaryButton).top -
                  tester.getRect(_main(variant)).bottom,
              moreOrLessEquals(AppSpacing.s8),
            );
          },
        );
        await pumpComponent(
          tester,
          _bar(variant, secondary: true, secondaryEnabled: false),
          gutter: false,
        );
        expect(tester.widget<AppButton>(_secondaryButton).onPressed, isNull);
      });

      testWidgets('caption: hidden without one; with it a centred Slate '
          'caption s8 below the buttons', (tester) async {
        await forEachLayout(tester, _bar(variant), gutter: false, (_) {
          expect(
            _inBar(find.text(_caption['en']!)),
            findsNothing,
          );
          expect(_inBar(find.text(_caption['ar']!)), findsNothing);
        });
        await forEachLayout(
          tester,
          _bar(variant, secondary: true, caption: true),
          gutter: false,
          (_) {
            final context = tester.element(find.byType(AppActionBar));
            final finder = _inBar(find.text(_sample(context, _caption)));
            final text = tester.widget<Text>(finder);
            expect(
              text.style,
              context.appText.caption.copyWith(color: AppColors.slate),
            );
            expect(text.textAlign, TextAlign.center);
            expect(
              tester.getRect(finder).top -
                  tester.getRect(_secondaryButton).bottom,
              moreOrLessEquals(AppSpacing.s8),
            );
          },
        );
      });

      testWidgets('long text everywhere, every part shown: no overflow', (
        tester,
      ) async {
        await forEachLayout(
          tester,
          _bar(
            variant,
            inset: _homeInset,
            save: true,
            secondary: true,
            caption: true,
            long: true,
          ),
          gutter: false,
          (_) {
            expectNoOverflow(tester);
            expectMinTapTarget(tester, _inBar(find.byType(InteractiveSurface)));
          },
        );
      });

      testWidgets('taps reach onPressed, onSave and onSecondary', (
        tester,
      ) async {
        final calls = <String>[];
        await pumpComponent(
          tester,
          _bar(
            variant,
            save: true,
            secondary: true,
            onPressed: () => calls.add('main'),
            onSave: () => calls.add('save'),
            onSecondary: () => calls.add('secondary'),
          ),
          gutter: false,
        );
        await tester.tap(_main(variant));
        await tester.tap(_inBar(find.byType(AppIconButton)));
        await tester.tap(_secondaryButton);
        expect(calls, ['main', 'save', 'secondary']);
      });
    });
  }

  testWidgets('primary and navy pass label, onPressed and isLoading to '
      'AppButton; primary draws the gradient, navy the navy fill', (
    tester,
  ) async {
    for (final variant in [_V.primary, _V.navy]) {
      for (final (enabled, loading) in [(true, false), (false, false)]) {
        await forEachLayout(
          tester,
          _bar(variant, enabled: enabled, loading: loading),
          gutter: false,
          (_) {
            final button = tester.widget<AppButton>(_main(variant));
            final context = tester.element(_main(variant));
            expect(button.label, _sample(context, _label));
            expect(button.onPressed != null, enabled);
            expect(button.isLoading, loading);
            final fill =
                tester
                        .widget<DecoratedBox>(
                          find
                              .descendant(
                                of: _main(variant),
                                matching: find.byType(DecoratedBox),
                              )
                              .last,
                        )
                        .decoration
                    as ShapeDecoration;
            if (variant == _V.primary) {
              expect(fill.gradient, AppGradients.primary);
            } else {
              expect(fill.color, AppColors.navy);
            }
          },
        );
      }
      await pumpComponent(
        tester,
        _bar(variant, loading: true),
        gutter: false,
        animated: true,
      );
      expect(tester.widget<AppButton>(_main(variant)).isLoading, isTrue);
    }
  });

  group('contact', () {
    testWidgets('a 56 navy outline pill: message icon 20 at the start, s8, '
        'then the buttonContact label', (tester) async {
      await forEachLayout(tester, _bar(_V.contact), gutter: false, (layout) {
        final pill = tester.widget<DecoratedBox>(_contactPill);
        final shape = (pill.decoration as ShapeDecoration).shape;
        expect(shape, isA<StadiumBorder>());
        expect(
          (shape as StadiumBorder).side,
          BorderSide(color: AppColors.navy, width: AppStrokes.outline),
        );
        final height = tester.getSize(_contactPill).height;
        if (layout.textScale == 1) {
          expect(height, moreOrLessEquals(AppSizes.buttonHeight));
        } else {
          expect(height, greaterThanOrEqualTo(AppSizes.buttonHeight));
        }

        final iconFinder = _inBar(find.byIcon(AppIcons.messageCircle));
        final icon = tester.widget<Icon>(iconFinder);
        expect(icon.size, AppIconSizes.row);
        expect(icon.color, AppColors.navy);

        final context = tester.element(_contactPill);
        final labelFinder = _inBar(find.text(_sample(context, _label)));
        expect(
          tester.widget<Text>(labelFinder).style,
          context.appText.buttonContact.copyWith(color: AppColors.navy),
        );

        final iconRect = tester.getRect(iconFinder);
        final labelRect = tester.getRect(labelFinder);
        final gap = _rtl(tester)
            ? iconRect.left - labelRect.right
            : labelRect.left - iconRect.right;
        expect(gap, moreOrLessEquals(AppSpacing.s8));
        // Icon and label are centred together in the pill.
        final pillRect = tester.getRect(_contactPill);
        final group = iconRect.expandToInclude(labelRect);
        expect(group.center.dx, moreOrLessEquals(pillRect.center.dx));
      });
    });

    testWidgets('announces its label as an enabled button', (tester) async {
      await forEachLayout(tester, _bar(_V.contact), gutter: false, (_) {
        expectLocalizedLabel(
          tester,
          _main(_V.contact),
          en: _label['en']!,
          ar: _label['ar']!,
        );
        expect(
          tester.getSemantics(_main(_V.contact)),
          containsSemantics(
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
      });
    });

    testWidgets('loading: a navy spinner at the idle size, announced '
        '"Loading", taps ignored', (tester) async {
      final idle = <ComponentLayout, Size>{};
      await forEachLayout(tester, _bar(_V.contact), gutter: false, (layout) {
        idle[layout] = tester.getSize(_contactPill);
      });
      var taps = 0;
      await forEachLayout(
        tester,
        _bar(_V.contact, loading: true, onPressed: () => taps++),
        gutter: false,
        animated: true,
        (layout) async {
          expect(tester.getSize(_contactPill), idle[layout]);
          final spinner = _inBar(find.byType(CircularProgressIndicator));
          expect(spinner, findsOneWidget);
          expect(
            tester.getSize(spinner),
            Size.square(AppStateTokens.loadingIndicatorSize),
          );
          expect(
            tester.widget<CircularProgressIndicator>(spinner).color,
            AppColors.navy,
          );
          // Loading is not disabled: full opacity.
          expect(
            tester
                .widget<Opacity>(
                  find
                      .descendant(
                        of: _main(_V.contact),
                        matching: find.byType(Opacity),
                      )
                      .first,
                )
                .opacity,
            1,
          );
          expectLocalizedLabel(
            tester,
            _main(_V.contact),
            en: AppLocalizationsEn().loadingLabel,
            ar: AppLocalizationsAr().loadingLabel,
          );
          await tester.tap(_main(_V.contact), warnIfMissed: false);
        },
      );
      expect(taps, 0);
    });

    testWidgets('disabled (no onPressed): disabledOpacity, announced '
        'disabled', (tester) async {
      await forEachLayout(
        tester,
        _bar(_V.contact, enabled: false),
        gutter: false,
        (_) {
          expect(
            tester
                .widget<Opacity>(
                  find
                      .descendant(
                        of: _main(_V.contact),
                        matching: find.byType(Opacity),
                      )
                      .first,
                )
                .opacity,
            AppStateTokens.disabledOpacity,
          );
          expect(
            tester.getSemantics(_main(_V.contact)),
            containsSemantics(
              isButton: true,
              hasEnabledState: true,
              isEnabled: false,
              hasTapAction: false,
            ),
          );
        },
      );
    });

    testWidgets('pressed: the light navy overlay clipped to the pill; none '
        'at rest', (tester) async {
      ShapeDecoration overlay() =>
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: _main(_V.contact),
                      matching: find.byWidgetPredicate(
                        (w) =>
                            w is DecoratedBox &&
                            w.position == DecorationPosition.foreground,
                      ),
                    ),
                  )
                  .decoration
              as ShapeDecoration;
      await forEachLayout(
        tester,
        _bar(_V.contact, forced: const {WidgetState.pressed}),
        gutter: false,
        (_) {
          expect(overlay().color, AppStateTokens.pressedOverlayOnLight);
          expect(overlay().shape, AppRadii.pillShape);
        },
      );
      await pumpComponent(tester, _bar(_V.contact), gutter: false);
      expect(overlay().color, isNull);
    });

    testWidgets('focused: a navy ring of focusRingWidth, focusRingGap outside '
        'the pill', (tester) async {
      await forEachLayout(
        tester,
        _bar(_V.contact, forced: const {WidgetState.focused}),
        gutter: false,
        (_) {
          final ring = find.descendant(
            of: _main(_V.contact),
            matching: find.byType(PositionedDirectional),
          );
          expect(ring, findsOneWidget);
          expect(
            tester.getRect(ring),
            rectMoreOrLessEquals(
              tester.getRect(_contactPill).inflate(AppStateTokens.focusRingGap),
              epsilon: 0.01,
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
          expect(shape, isA<StadiumBorder>());
          final side = (shape as StadiumBorder).side;
          expect(side.width, AppStateTokens.focusRingWidth);
          expect(side.color, AppColors.navy);
        },
      );
    });
  });

  testWidgets("leading (spec 006, F.7): in the save button's place, s10 "
      'before the main button', (tester) async {
    const leadingKey = Key('leading');
    await forEachLayout(
      tester,
      (context) => AppActionBar.primary(
        label: 'Apply for this programme',
        onPressed: () {},
        leading: AppIconButton.outlined(
          key: leadingKey,
          icon: AppIcons.heart,
          semanticLabel: 'Remove from Saved',
          onPressed: () {},
          selected: true,
        ),
      ),
      gutter: false,
      (_) {
        expectNoOverflow(tester);
        final leading = tester.getRect(find.byKey(leadingKey));
        final main = tester.getRect(_main(_V.primary));
        final content = tester.getRect(_content);
        if (_rtl(tester)) {
          expect(leading.right, moreOrLessEquals(content.right));
          expect(leading.left - main.right, moreOrLessEquals(AppSpacing.s10));
        } else {
          expect(leading.left, moreOrLessEquals(content.left));
          expect(main.left - leading.right, moreOrLessEquals(AppSpacing.s10));
        }
      },
    );
  });

  testWidgets("icon (spec 006, F.2's compare icon): before the primary "
      "button's label, which keeps its place", (tester) async {
    await forEachLayout(
      tester,
      (context) => AppActionBar.primary(
        label: 'Compare 2 programmes',
        icon: AppIcons.columns3,
        onPressed: () {},
      ),
      gutter: false,
      (_) {
        expectNoOverflow(tester);
        final icon = tester.getCenter(find.byIcon(AppIcons.columns3));
        final label = tester.getCenter(find.text('Compare 2 programmes'));
        expect(
          _rtl(tester) ? icon.dx > label.dx : icon.dx < label.dx,
          isTrue,
        );
      },
    );
  });

  test('leading and onSave together are refused', () {
    expect(
      () => AppActionBar.primary(
        label: 'Apply',
        onSave: () {},
        leading: const SizedBox.shrink(),
      ),
      throwsAssertionError,
    );
  });
}
