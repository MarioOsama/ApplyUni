import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_large.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bell_button.dart';
import 'package:apply_uni_app/core/widgets/src/nav_title_block.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import 'app_app_bar_helpers.dart';

typedef _Text = ({String title, String subtitle, String language});

/// The export's copy; its language label flips with the language.
const _short = <String, _Text>{
  'en': (
    title: 'Find your programme',
    subtitle: 'Pick a field, then a level.',
    language: 'EN · ع',
  ),
  'ar': (
    title: 'ابحث عن برنامجك',
    subtitle: 'اختر مجالاً ثم مستوى.',
    language: 'ع · EN',
  ),
};

const _long = <String, _Text>{
  'en': (
    title:
        'Find the programme that fits your goals, your budget and the '
        'intake you want',
    subtitle:
        'Pick a field of study first, then a level, then compare the '
        'universities that offer it side by side',
    language: 'English · العربية · Switch the language',
  ),
  'ar': (
    title:
        'ابحث عن البرنامج الذي يناسب أهدافك وميزانيتك وموعد القبول الذي تريده',
    subtitle:
        'اختر مجال الدراسة أولاً ثم المستوى، ثم قارن الجامعات التي تقدمه '
        'جنباً إلى جنب',
    language: 'العربية · English · تبديل اللغة',
  ),
};

Widget _root(
  BuildContext context, {
  Map<String, _Text> samples = _short,
  bool subtitle = true,
  bool hasUnread = true,
  int? unreadCount,
  int? maxCount,
  VoidCallback? onLanguage,
  VoidCallback? onBell,
}) {
  final s = samples[Localizations.localeOf(context).languageCode]!;
  return AppAppBar.root(
    key: appBarKey,
    title: s.title,
    subtitle: subtitle ? s.subtitle : null,
    languageLabel: s.language,
    hasUnread: hasUnread,
    unreadCount: unreadCount,
    maxCount: maxCount ?? AppBarLarge.defaultMaxCount,
    onLanguage: onLanguage,
    onBell: onBell,
  );
}

Widget _enabled(BuildContext context, {Map<String, _Text> samples = _short}) =>
    _root(context, samples: samples, onLanguage: () {}, onBell: () {});

Finder get _logo => inBar(find.byType(AppImage));
Finder get _bell => inBar(find.byType(NavBellButton));
Finder get _bellSurface => surfaceOf(inBar(find.byIcon(AppIcons.bell)));
Finder _toggleText(String label) => inBar(find.text(label));
Finder _toggleSurface(String label) => surfaceOf(_toggleText(label));

/// The pill's box: the nearest Container around the label.
Finder _toggleBox(String label) => find
    .ancestor(of: _toggleText(label), matching: find.byType(Container))
    .first;

/// The unread dot: the bell's only PositionedDirectional that isn't the
/// focus ring.
Finder get _dot => find.descendant(
  of: _bell,
  matching: find.byWidgetPredicate(
    (w) => w is PositionedDirectional && w.child is! IgnorePointer,
  ),
);

/// The bell's count text, if any.
Finder get _badgeText =>
    find.descendant(of: _bell, matching: find.byType(Text));

_Text _sample(ComponentLayout layout, [Map<String, _Text> s = _short]) =>
    s[layout.locale.languageCode]!;

void main() {
  testWidgets('the logo: the bundled asset at 140 x 49, contained, announced '
      'as the app name, at the start', (tester) async {
    await forEachLayout(tester, _enabled, (layout) {
      expectNoOverflow(tester);
      final logo = tester.widget<AppImage>(_logo);
      expect(
        logo.image,
        const AssetImage('assets/images/brand/applyuni_logo_fullcolour.png'),
      );
      expect(logo.width, AppSizes.navLogoWidth);
      expect(logo.height, AppSizes.navLogoHeight);
      expect(logo.fit, BoxFit.contain);
      expect(
        logo.semanticLabel,
        isRtl(layout)
            ? AppLocalizationsAr().appTitle
            : AppLocalizationsEn().appTitle,
      );
      final bar = frameRect(tester);
      final rect = tester.getRect(_logo);
      if (isRtl(layout)) {
        expect(rect.right, moreOrLessEquals(bar.right - AppSpacing.s20));
      } else {
        expect(rect.left, moreOrLessEquals(bar.left + AppSpacing.s20));
      }
    }, gutter: false);
  });

  testWidgets('the language toggle: a chipSm Line pill, s12 sides, a navy '
      'label, a 48 hit area, announced as Switch language', (tester) async {
    await forEachLayout(tester, _enabled, (layout) {
      final s = _sample(layout);
      final box = tester.widget<Container>(_toggleBox(s.language));
      expect(box.constraints, BoxConstraints(minHeight: AppSizes.chipSm));
      expect(
        box.padding,
        EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s12),
      );
      expect(
        box.decoration,
        BoxDecoration(
          borderRadius: AppRadii.pillBorder,
          border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        ),
      );
      // Drawn chipSm tall; a large text scale grows it rather than
      // clipping the label.
      final height = tester.getSize(_toggleBox(s.language)).height;
      if (layout.textScale == 1) {
        expect(height, moreOrLessEquals(AppSizes.chipSm));
      } else {
        expect(height, greaterThanOrEqualTo(AppSizes.chipSm));
      }
      expect(
        tester.widget<Text>(_toggleText(s.language)).style,
        barContext(tester).appText.label.copyWith(color: AppColors.navy),
      );
      expectMinTapTarget(tester, _toggleSurface(s.language));
      // The label is the visual cue; only "Switch language" is announced.
      expectLocalizedLabel(
        tester,
        _toggleSurface(s.language),
        en: AppLocalizationsEn().switchLanguageLabel,
        ar: AppLocalizationsAr().switchLanguageLabel,
      );
      expectEnabled(tester, _toggleSurface(s.language));
    }, gutter: false);
  });

  testWidgets('the toggle and bell sit s8 apart at the end', (tester) async {
    await forEachLayout(tester, _enabled, (layout) {
      final bar = frameRect(tester);
      final toggle = tester.getRect(_toggleSurface(_sample(layout).language));
      final bell = tester.getRect(_bellSurface);
      if (isRtl(layout)) {
        expect(bell.left, moreOrLessEquals(bar.left + AppSpacing.s20));
        expect(toggle.left, moreOrLessEquals(bell.right + AppSpacing.s8));
      } else {
        expect(bell.right, moreOrLessEquals(bar.right - AppSpacing.s20));
        expect(toggle.right, moreOrLessEquals(bell.left - AppSpacing.s8));
      }
      expectMinTapTarget(tester, _bellSurface);
    }, gutter: false);
  });

  testWidgets('unread: a Raspberry dot with a dotRing Ghost ring outside its '
      'fill, top s8 / end s10, announced as unread', (tester) async {
    await forEachLayout(tester, _enabled, (layout) {
      final position = tester.widget<PositionedDirectional>(_dot);
      expect(position.top, AppSpacing.s8);
      expect(position.end, AppSpacing.s10);
      final ring = AppStrokes.dotRing;
      final box = find.descendant(of: _dot, matching: find.byType(SizedBox));
      // The ring sits outside the 9 fill, as the export's content-box.
      expect(tester.getSize(box), Size.square(AppSizes.unreadDot + 2 * ring));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: _dot,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, AppColors.raspberry);
      expect(decoration.shape, BoxShape.circle);
      expect(
        decoration.border,
        Border.all(color: AppColors.ghost, width: ring),
      );
      // End mirrors: right in English, left in Arabic.
      final circle = tester.getRect(
        find.descendant(of: _bell, matching: find.byType(SizedBox)).first,
      );
      final dot = tester.getRect(_dot);
      expect(dot.top, moreOrLessEquals(circle.top + AppSpacing.s8));
      if (isRtl(layout)) {
        expect(dot.left, moreOrLessEquals(circle.left + AppSpacing.s10));
      } else {
        expect(dot.right, moreOrLessEquals(circle.right - AppSpacing.s10));
      }
      expectLocalizedLabel(
        tester,
        _bellSurface,
        en: AppLocalizationsEn().notificationsUnreadLabel,
        ar: AppLocalizationsAr().notificationsUnreadLabel,
      );
    }, gutter: false);
  });

  testWidgets('nothing unread: no dot, announced as Notifications', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (c) => _root(c, hasUnread: false, onBell: () {}),
      (layout) {
        expect(_dot, findsNothing);
        expectLocalizedLabel(
          tester,
          _bellSurface,
          en: AppLocalizationsEn().notificationsLabel,
          ar: AppLocalizationsAr().notificationsLabel,
        );
      },
      gutter: false,
    );
  });

  testWidgets('a count (spec 008 N.5): the number replaces the dot; "9+" above '
      'maxCount; the label keeps the real count', (tester) async {
    for (final (count, max, shown) in [
      (3, 9, '3'),
      (9, 9, '9'),
      (12, 9, '9+'),
      (120, 99, '99+'),
    ]) {
      await forEachLayout(
        tester,
        (c) => _root(
          c,
          // The dot is asked for too: the count wins.
          onBell: () {},
          unreadCount: count,
          maxCount: max,
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(_badgeText, findsOneWidget, reason: '$count');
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

  testWidgets('a count of 0 or none shows no badge; the dot still follows '
      'hasUnread', (tester) async {
    for (final count in [null, 0, -1]) {
      await forEachLayout(
        tester,
        (c) => _root(c, hasUnread: false, onBell: () {}, unreadCount: count),
        (layout) {
          expect(_badgeText, findsNothing, reason: '$count');
          expect(_dot, findsNothing, reason: '$count');
          expectLocalizedLabel(
            tester,
            _bellSurface,
            en: AppLocalizationsEn().notificationsLabel,
            ar: AppLocalizationsAr().notificationsLabel,
          );
        },
        gutter: false,
      );
    }
    await forEachLayout(
      tester,
      (c) => _root(c, onBell: () {}, unreadCount: 0),
      (layout) {
        expect(_badgeText, findsNothing);
        expect(_dot, findsOneWidget);
      },
      gutter: false,
    );
  });

  testWidgets('without callbacks the bell and toggle show disabled', (
    tester,
  ) async {
    await forEachLayout(tester, _root, (layout) {
      expectDisabled(tester, _bellSurface);
      expectDisabled(tester, _toggleSurface(_sample(layout).language));
    }, gutter: false);
  });

  testWidgets('taps call onLanguage and onBell', (tester) async {
    var language = 0;
    var bell = 0;
    await pumpComponent(
      tester,
      (c) => _root(c, onLanguage: () => language++, onBell: () => bell++),
      gutter: false,
    );
    await tester.tap(_toggleSurface(_short['en']!.language));
    await tester.tap(_bellSurface);
    expect((language, bell), (1, 1));
  });

  testWidgets('pressed and focused are derived on the toggle and bell', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (c) => ForcedInteractionState(
        states: const {WidgetState.pressed, WidgetState.focused},
        child: _enabled(c),
      ),
      (layout) {
        final toggle = _toggleSurface(_sample(layout).language);
        for (final (surface, shape) in [
          (toggle, AppRadii.pillShape),
          (_bellSurface, const CircleBorder()),
        ]) {
          final overlay = overlayOf(tester, surface);
          expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
          expect(overlay.shape, shape);
          expectFocusRing(tester, surface);
        }
      },
      gutter: false,
    );
  });

  testWidgets('the title block: titleL ink, navSubtitle slate, s16 below '
      'the logo row; a heading', (tester) async {
    await forEachLayout(tester, _enabled, (layout) {
      final s = _sample(layout);
      final context = barContext(tester);
      final colors = context.appColors;
      expect(
        tester.widget<Text>(inBar(find.text(s.title))).style,
        context.appText.titleL.copyWith(color: colors.textPrimary),
      );
      expect(
        tester.widget<Text>(inBar(find.text(s.subtitle))).style,
        context.appText.navSubtitle.copyWith(color: colors.textSecondary),
      );
      // The logo row's tallest part is the 48 hit area (or the 49 logo).
      final row = find.ancestor(of: _logo, matching: find.byType(Row)).first;
      expect(
        tester.getTopLeft(inBar(find.byType(NavTitleBlock))).dy,
        moreOrLessEquals(tester.getBottomLeft(row).dy + AppSpacing.s16),
      );
      expect(
        tester.getSemantics(inBar(find.text(s.title))),
        containsSemantics(isHeader: true),
      );
    }, gutter: false);

    await forEachLayout(tester, (c) => _root(c, subtitle: false), (layout) {
      expect(inBar(find.text(_sample(layout).subtitle)), findsNothing);
    }, gutter: false);
  });

  testWidgets('long title, subtitle and language label: no overflow, the '
      'label ellipsizes and the bell stays on screen', (tester) async {
    await forEachLayout(tester, (c) => _enabled(c, samples: _long), (layout) {
      expectNoOverflow(tester);
      final s = _sample(layout, _long);
      expect(
        tester.widget<Text>(_toggleText(s.language)).overflow,
        TextOverflow.ellipsis,
      );
      final bar = frameRect(tester);
      final bell = tester.getRect(_bellSurface);
      expect(bell.left >= bar.left && bell.right <= bar.right, isTrue);
      expectMinTapTarget(tester, _bellSurface);
      expectMinTapTarget(tester, _toggleSurface(s.language));
    }, gutter: false);
  });
}
