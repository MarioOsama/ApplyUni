import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// The export's sample, per language.
const _title = {'en': 'Nothing saved yet', 'ar': 'لا يوجد شيء محفوظ بعد'};
const _body = {
  'en':
      'Tap the heart on a programme or university to keep it here. Compare '
      'up to 3 side by side.',
  'ar':
      'اضغط على القلب في أي برنامج أو جامعة لحفظه هنا. قارن حتى 3 جنباً إلى '
      'جنب.',
};
const _primary = {'en': 'Explore programmes', 'ar': 'استكشف البرامج'};
const _secondary = {'en': 'Browse universities', 'ar': 'تصفح الجامعات'};

/// The longest texts a screen is expected to pass.
const _longTitle = {
  'en': 'We could not find any programmes that match all of your filters',
  'ar': 'لم نتمكن من العثور على أي برامج تطابق جميع عوامل التصفية التي اخترتها',
};
const _longBody = {
  'en':
      'Try removing a filter, choosing another country or widening the fee '
      'range. New programmes are added every week, so check back soon.',
  'ar':
      'جرّب إزالة أحد عوامل التصفية أو اختيار بلد آخر أو توسيع نطاق الرسوم. '
      'تُضاف برامج جديدة كل أسبوع، لذا عُد قريباً.',
};
const _longAction = {
  'en': 'Clear every filter and show all programmes again',
  'ar': 'امسح جميع عوامل التصفية واعرض كل البرامج مرة أخرى',
};

String _s(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

/// A state with [actions] actions (0, 1 or 2) in [tone].
AppEmptyState _state(
  BuildContext context, {
  int actions = 2,
  AppEmptyTone tone = AppEmptyTone.blush,
  bool long = false,
  VoidCallback? onPrimary,
  VoidCallback? onSecondary,
  Key? key,
}) {
  return AppEmptyState(
    key: key,
    icon: AppIcons.heart,
    title: _s(context, long ? _longTitle : _title),
    body: _s(context, long ? _longBody : _body),
    tone: tone,
    primaryLabel: actions >= 1
        ? _s(context, long ? _longAction : _primary)
        : null,
    onPrimary: actions >= 1 ? (onPrimary ?? () {}) : null,
    secondaryLabel: actions >= 2
        ? _s(context, long ? _longAction : _secondary)
        : null,
    onSecondary: actions >= 2 ? (onSecondary ?? () {}) : null,
  );
}

Finder _in(Key key, Finder matching) =>
    find.descendant(of: find.byKey(key), matching: matching);

Finder _textIn(Key key, int index) => _in(
  key,
  find.byWidgetPredicate((w) => w is Text && w.textAlign == TextAlign.center),
).at(index);

const _blush = Key('blush');
const _neutral = Key('neutral');
const _state0 = Key('state');

void main() {
  testWidgets('each tone draws its bubble, icon and text tokens, in en and '
      'ar', (tester) async {
    await forEachLayout(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _state(context, key: _blush, actions: 0),
          _state(
            context,
            key: _neutral,
            actions: 0,
            tone: AppEmptyTone.neutral,
          ),
        ],
      ),
      (_) {
        expectNoOverflow(tester);
        for (final key in [_blush, _neutral]) {
          final isBlush = key == _blush;
          final bubbleFinder = _in(key, find.byType(IconBubble));
          final bubble = tester.widget<IconBubble>(bubbleFinder);
          expect(bubble.size, AppSizes.emptyBubble);
          expect(
            tester.getSize(bubbleFinder),
            Size.square(AppSizes.emptyBubble),
          );

          final decoration =
              tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: bubbleFinder,
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .decoration
                  as BoxDecoration;
          expect(decoration.shape, BoxShape.circle);
          expect(
            decoration.color,
            isBlush ? AppColors.blush : AppColors.white,
          );
          if (isBlush) {
            expect(decoration.border, isNull);
          } else {
            expect(
              decoration.border,
              Border.all(color: AppColors.line, width: AppStrokes.hairline),
            );
          }

          final icon = tester.widget<Icon>(_in(key, find.byType(Icon)));
          expect(icon.icon, AppIcons.heart);
          expect(icon.size, AppIconSizes.empty);
          expect(
            icon.color,
            isBlush ? AppColors.raspberryDeep : AppColors.navy,
          );

          final text = tester.element(find.byKey(key)).appText;
          expect(tester.widget<Text>(_textIn(key, 0)).style, text.title);
          expect(
            tester.widget<Text>(_textIn(key, 1)).style,
            text.body.copyWith(color: AppColors.navy),
          );
        }
      },
    );
  });

  testWidgets('the success tone draws a Success Tint bubble with a Success '
      'icon and no border (spec 009, CT.5), in en and ar', (tester) async {
    await forEachLayout(
      tester,
      (context) =>
          _state(context, key: _state0, actions: 1, tone: AppEmptyTone.success),
      (_) {
        expectNoOverflow(tester);
        final bubble = _in(_state0, find.byType(IconBubble));
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: bubble,
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration;
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.color, AppColors.successTint);
        expect(decoration.border, isNull);
        final icon = tester.widget<Icon>(_in(_state0, find.byType(Icon)));
        expect(icon.color, AppColors.success);
        expect(icon.size, AppIconSizes.empty);
      },
    );
  });

  testWidgets('gaps: s14 between bubble, title and body, s24 to the first '
      'action, s10 between actions', (tester) async {
    await forEachLayout(
      tester,
      (context) => _state(context, key: _state0),
      (_) {
        expectNoOverflow(tester);
        final bubble = tester.getRect(_in(_state0, find.byType(IconBubble)));
        final title = tester.getRect(_textIn(_state0, 0));
        final body = tester.getRect(_textIn(_state0, 1));
        final buttons = _in(_state0, find.byType(AppButton));
        final primary = tester.getRect(buttons.at(0));
        final secondary = tester.getRect(buttons.at(1));
        const eps = 0.01;
        expect(
          title.top - bubble.bottom,
          moreOrLessEquals(AppSpacing.s14, epsilon: eps),
        );
        expect(
          body.top - title.bottom,
          moreOrLessEquals(AppSpacing.s14, epsilon: eps),
        );
        expect(
          primary.top - body.bottom,
          moreOrLessEquals(AppSpacing.s24, epsilon: eps),
        );
        expect(
          secondary.top - primary.bottom,
          moreOrLessEquals(AppSpacing.s10, epsilon: eps),
        );
        // The state ends at its last action.
        expect(
          tester.getRect(find.byKey(_state0)).bottom,
          moreOrLessEquals(secondary.bottom, epsilon: eps),
        );
      },
    );
  });

  testWidgets('with no actions it ends at the body, with no blank gap', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => _state(context, key: _state0, actions: 0),
      (_) {
        expectNoOverflow(tester);
        expect(find.byType(AppButton), findsNothing);
        expect(
          tester.getRect(find.byKey(_state0)).bottom,
          moreOrLessEquals(
            tester.getRect(_textIn(_state0, 1)).bottom,
            epsilon: 0.01,
          ),
        );
      },
    );
  });

  testWidgets('one action is a full-width primary button', (tester) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (context) =>
          _state(context, key: _state0, actions: 1, onPrimary: () => taps++),
      (_) async {
        expectNoOverflow(tester);
        final button = _in(_state0, find.byType(AppButton));
        expect(button, findsOneWidget);
        final shape = tester
            .widgetList<DecoratedBox>(
              find.descendant(of: button, matching: find.byType(DecoratedBox)),
            )
            .map((b) => b.decoration)
            .whereType<ShapeDecoration>()
            .where((d) => d.gradient != null);
        expect(shape.single.gradient, AppGradients.primary);
        // Full width: as wide as the state.
        expect(
          tester.getSize(button).width,
          tester.getSize(find.byKey(_state0)).width,
        );
        expect(
          tester.getSize(find.byKey(_state0)).width,
          greaterThan(AppSizes.emptyBubble),
        );
        await tester.tap(button);
      },
    );
    expect(taps, ComponentLayout.all.length);
  });

  testWidgets('two actions: the primary, then an outline secondary; each '
      'calls its own callback', (tester) async {
    var primaryTaps = 0;
    var secondaryTaps = 0;
    await forEachLayout(
      tester,
      (context) => _state(
        context,
        key: _state0,
        onPrimary: () => primaryTaps++,
        onSecondary: () => secondaryTaps++,
      ),
      (_) async {
        final buttons = _in(_state0, find.byType(AppButton));
        expect(buttons, findsNWidgets(2));
        final secondary = find.descendant(
          of: buttons.at(1),
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is ShapeDecoration &&
                (w.decoration as ShapeDecoration).shape is StadiumBorder &&
                ((w.decoration as ShapeDecoration).shape as StadiumBorder)
                        .side
                        .color ==
                    AppColors.navy,
          ),
        );
        expect(secondary, findsOneWidget, reason: 'an outline button');
        expect(
          tester.getSize(buttons.at(1)).width,
          tester.getSize(buttons.at(0)).width,
        );
        await tester.tap(buttons.at(1));
        await tester.tap(buttons.at(0));
      },
    );
    expect(primaryTaps, ComponentLayout.all.length);
    expect(secondaryTaps, ComponentLayout.all.length);
  });

  testWidgets('is centred: bubble, title and body share the centre line in '
      'en and ar', (tester) async {
    await forEachLayout(
      tester,
      (context) => _state(context, key: _state0, long: true),
      (_) {
        final centre = tester.getCenter(find.byKey(_state0)).dx;
        for (final part in [
          _in(_state0, find.byType(IconBubble)),
          _textIn(_state0, 0),
          _textIn(_state0, 1),
        ]) {
          expect(
            tester.getCenter(part).dx,
            moreOrLessEquals(centre, epsilon: 0.01),
          );
        }
      },
    );
  });

  for (final actions in [0, 1, 2]) {
    testWidgets('long texts with $actions actions: no overflow, 48 tap '
        'targets', (tester) async {
      await forEachLayout(
        tester,
        (context) => _state(
          context,
          key: _state0,
          actions: actions,
          long: true,
          tone: AppEmptyTone.neutral,
        ),
        (_) {
          expectNoOverflow(tester);
          if (actions > 0) {
            expectMinTapTarget(tester, find.byType(InteractiveSurface));
          }
          expect(find.byType(AppButton), findsNWidgets(actions));
        },
      );
    });
  }

  testWidgets('semantics: the title is a header and the bubble is silent', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _state(context, key: _state0), (
      _,
    ) {
      expect(
        tester.getSemantics(_textIn(_state0, 0)),
        containsSemantics(isHeader: true),
      );
      final bubble = _in(_state0, find.byType(IconBubble));
      expect(
        find.descendant(of: bubble, matching: find.byType(ExcludeSemantics)),
        findsWidgets,
      );
      expect(
        tester
            .widget<ExcludeSemantics>(
              find
                  .descendant(
                    of: bubble,
                    matching: find.byType(ExcludeSemantics),
                  )
                  .first,
            )
            .excluding,
        isTrue,
      );
    });
  });

  group('asserts', () {
    // Not const, so the asserts run when the test does.
    AppEmptyState build({
      String? primaryLabel,
      VoidCallback? onPrimary,
      String? secondaryLabel,
      VoidCallback? onSecondary,
    }) => AppEmptyState(
      icon: AppIcons.heart,
      title: 'Title',
      body: 'Body',
      primaryLabel: primaryLabel,
      onPrimary: onPrimary,
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
    );

    void noop() {}

    test('a primary label needs its callback, and the reverse', () {
      expect(() => build(primaryLabel: 'Go'), throwsAssertionError);
      expect(() => build(onPrimary: noop), throwsAssertionError);
    });

    test('a secondary label needs its callback, and the reverse', () {
      expect(
        () => build(
          primaryLabel: 'Go',
          onPrimary: noop,
          secondaryLabel: 'Other',
        ),
        throwsAssertionError,
      );
      expect(
        () => build(primaryLabel: 'Go', onPrimary: noop, onSecondary: noop),
        throwsAssertionError,
      );
    });

    test('a secondary action needs a primary action', () {
      expect(
        () => build(secondaryLabel: 'Other', onSecondary: noop),
        throwsAssertionError,
      );
    });

    test('0, 1 and 2 well-formed actions are accepted', () {
      expect(build, returnsNormally);
      expect(() => build(primaryLabel: 'Go', onPrimary: noop), returnsNormally);
      expect(
        () => build(
          primaryLabel: 'Go',
          onPrimary: noop,
          secondaryLabel: 'Other',
          onSecondary: noop,
        ),
        returnsNormally,
      );
    });
  });
}
