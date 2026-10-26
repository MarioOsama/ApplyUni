import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_tab_bar.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// The home-indicator inset of the design frame (iPhone 16 Pro).
const double _homeInset = 34;

const List<IconData> _icons = [
  AppIcons.compass,
  AppIcons.heart,
  AppIcons.fileText,
  AppIcons.circleUser,
];

List<String> _labels(AppLocalizations l10n) => [
  l10n.tabExplore,
  l10n.tabSaved,
  l10n.tabApplications,
  l10n.tabProfile,
];

/// Far longer than an 84-wide item, to force the ellipsis.
const _long = {
  'en': 'Applications and documents waiting for review',
  'ar': 'الطلبات والمستندات التي تنتظر المراجعة والتدقيق',
};

/// The shell's four tabs, labelled in the active language (or with a long
/// sample when [long]).
List<AppTabItem> _items(BuildContext context, {bool long = false}) {
  final labels = _labels(context.l10n);
  final language = Localizations.localeOf(context).languageCode;
  return [
    for (var i = 0; i < _icons.length; i++)
      AppTabItem(icon: _icons[i], label: long ? _long[language]! : labels[i]),
  ];
}

/// Reports [inset] as the bottom safe area to [child]. The harness's
/// `SafeArea` strips the real one, so the bar would otherwise see 0.
Widget _withInset(BuildContext context, double inset, Widget child) =>
    MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: EdgeInsets.only(bottom: inset),
        viewPadding: EdgeInsets.only(bottom: inset),
      ),
      child: child,
    );

WidgetBuilder _bar({
  int current = 0,
  double inset = 0,
  bool long = false,
  ValueChanged<int>? onTap,
  Set<WidgetState>? forced,
}) => (context) {
  Widget bar = AppTabBar(
    currentIndex: current,
    onTap: onTap ?? (_) {},
    items: _items(context, long: long),
  );
  if (forced != null) bar = ForcedInteractionState(states: forced, child: bar);
  return _withInset(context, inset, bar);
};

Finder get _surfaces => find.descendant(
  of: find.byType(AppTabBar),
  matching: find.byType(InteractiveSurface),
);

Finder _inItem(int i, Finder matching) =>
    find.descendant(of: _surfaces.at(i), matching: matching);

/// The bar's own white box (the surfaces only add `ShapeDecoration`s).
Finder get _barBox => find
    .descendant(
      of: find.byType(AppTabBar),
      matching: find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.decoration is BoxDecoration,
      ),
    )
    .first;

bool _isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

void main() {
  for (var current = 0; current < _icons.length; current++) {
    testWidgets('tab $current selected: white bar with a top Line hairline; '
        'items $current Raspberry Deep / tabActive, the rest Slate / tab', (
      tester,
    ) async {
      await forEachLayout(tester, _bar(current: current), gutter: false, (
        layout,
      ) {
        expectNoOverflow(tester);
        final decoration =
            tester.widget<DecoratedBox>(_barBox).decoration as BoxDecoration;
        expect(decoration.color, AppColors.white);
        expect(
          decoration.border,
          Border(
            top: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
          ),
        );

        final text = tester.element(find.byType(AppTabBar)).appText;
        final labels = _labels(tester.element(find.byType(AppTabBar)).l10n);
        final barTop = tester.getTopLeft(find.byType(AppTabBar)).dy;
        expect(_surfaces, findsNWidgets(_icons.length));
        for (var i = 0; i < _icons.length; i++) {
          final reason = 'item $i';
          final selected = i == current;
          final color = selected ? AppColors.raspberryDeep : AppColors.slate;
          expect(
            tester.getSize(_surfaces.at(i)).width,
            moreOrLessEquals(AppSizes.tabItemWidth),
            reason: reason,
          );

          final icon = tester.widget<Icon>(_inItem(i, find.byType(Icon)));
          expect(icon.icon, _icons[i], reason: reason);
          expect(icon.size, AppIconSizes.tab, reason: reason);
          expect(icon.color, color, reason: reason);
          // Below the hairline and the s8 top padding, as in the export.
          expect(
            tester.getTopLeft(_inItem(i, find.byType(Icon))).dy - barTop,
            moreOrLessEquals(AppStrokes.hairline + AppSpacing.s8),
            reason: reason,
          );

          final label = tester.widget<Text>(_inItem(i, find.byType(Text)));
          expect(label.data, labels[i], reason: reason);
          expect(
            label.style,
            (selected ? text.tabActive : text.tab).copyWith(color: color),
            reason: reason,
          );
          expect(label.maxLines, 1, reason: reason);
          expect(label.overflow, TextOverflow.ellipsis, reason: reason);
        }
      });
    });
  }

  testWidgets('owns the bottom inset: at least tabBarContent + inset tall, '
      'exactly the inset taller than with none, items above it', (
    tester,
  ) async {
    final heights = <ComponentLayout, double>{};
    for (final inset in [0.0, _homeInset]) {
      await forEachLayout(tester, _bar(inset: inset), gutter: false, (
        layout,
      ) {
        expectNoOverflow(tester);
        final bar = tester.getRect(find.byType(AppTabBar));
        expect(
          bar.height,
          greaterThanOrEqualTo(
            AppSizes.tabBarContent + inset,
          ),
        );
        // The white box is the whole bar, so it runs under the indicator.
        expect(tester.getRect(_barBox), bar);
        for (var i = 0; i < _icons.length; i++) {
          expect(
            tester.getRect(_surfaces.at(i)).bottom,
            moreOrLessEquals(bar.bottom - inset),
            reason: 'item $i ends where the inset begins',
          );
        }
        if (inset == 0) {
          heights[layout] = bar.height;
        } else {
          expect(bar.height - heights[layout]!, moreOrLessEquals(inset));
        }
      });
    }
    expect(heights, hasLength(ComponentLayout.all.length));
  });

  testWidgets('items are spread as space-around, and in ar the first item '
      'is the rightmost', (tester) async {
    await forEachLayout(tester, _bar(), gutter: false, (layout) {
      final width = tester.getSize(find.byType(AppTabBar)).width;
      final slot = width / _icons.length;
      for (var i = 0; i < _icons.length; i++) {
        final ltrCentre = slot * (i + 0.5);
        expect(
          tester.getCenter(_surfaces.at(i)).dx,
          moreOrLessEquals(_isRtl(layout) ? width - ltrCentre : ltrCentre),
          reason: 'item $i',
        );
      }
      final first = tester.getCenter(_surfaces.first).dx;
      final last = tester.getCenter(_surfaces.last).dx;
      expect(_isRtl(layout) ? first > last : first < last, isTrue);
    });
  });

  testWidgets('long labels stay on one line and end in an ellipsis, with no '
      'overflow', (tester) async {
    await forEachLayout(
      tester,
      _bar(long: true, inset: _homeInset),
      gutter: false,
      (
        layout,
      ) {
        expectNoOverflow(tester);
        for (var i = 0; i < _icons.length; i++) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: _inItem(i, find.byType(Text)),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.didExceedMaxLines, isTrue, reason: 'item $i');
          expect(
            tester.getSize(_surfaces.at(i)).width,
            moreOrLessEquals(AppSizes.tabItemWidth),
            reason: 'item $i keeps its width',
          );
        }
      },
    );
  });

  testWidgets('every item takes taps across at least 48', (tester) async {
    await forEachLayout(tester, _bar(), gutter: false, (_) {
      expectMinTapTarget(tester, _surfaces);
    });
  });

  testWidgets('tapping an item reports its index, the current one included '
      '(re-tap returns the tab to its root)', (tester) async {
    for (final locale in ComponentLayout.locales) {
      final tapped = <int>[];
      await pumpComponent(
        tester,
        _bar(current: 2, onTap: tapped.add),
        locale: locale,
        gutter: false,
      );
      for (var i = 0; i < _icons.length; i++) {
        await tester.tap(_surfaces.at(i));
      }
      expect(tapped, [0, 1, 2, 3], reason: '$locale');
    }
  });

  testWidgets('each item announces its localized label as a selectable '
      'button, only the current one selected', (tester) async {
    final en = _labels(AppLocalizationsEn());
    final ar = _labels(AppLocalizationsAr());
    await forEachLayout(tester, _bar(current: 1), gutter: false, (_) {
      for (var i = 0; i < _icons.length; i++) {
        expectLocalizedLabel(tester, _surfaces.at(i), en: en[i], ar: ar[i]);
        expect(
          tester.getSemantics(_surfaces.at(i)),
          containsSemantics(
            isButton: true,
            hasSelectedState: true,
            isSelected: i == 1,
            // Tabs are never disabled; the current one still takes taps.
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
          reason: 'item $i',
        );
      }
    });
  });

  testWidgets('pressed: the light navy overlay on every item, clipped to the '
      'bubble radius; none at rest', (tester) async {
    await forEachLayout(
      tester,
      _bar(forced: const {WidgetState.pressed}),
      gutter: false,
      (_) {
        for (var i = 0; i < _icons.length; i++) {
          final overlay = _overlay(tester, i);
          expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
          expect(
            overlay.shape,
            RoundedRectangleBorder(borderRadius: AppRadii.bubbleBorder),
          );
        }
      },
    );
    await pumpComponent(tester, _bar(), gutter: false);
    for (var i = 0; i < _icons.length; i++) {
      expect(_overlay(tester, i).color, isNull, reason: 'item $i');
    }
  });

  testWidgets('focused: a navy ring of focusRingWidth, focusRingGap inside '
      'the item', (tester) async {
    await forEachLayout(
      tester,
      _bar(forced: const {WidgetState.focused}),
      gutter: false,
      (_) {
        for (var i = 0; i < _icons.length; i++) {
          final ring = _inItem(i, find.byType(PositionedDirectional));
          expect(ring, findsOneWidget, reason: 'item $i');
          expect(
            tester.getRect(ring),
            rectMoreOrLessEquals(
              tester
                  .getRect(_surfaces.at(i))
                  .deflate(AppStateTokens.focusRingGap),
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
          expect(shape, isA<RoundedRectangleBorder>());
          final side = (shape as RoundedRectangleBorder).side;
          expect(side.width, AppStateTokens.focusRingWidth);
          expect(side.color, AppColors.navy);
        }
      },
    );
  });

  test('AppTabItem is a value', () {
    const a = AppTabItem(icon: AppIcons.heart, label: 'Saved');
    expect(a, const AppTabItem(icon: AppIcons.heart, label: 'Saved'));
    expect(a, isNot(const AppTabItem(icon: AppIcons.heart, label: 'Other')));
    expect(a, isNot(const AppTabItem(icon: AppIcons.compass, label: 'Saved')));
    expect(
      a.hashCode,
      const AppTabItem(icon: AppIcons.heart, label: 'Saved').hashCode,
    );
  });
}

ShapeDecoration _overlay(WidgetTester tester, int i) {
  final box = tester.widget<DecoratedBox>(
    _inItem(
      i,
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground,
      ),
    ),
  );
  return box.decoration as ShapeDecoration;
}
