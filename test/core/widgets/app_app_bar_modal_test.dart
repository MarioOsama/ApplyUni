import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import 'app_app_bar_helpers.dart';

typedef _Text = ({String title, String action});

const _short = <String, _Text>{
  'en': (title: 'Notifications', action: 'Mark all read'),
  'ar': (title: 'الإشعارات', action: 'تحديد الكل كمقروء'),
};

/// A one-word title next to an action far too long for its slot.
const _longAction = <String, _Text>{
  'en': (title: 'Notifications', action: _longActionEn),
  'ar': (title: 'الإشعارات', action: _longActionAr),
};

const _longActionEn = 'Mark every notification as read and archive them all';
const _longActionAr = 'تحديد كل الإشعارات كمقروءة وأرشفتها جميعاً';

const _long = <String, _Text>{
  'en': (
    title:
        'Apply to Asia Pacific University of Technology and Innovation, '
        'Kuala Lumpur',
    action: 'Mark every notification as read and archive them all',
  ),
  'ar': (
    title: 'التقديم إلى جامعة آسيا والمحيط الهادئ للتكنولوجيا والابتكار',
    action: 'تحديد كل الإشعارات كمقروءة وأرشفتها جميعاً',
  ),
};

Widget _modal(
  BuildContext context, {
  Map<String, _Text> samples = _short,
  bool close = false,
  bool action = true,
  VoidCallback? onBack,
  VoidCallback? onAction,
}) {
  final s = samples[Localizations.localeOf(context).languageCode]!;
  return AppAppBar.modal(
    key: appBarKey,
    title: s.title,
    close: close,
    onBack: onBack,
    actionLabel: action ? s.action : null,
    onAction: onAction,
  );
}

Widget _enabled(
  BuildContext context, {
  Map<String, _Text> samples = _short,
  bool close = false,
  bool action = true,
}) => _modal(
  context,
  samples: samples,
  close: close,
  action: action,
  onBack: () {},
  onAction: () {},
);

_Text _sample(ComponentLayout layout, [Map<String, _Text> s = _short]) =>
    s[layout.locale.languageCode]!;

/// The action's text.
Finder _action(String label) => inBar(find.text(label));

Finder _actionSurface(String label) => surfaceOf(_action(label));

Finder get _leadingSurface => surfaceOf(
  inBar(
    find.byWidgetPredicate(
      (w) =>
          w is Icon && (w.icon == AppIcons.chevronLeft || w.icon == AppIcons.x),
    ),
  ),
);

/// Fails unless [title]'s box is centred on the bar.
void _expectCentred(WidgetTester tester, String title) {
  final bar = frameRect(tester);
  final rect = tester.getRect(inBar(find.text(title)));
  expect(rect.center.dx, moreOrLessEquals(bar.center.dx, epsilon: 0.01));
}

void main() {
  testWidgets('back: a 24 navy chevron in a 44 circle, announced as Back', (
    tester,
  ) async {
    await forEachLayout(tester, _enabled, (layout) {
      expectNoOverflow(tester);
      final icon = tester.widget<Icon>(
        inBar(find.byIcon(AppIcons.chevronLeft)),
      );
      expect(icon.size, AppIconSizes.nav);
      expect(icon.color, AppColors.navy);
      expect(inBar(find.byIcon(AppIcons.x)), findsNothing);
      expectMinTapTarget(tester, _leadingSurface);
      expectLocalizedLabel(
        tester,
        _leadingSurface,
        en: AppLocalizationsEn().actionBack,
        ar: AppLocalizationsAr().actionBack,
      );
      // Mirrored in Arabic, so it points right there.
      expect(
        find.descendant(
          of: inBar(find.byIcon(AppIcons.chevronLeft)),
          matching: find.byType(Transform),
        ),
        isRtl(layout) ? findsOneWidget : findsNothing,
      );
      final bar = frameRect(tester);
      final leading = tester.getRect(_leadingSurface);
      if (isRtl(layout)) {
        expect(leading.right, moreOrLessEquals(bar.right - AppSpacing.s16));
      } else {
        expect(leading.left, moreOrLessEquals(bar.left + AppSpacing.s16));
      }
    }, gutter: false);
  });

  testWidgets('close: an X, announced as Close, never mirrored', (
    tester,
  ) async {
    await forEachLayout(tester, (c) => _enabled(c, close: true), (layout) {
      final icon = tester.widget<Icon>(inBar(find.byIcon(AppIcons.x)));
      expect(icon.size, AppIconSizes.nav);
      expect(icon.color, AppColors.navy);
      expect(inBar(find.byIcon(AppIcons.chevronLeft)), findsNothing);
      expectLocalizedLabel(
        tester,
        _leadingSurface,
        en: AppLocalizationsEn().actionClose,
        ar: AppLocalizationsAr().actionClose,
      );
      expect(
        find.descendant(
          of: inBar(find.byIcon(AppIcons.x)),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
    }, gutter: false);
  });

  testWidgets('the title: centred navTitle ink, one line, a heading', (
    tester,
  ) async {
    await forEachLayout(tester, _enabled, (layout) {
      final s = _sample(layout);
      final context = barContext(tester);
      final title = tester.widget<Text>(inBar(find.text(s.title)));
      expect(
        title.style,
        context.appText.navTitle.copyWith(
          color: context.appColors.textPrimary,
        ),
      );
      expect(title.textAlign, TextAlign.center);
      expect(title.maxLines, 1);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(
        tester.getSemantics(inBar(find.text(s.title))),
        containsSemantics(isHeader: true),
      );
      _expectCentred(tester, s.title);
    }, gutter: false);
  });

  testWidgets('the action: navAction Raspberry Deep at the end, a 48 hit '
      'area, announced by its text', (tester) async {
    await forEachLayout(tester, _enabled, (layout) {
      final s = _sample(layout);
      final text = tester.widget<Text>(_action(s.action));
      expect(
        text.style,
        barContext(
          tester,
        ).appText.navAction.copyWith(color: AppColors.raspberryDeep),
      );
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expectMinTapTarget(tester, _actionSurface(s.action));
      expectLocalizedLabel(
        tester,
        _actionSurface(s.action),
        en: _short['en']!.action,
        ar: _short['ar']!.action,
      );
      expectEnabled(tester, _actionSurface(s.action));
      final bar = frameRect(tester);
      final action = tester.getRect(_actionSurface(s.action));
      if (isRtl(layout)) {
        expect(action.left, moreOrLessEquals(bar.left + AppSpacing.s16));
      } else {
        expect(action.right, moreOrLessEquals(bar.right - AppSpacing.s16));
      }
    }, gutter: false);
  });

  testWidgets('equal slots: each is the wider of the leading control and '
      'the action, so the title is exactly centred', (tester) async {
    await forEachLayout(tester, _enabled, (layout) {
      expectNoOverflow(tester);
      final s = _sample(layout);
      final bar = frameRect(tester);
      final start = bar.left + AppSpacing.s16;
      final end = bar.right - AppSpacing.s16;
      final title = tester.getRect(inBar(find.text(s.title)));
      final leading = tester.getSize(_leadingSurface).width;
      final action = tester.getSize(_actionSurface(s.action)).width;
      final slot = math.max(leading, action);
      // The title spans exactly what the two equal slots leave.
      expect(title.left - start, moreOrLessEquals(slot));
      expect(end - title.right, moreOrLessEquals(slot));
      _expectCentred(tester, s.title);
    }, gutter: false);
  });

  testWidgets('a long action ellipsizes; the title keeps its longest word '
      'and stays centred', (tester) async {
    for (final samples in [_longAction, _long]) {
      await forEachLayout(tester, (c) => _enabled(c, samples: samples), (
        layout,
      ) {
        expectNoOverflow(tester);
        final s = _sample(layout, samples);
        final titleText = inBar(find.text(s.title));
        // The title with no line limit: its minimum width is its longest
        // word.
        final painter = TextPainter(
          text: TextSpan(
            text: s.title,
            style: tester.widget<Text>(titleText).style,
          ),
          textDirection: isRtl(layout) ? TextDirection.rtl : TextDirection.ltr,
          textScaler: TextScaler.linear(layout.textScale),
        )..layout();
        addTearDown(painter.dispose);
        final longestWord = painter.minIntrinsicWidth;
        expect(longestWord, greaterThan(0));
        final titleWidth = tester.getSize(titleText).width;
        expect(titleWidth, greaterThanOrEqualTo(longestWord - 0.01));
        // The action takes everything else: when the floor leaves the
        // slots more than the leading control, the title is exactly its
        // longest word wide.
        final content = frameRect(tester).width - 2 * AppSpacing.s16;
        final leading = tester.getSize(_leadingSurface).width;
        if ((content - longestWord) / 2 >= leading) {
          expect(titleWidth, moreOrLessEquals(longestWord, epsilon: 0.01));
        }
        expect(
          tester
              .renderObject<RenderParagraph>(_action(s.action))
              .didExceedMaxLines,
          isTrue,
        );
        _expectCentred(tester, s.title);
        expectMinTapTarget(tester, _actionSurface(s.action));
      }, gutter: false);
    }
  });

  testWidgets('answers intrinsic queries: IntrinsicHeight and IntrinsicWidth '
      'lay it out as usual', (tester) async {
    for (final samples in [_short, _longAction]) {
      await forEachLayout(
        tester,
        (c) => IntrinsicHeight(child: _enabled(c, samples: samples)),
        (layout) {
          expectNoOverflow(tester);
          _expectCentred(tester, _sample(layout, samples).title);
          // Under IntrinsicHeight it is exactly as tall as its content.
          expect(
            tester.getSize(find.byKey(appBarKey)).height,
            moreOrLessEquals(
              tester
                  .renderObject<RenderBox>(find.byKey(appBarKey))
                  .getMinIntrinsicHeight(layout.size.width),
            ),
          );
        },
        gutter: false,
      );
      await forEachLayout(
        tester,
        (c) => IntrinsicWidth(child: _enabled(c, samples: samples)),
        (layout) {
          expectNoOverflow(tester);
          _expectCentred(tester, _sample(layout, samples).title);
        },
        gutter: false,
      );
    }
  });

  testWidgets('without an action both slots are the leading width and the '
      'title is centred', (tester) async {
    await forEachLayout(tester, (c) => _enabled(c, action: false), (layout) {
      final s = _sample(layout);
      expect(inBar(find.text(s.action, skipOffstage: false)), findsNothing);
      final bar = frameRect(tester);
      final title = tester.getRect(inBar(find.text(s.title)));
      final slot = math.max(AppSizes.minTapTarget, AppSizes.floatingButton);
      expect(
        title.width,
        moreOrLessEquals(bar.width - 2 * AppSpacing.s16 - 2 * slot),
      );
      _expectCentred(tester, s.title);
    }, gutter: false);
  });

  testWidgets('the action is announced once and taps call onAction', (
    tester,
  ) async {
    var actions = 0;
    await pumpComponent(
      tester,
      (c) => _modal(c, onBack: () {}, onAction: () => actions++),
      gutter: false,
    );
    final label = _short['en']!.action;
    expect(_action(label), findsOneWidget);
    expect(find.bySemanticsLabel(label), findsOneWidget);
    await tester.tap(_actionSurface(label));
    expect(actions, 1);
  });

  testWidgets('callbacks: back and action call theirs; null disables each', (
    tester,
  ) async {
    var back = 0;
    await pumpComponent(
      tester,
      (c) => _modal(c, onBack: () => back++, onAction: () {}),
      gutter: false,
    );
    await tester.tap(_leadingSurface);
    expect(back, 1);

    await forEachLayout(tester, _modal, (layout) {
      expectDisabled(tester, _leadingSurface);
      expectDisabled(tester, _actionSurface(_sample(layout).action));
    }, gutter: false);
  });

  testWidgets('pressed and focused are derived on the leading and action', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (c) => ForcedInteractionState(
        states: const {WidgetState.pressed, WidgetState.focused},
        child: _enabled(c),
      ),
      (layout) {
        for (final surface in [
          _leadingSurface,
          _actionSurface(_sample(layout).action),
        ]) {
          expect(
            overlayOf(tester, surface).color,
            AppStateTokens.pressedOverlayOnLight,
          );
          expectFocusRing(tester, surface);
        }
      },
      gutter: false,
    );
  });

  testWidgets('a long title ellipsizes on one line without overflow', (
    tester,
  ) async {
    await forEachLayout(tester, (c) => _enabled(c, samples: _long), (layout) {
      expectNoOverflow(tester);
      final s = _sample(layout, _long);
      expect(
        tester
            .renderObject<RenderParagraph>(inBar(find.text(s.title)))
            .didExceedMaxLines,
        isTrue,
      );
      expectMinTapTarget(tester, _leadingSurface);
    }, gutter: false);
  });

  testWidgets('a plain trailing step (spec 006 AP.7): secondary text at the '
      'end, not a control, and the title stays centred', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppAppBar.modal(
        key: appBarKey,
        title: _short[Localizations.localeOf(context).languageCode]!.title,
        close: true,
        onBack: () {},
        trailing: '1 / 2',
      ),
      (layout) {
        expectNoOverflow(tester);
        final step = inBar(find.text('1 / 2'));
        expect(step, findsOneWidget);
        final text = tester.widget<Text>(step);
        expect(
          text.style?.color,
          tester.element(step).appColors.textSecondary,
        );
        expect(
          find.ancestor(of: step, matching: find.byType(InkWell)),
          findsNothing,
        );
        final bar = frameRect(tester);
        final rect = tester.getRect(step);
        if (isRtl(layout)) {
          expect(rect.center.dx, lessThan(bar.center.dx));
        } else {
          expect(rect.center.dx, greaterThan(bar.center.dx));
        }
        _expectCentred(tester, _sample(layout).title);
      },
    );
  });
}
