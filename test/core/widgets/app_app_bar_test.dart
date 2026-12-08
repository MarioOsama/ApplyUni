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
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_large.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/modal_bar_layout.dart';
import 'package:apply_uni_app/core/widgets/src/nav_action_link.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bar_frame.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bell_button.dart';
import 'package:apply_uni_app/core/widgets/src/nav_title_block.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import 'app_app_bar_helpers.dart';

// Tests for the shared frame (all four framed variants) and for the large
// variant. Root, back, modal and hero have their own files.

typedef _Text = ({String title, String subtitle, String trailing});

const _short = <String, _Text>{
  'en': (title: 'Saved', subtitle: 'Your shortlist', trailing: '28'),
  'ar': (title: 'المحفوظات', subtitle: 'قائمتك المختصرة', trailing: '28'),
};

const _long = <String, _Text>{
  'en': (
    title:
        'Applications you started for the September and January intakes '
        'this year',
    subtitle:
        'Track every application, the documents still missing, and the '
        'replies from each university in one place',
    trailing: '12,345',
  ),
  'ar': (
    title: 'الطلبات التي بدأتها لمواعيد القبول في سبتمبر ويناير هذا العام',
    subtitle:
        'تابع كل طلب والمستندات التي ما زالت ناقصة وردود كل جامعة في مكان '
        'واحد',
    trailing: '12,345',
  ),
};

_Text _text(BuildContext context, Map<String, _Text> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

/// The four variants drawn in the white frame, with their design padding:
/// (top below the inset, sides, bottom).
enum _Framed { root, large, back, modal }

(double, double, double) _padding(_Framed variant) => switch (variant) {
  _Framed.root => (AppSizes.navTopRoot, AppSpacing.s20, AppSpacing.s20),
  _Framed.large => (AppSizes.navTopRoot, AppSpacing.s20, AppSpacing.s16),
  _Framed.back => (AppSizes.navTopSub, AppSpacing.s16, AppSpacing.s14),
  _Framed.modal => (AppSizes.navTopSub, AppSpacing.s16, AppSpacing.s12),
};

Widget _framed(BuildContext context, _Framed variant) {
  final s = _text(context, _short);
  return switch (variant) {
    _Framed.root => AppAppBar.root(
      key: appBarKey,
      title: s.title,
      languageLabel: 'EN · ع',
      hasUnread: true,
      onBell: () {},
      onLanguage: () {},
    ),
    _Framed.large => AppAppBar.large(
      key: appBarKey,
      title: s.title,
      onBell: () {},
    ),
    _Framed.back => AppAppBar.back(
      key: appBarKey,
      title: s.title,
      onBack: () {},
    ),
    _Framed.modal => AppAppBar.modal(
      key: appBarKey,
      title: s.title,
      onBack: () {},
    ),
  };
}

Widget _large(
  BuildContext context, {
  Map<String, _Text> samples = _short,
  bool subtitle = true,
  VoidCallback? onBell,
  int? unreadCount,
  int? maxCount,
}) {
  final s = _text(context, samples);
  return AppAppBar.large(
    key: appBarKey,
    title: s.title,
    subtitle: subtitle ? s.subtitle : null,
    onBell: onBell,
    unreadCount: unreadCount,
    // Null leaves the component's own default, so the default is tested.
    maxCount: maxCount ?? AppBarLarge.defaultMaxCount,
  );
}

Finder get _bell => inBar(find.byType(NavBellButton));
Finder get _bellSurface => surfaceOf(inBar(find.byIcon(AppIcons.bell)));

/// The bell's count text, if any.
Finder get _badgeText =>
    find.descendant(of: _bell, matching: find.byType(Text));

/// The bell's count pill: the box holding the count text.
Finder _badge() =>
    find.ancestor(of: _badgeText, matching: find.byType(Container)).first;

void main() {
  group('frame', () {
    testWidgets('white, a Line hairline below, and the variant padding', (
      tester,
    ) async {
      for (final variant in _Framed.values) {
        await forEachLayout(tester, (c) => _framed(c, variant), (layout) {
          expectNoOverflow(tester);
          final box = frameBox(tester);
          final decoration = box.decoration! as BoxDecoration;
          expect(decoration.color, AppColors.white, reason: '$variant');
          expect(
            decoration.border,
            Border(
              bottom: BorderSide(
                color: AppColors.line,
                width: AppStrokes.hairline,
              ),
            ),
            reason: '$variant',
          );
          final (top, sides, bottom) = _padding(variant);
          expect(
            box.padding,
            EdgeInsetsDirectional.only(
              top: top,
              start: sides,
              end: sides,
              bottom: bottom,
            ),
            reason: '$variant',
          );
          // Full width, whatever its content.
          expect(frameRect(tester).width, layout.size.width);
        }, gutter: false);
      }
    });

    testWidgets('sets dark status-bar icons and leaves the navigation bar', (
      tester,
    ) async {
      for (final variant in _Framed.values) {
        await forEachLayout(
          tester,
          (c) => _framed(c, variant),
          (layout) => expectStatusBarOnly(
            statusBarStyle(tester),
            Brightness.dark,
          ),
          gutter: false,
        );
      }
    });

    testWidgets('paints white through the top inset and pads below it', (
      tester,
    ) async {
      for (final locale in ComponentLayout.locales) {
        for (final variant in _Framed.values) {
          await pumpWithTopInset(
            tester,
            (c) => _framed(c, variant),
            locale: locale,
          );
          final reason = '$locale $variant';
          // The white box starts at the very top of the screen.
          expect(frameRect(tester).top, 0, reason: reason);
          final (top, _, _) = _padding(variant);
          final padding = frameBox(tester).padding! as EdgeInsetsDirectional;
          expect(padding.top, statusBarInset + top, reason: reason);
          // The content really starts below the inset.
          final content = find
              .descendant(
                of: inBar(find.byType(NavBarFrame)),
                // The variant's top layout: a Row or Column (byType matches
                // the exact type only), or the modal's own layout.
                matching: find.byWidgetPredicate(
                  (w) => w is Flex || w is ModalBarLayout,
                ),
              )
              .first;
          expect(
            tester.getTopLeft(content).dy,
            moreOrLessEquals(statusBarInset + top),
            reason: reason,
          );
        }
      }
    });
  });

  group('large', () {
    testWidgets('titleL ink title, navSubtitle slate subtitle, a 44 Ghost '
        'bell aligned to the bottom of the title block', (tester) async {
      await forEachLayout(tester, (c) => _large(c, onBell: () {}), (layout) {
        expectNoOverflow(tester);
        final context = barContext(tester);
        final text = context.appText;
        final colors = context.appColors;
        final s = _short[layout.locale.languageCode]!;
        expect(
          tester.widget<Text>(inBar(find.text(s.title))).style,
          text.titleL.copyWith(color: colors.textPrimary),
        );
        expect(
          tester.widget<Text>(inBar(find.text(s.subtitle))).style,
          text.navSubtitle.copyWith(color: colors.textSecondary),
        );
        expect(colors.textSecondary, AppColors.slate);

        final circle = find.descendant(
          of: _bell,
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).color == AppColors.ghost,
          ),
        );
        expect(tester.getSize(circle), Size.square(AppSizes.floatingButton));
        expect(
          (tester.widget<DecoratedBox>(circle).decoration as BoxDecoration)
              .shape,
          BoxShape.circle,
        );
        final glyph = tester.widget<Icon>(inBar(find.byIcon(AppIcons.bell)));
        expect(glyph.size, AppIconSizes.rowLarge);
        expect(glyph.color, AppColors.navy);
        // The bell sits at the bottom of the title block, at the end.
        expect(
          tester.getBottomLeft(_bellSurface).dy,
          moreOrLessEquals(
            tester.getBottomLeft(inBar(find.byType(NavTitleBlock))).dy,
          ),
        );
        final bar = frameRect(tester);
        final bell = tester.getRect(_bellSurface);
        // The title block takes the rest, s8 short of the bell.
        final block = tester.getRect(inBar(find.byType(NavTitleBlock)));
        if (isRtl(layout)) {
          expect(bell.left, moreOrLessEquals(bar.left + AppSpacing.s20));
          expect(block.left, moreOrLessEquals(bell.right + AppSpacing.s8));
        } else {
          expect(bell.right, moreOrLessEquals(bar.right - AppSpacing.s20));
          expect(block.right, moreOrLessEquals(bell.left - AppSpacing.s8));
        }
        expectMinTapTarget(tester, _bellSurface);
      }, gutter: false);
    });

    testWidgets("an action link ends the bar (spec 006, F.2's Cancel): "
        'Raspberry Deep, a 48 target, and it calls onAction', (tester) async {
      var taps = 0;
      await forEachLayout(
        tester,
        (c) => AppAppBar.large(
          key: appBarKey,
          title: _text(c, _short).title,
          subtitle: _text(c, _short).subtitle,
          actionLabel: 'Cancel',
          onAction: () => taps++,
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(_bell, findsNothing);
          final link = inBar(find.text('Cancel'));
          expect(
            tester.widget<Text>(link).style?.color,
            AppColors.raspberryDeep,
          );
          expectMinTapTarget(tester, inBar(find.byType(NavActionLink)));
          final bar = frameRect(tester);
          final rect = tester.getRect(link);
          // At the end of the bar, as the bell would be.
          if (isRtl(layout)) {
            expect(rect.left, lessThan(bar.left + AppSpacing.s20 + 48));
          } else {
            expect(rect.right, greaterThan(bar.right - AppSpacing.s20 - 48));
          }
          final before = taps;
          tester.widget<NavActionLink>(find.byType(NavActionLink)).onTap!();
          expect(taps, before + 1);
        },
        gutter: false,
      );
    });

    testWidgets('an action link without onAction is disabled', (tester) async {
      await forEachLayout(
        tester,
        (c) => AppAppBar.large(
          key: appBarKey,
          title: _text(c, _short).title,
          actionLabel: 'Cancel',
        ),
        (_) => expect(
          tester.widget<NavActionLink>(find.byType(NavActionLink)).onTap,
          isNull,
        ),
        gutter: false,
      );
    });

    test('a bell and an action link together are refused', () {
      expect(
        () => AppAppBar.large(
          title: 'Saved',
          onBell: () {},
          actionLabel: 'Cancel',
        ),
        throwsAssertionError,
      );
    });

    testWidgets('no bell without onBell, and no subtitle without one', (
      tester,
    ) async {
      await forEachLayout(tester, (c) => _large(c, subtitle: false), (layout) {
        expect(_bell, findsNothing);
        final s = _short[layout.locale.languageCode]!;
        expect(inBar(find.text(s.subtitle)), findsNothing);
      }, gutter: false);
    });

    testWidgets('no count: no badge, announced as Notifications', (
      tester,
    ) async {
      for (final count in [null, 0]) {
        await forEachLayout(
          tester,
          (c) => _large(c, onBell: () {}, unreadCount: count),
          (layout) {
            expect(_badgeText, findsNothing, reason: '$count');
            expectLocalizedLabel(
              tester,
              _bellSurface,
              en: AppLocalizationsEn().notificationsLabel,
              ar: AppLocalizationsAr().notificationsLabel,
            );
            expectEnabled(tester, _bellSurface);
          },
          gutter: false,
        );
      }
    });

    testWidgets('the badge prints the count, "99+" above 99, and the label '
        'carries the real count', (tester) async {
      for (final (count, shown) in [(1, '1'), (99, '99'), (100, '99+')]) {
        await forEachLayout(
          tester,
          (c) => _large(c, onBell: () {}, unreadCount: count),
          (layout) {
            expectNoOverflow(tester);
            final text = tester.widget<Text>(inBar(find.text(shown)));
            expect(
              text.style,
              barContext(
                tester,
              ).appText.bellCount.copyWith(color: AppColors.white),
            );
            // Never mirrored: "99+" must not read "+99" in Arabic.
            expect(text.textDirection, TextDirection.ltr);
            expectLocalizedLabel(
              tester,
              _bellSurface,
              en: AppLocalizationsEn().notificationsUnreadCount(count),
              ar: AppLocalizationsAr().notificationsUnreadCount(count),
            );
          },
          gutter: false,
        );
      }
    });

    testWidgets('maxCount caps the badge: 9 prints "9", 12 prints "9+", and '
        'the label keeps the real count', (tester) async {
      for (final (count, shown) in [(9, '9'), (12, '9+'), (120, '9+')]) {
        await forEachLayout(
          tester,
          (c) => _large(c, onBell: () {}, unreadCount: count, maxCount: 9),
          (layout) {
            expectNoOverflow(tester);
            expect(inBar(find.text(shown)), findsOneWidget, reason: '$count');
            expectLocalizedLabel(
              tester,
              _bellSurface,
              en: AppLocalizationsEn().notificationsUnreadCount(count),
              ar: AppLocalizationsAr().notificationsUnreadCount(count),
            );
          },
          gutter: false,
        );
      }
    });

    testWidgets('the default cap is 99: 120 prints "99+" with no maxCount', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (c) => AppAppBar.large(
          key: appBarKey,
          title: 'Title',
          onBell: () {},
          unreadCount: 120,
        ),
        (layout) {
          expect(inBar(find.text('99+')), findsOneWidget);
          expectLocalizedLabel(
            tester,
            _bellSurface,
            en: AppLocalizationsEn().notificationsUnreadCount(120),
            ar: AppLocalizationsAr().notificationsUnreadCount(120),
          );
        },
        gutter: false,
      );
    });

    testWidgets('the badge: a Raspberry Deep pill, at least bellBadge, s4 '
        'side padding, top s4 / end s2 on the bell', (tester) async {
      await forEachLayout(
        tester,
        (c) => _large(c, onBell: () {}, unreadCount: 7),
        (
          layout,
        ) {
          final badge = tester.widget<Container>(_badge());
          expect(
            badge.constraints,
            BoxConstraints(
              minWidth: AppSizes.bellBadge,
              minHeight: AppSizes.bellBadge,
            ),
          );
          expect(
            badge.padding,
            EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s4),
          );
          expect(
            badge.decoration,
            const BoxDecoration(
              color: AppColors.raspberryDeep,
              borderRadius: AppRadii.pillBorder,
            ),
          );
          final position = tester.widget<PositionedDirectional>(
            find.ancestor(
              of: _badge(),
              matching: find.byType(PositionedDirectional),
            ),
          );
          expect(position.top, AppSpacing.s4);
          expect(position.end, AppSpacing.s2);
          // The end side mirrors: right in English, left in Arabic.
          final circle = tester.getRect(
            find.descendant(of: _bell, matching: find.byType(SizedBox)).first,
          );
          final rect = tester.getRect(_badge());
          if (isRtl(layout)) {
            expect(rect.left, moreOrLessEquals(circle.left + AppSpacing.s2));
          } else {
            expect(rect.right, moreOrLessEquals(circle.right - AppSpacing.s2));
          }
        },
        gutter: false,
      );
    });

    testWidgets('the bell calls onBell, presses and shows focus', (
      tester,
    ) async {
      var taps = 0;
      await pumpComponent(
        tester,
        (c) => _large(c, onBell: () => taps++),
        gutter: false,
      );
      expect(overlayOf(tester, _bellSurface).color, isNull);
      await tester.tap(_bellSurface);
      expect(taps, 1);

      await forEachLayout(
        tester,
        (c) => ForcedInteractionState(
          states: const {WidgetState.pressed, WidgetState.focused},
          child: _large(c, onBell: () {}),
        ),
        (layout) {
          final overlay = overlayOf(tester, _bellSurface);
          expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
          expect(overlay.shape, const CircleBorder());
          expectFocusRing(tester, _bellSurface);
        },
        gutter: false,
      );
    });

    testWidgets('long title and subtitle wrap without overflow', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (c) => _large(c, samples: _long, onBell: () {}, unreadCount: 1000),
        (layout) {
          expectNoOverflow(tester);
          expectMinTapTarget(tester, _bellSurface);
          // The title never runs under the bell.
          final title = tester.getRect(inBar(find.byType(NavTitleBlock)));
          final bell = tester.getRect(_bellSurface);
          expect(
            isRtl(layout) ? title.left >= bell.right : title.right <= bell.left,
            isTrue,
          );
        },
        gutter: false,
      );
    });
  });
}
