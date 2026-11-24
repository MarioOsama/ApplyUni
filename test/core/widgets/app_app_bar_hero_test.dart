import 'dart:async';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/app_icon_button.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import 'app_app_bar_helpers.dart';

/// An image that never finishes loading, so the photo stays in its
/// placeholder state without any network.
class _PendingImage extends ImageProvider<_PendingImage> {
  const _PendingImage();

  @override
  Future<_PendingImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _PendingImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(Completer<ImageInfo>().future);
}

Widget _hero({
  ImageProvider? photo,
  VoidCallback? onBack,
  VoidCallback? onShare,
  VoidCallback? onSave,
}) => AppAppBar.hero(
  key: appBarKey,
  photo: photo,
  onBack: onBack,
  onShare: onShare,
  onSave: onSave,
);

Widget _all(BuildContext context) =>
    _hero(onBack: () {}, onShare: () {}, onSave: () {});

Finder _button(IconData icon) => find.ancestor(
  of: inBar(find.byIcon(icon)),
  matching: find.byType(AppIconButton),
);

Finder get _back => _button(AppIcons.chevronLeft);
Finder get _share => _button(AppIcons.share);
Finder get _save => _button(AppIcons.heart);

/// The white, top-rounded sheet edge.
Finder get _sheetEdge => inBar(
  find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == AppColors.white &&
        (w.decoration as BoxDecoration).borderRadius != null,
  ),
);

void main() {
  testWidgets('a hero-tall photo, decorative, with the design scrim', (
    tester,
  ) async {
    await forEachLayout(tester, _all, (layout) {
      expectNoOverflow(tester);
      final bar = tester.getRect(find.byKey(appBarKey));
      expect(bar.height, moreOrLessEquals(AppSizes.hero));
      expect(bar.width, layout.size.width);
      final photo = tester.widget<AppImage>(inBar(find.byType(AppImage)));
      expect(photo.height, AppSizes.hero);
      expect(photo.fit, BoxFit.cover);
      expect(photo.semanticLabel, isNull);
      expect(tester.getRect(inBar(find.byType(AppImage))), bar);
      final scrim = tester.widget<DecoratedBox>(
        inBar(
          find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).gradient != null,
          ),
        ),
      );
      expect(
        (scrim.decoration as BoxDecoration).gradient,
        AppShadows.heroScrim,
      );
    }, gutter: false);
  });

  testWidgets('keeps the hero height with no photo, and while one loads', (
    tester,
  ) async {
    for (final photo in [null, const _PendingImage()]) {
      await forEachLayout(tester, (c) => _hero(photo: photo), (layout) {
        expectNoOverflow(tester);
        expect(
          tester.getSize(find.byKey(appBarKey)).height,
          moreOrLessEquals(AppSizes.hero),
          reason: '$photo',
        );
        expect(
          tester.getSize(inBar(find.byType(AppImage))).height,
          moreOrLessEquals(AppSizes.hero),
          reason: '$photo',
        );
      }, gutter: false);
    }
  });

  testWidgets('sets light status-bar icons and leaves the navigation bar', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      _all,
      (layout) => expectStatusBarOnly(statusBarStyle(tester), Brightness.light),
      gutter: false,
    );
  });

  testWidgets('the sheet edge: heroSheetEdge tall, white, sheet-rounded top, '
      'along the bottom', (tester) async {
    await forEachLayout(tester, _all, (layout) {
      final edge = tester.widget<DecoratedBox>(_sheetEdge);
      expect(
        edge.decoration,
        BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
        ),
      );
      final bar = tester.getRect(find.byKey(appBarKey));
      final rect = tester.getRect(_sheetEdge);
      expect(rect.height, moreOrLessEquals(AppSizes.heroSheetEdge));
      expect(rect.bottom, moreOrLessEquals(bar.bottom));
      expect(rect.width, moreOrLessEquals(bar.width));
    }, gutter: false);
  });

  testWidgets('floating back, share and save: labels, glyph sizes, s16 from '
      'the sides, s8 apart, mirrored in Arabic', (tester) async {
    await forEachLayout(tester, _all, (layout) {
      for (final (button, en, ar) in [
        (
          _back,
          AppLocalizationsEn().actionBack,
          AppLocalizationsAr().actionBack,
        ),
        (
          _share,
          AppLocalizationsEn().actionShare,
          AppLocalizationsAr().actionShare,
        ),
        (
          _save,
          AppLocalizationsEn().actionSave,
          AppLocalizationsAr().actionSave,
        ),
      ]) {
        expectLocalizedLabel(tester, button, en: en, ar: ar);
        expectMinTapTarget(tester, button);
        expectEnabled(
          tester,
          surfaceOf(
            find.descendant(
              of: button,
              matching: find.byType(Icon),
            ),
          ),
        );
      }
      // Back keeps the floating default; share and save are drawn at 20.
      expect(tester.widget<AppIconButton>(_back).iconSize, isNull);
      expect(
        tester.widget<Icon>(inBar(find.byIcon(AppIcons.chevronLeft))).size,
        AppIconSizes.rowLarge,
      );
      for (final icon in [AppIcons.share, AppIcons.heart]) {
        expect(
          tester.widget<Icon>(inBar(find.byIcon(icon))).size,
          AppIconSizes.row,
        );
      }

      final bar = tester.getRect(find.byKey(appBarKey));
      final back = tester.getRect(_back);
      final share = tester.getRect(_share);
      final save = tester.getRect(_save);
      if (isRtl(layout)) {
        expect(back.right, moreOrLessEquals(bar.right - AppSpacing.s16));
        expect(save.left, moreOrLessEquals(bar.left + AppSpacing.s16));
        expect(share.left, moreOrLessEquals(save.right + AppSpacing.s8));
      } else {
        expect(back.left, moreOrLessEquals(bar.left + AppSpacing.s16));
        expect(save.right, moreOrLessEquals(bar.right - AppSpacing.s16));
        expect(share.right, moreOrLessEquals(save.left - AppSpacing.s8));
      }
      expect(
        find.descendant(
          of: inBar(find.byIcon(AppIcons.chevronLeft)),
          matching: find.byType(Transform),
        ),
        isRtl(layout) ? findsOneWidget : findsNothing,
      );
      // With no top inset the row sits navTopSub below the top.
      expect(back.top, moreOrLessEquals(bar.top + AppSizes.navTopSub));
    }, gutter: false);
  });

  testWidgets('share and save show only with their callbacks', (
    tester,
  ) async {
    for (final (onShare, onSave) in [
      (null, null),
      (() {}, null),
      (null, () {}),
    ]) {
      await forEachLayout(
        tester,
        (c) => _hero(onBack: () {}, onShare: onShare, onSave: onSave),
        (layout) {
          expectNoOverflow(tester);
          expect(_share, onShare == null ? findsNothing : findsOneWidget);
          expect(_save, onSave == null ? findsNothing : findsOneWidget);
          expect(_back, findsOneWidget);
        },
        gutter: false,
      );
    }
  });

  testWidgets('taps call the callbacks; back without onBack is disabled', (
    tester,
  ) async {
    final taps = <String>[];
    await pumpComponent(
      tester,
      (c) => _hero(
        onBack: () => taps.add('back'),
        onShare: () => taps.add('share'),
        onSave: () => taps.add('save'),
      ),
      gutter: false,
    );
    await tester.tap(_back);
    await tester.tap(_share);
    await tester.tap(_save);
    expect(taps, ['back', 'share', 'save']);

    await forEachLayout(
      tester,
      (c) => _hero(),
      (layout) => expectDisabled(
        tester,
        surfaceOf(inBar(find.byIcon(AppIcons.chevronLeft))),
      ),
      gutter: false,
    );
  });

  testWidgets('pressed and focused are derived on the floating buttons', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (c) => ForcedInteractionState(
        states: const {WidgetState.pressed, WidgetState.focused},
        child: _all(c),
      ),
      (layout) {
        for (final icon in [
          AppIcons.chevronLeft,
          AppIcons.share,
          AppIcons.heart,
        ]) {
          final surface = surfaceOf(inBar(find.byIcon(icon)));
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

  testWidgets('starts at the top of the screen; only the buttons move below '
      'the top inset', (tester) async {
    for (final locale in ComponentLayout.locales) {
      await pumpWithTopInset(tester, _all, locale: locale);
      final bar = tester.getRect(find.byKey(appBarKey));
      expect(bar.top, 0, reason: '$locale');
      expect(bar.height, moreOrLessEquals(AppSizes.hero), reason: '$locale');
      expect(
        tester.getRect(_back).top,
        moreOrLessEquals(statusBarInset + AppSizes.navTopSub),
        reason: '$locale',
      );
      expectStatusBarOnly(statusBarStyle(tester), Brightness.light);
    }
  });

  testWidgets('heroAction (spec 006, C.4): at the end, before share, s8 '
      'apart; none by default', (tester) async {
    const actionKey = Key('hero-action');
    await forEachLayout(
      tester,
      (c) => AppAppBar.hero(
        key: appBarKey,
        onBack: () {},
        onShare: () {},
        heroAction: AppIconButton.floating(
          key: actionKey,
          icon: AppIcons.heart,
          semanticLabel: 'Compare',
          onPressed: () {},
          selected: true,
        ),
      ),
      (layout) {
        expectNoOverflow(tester);
        final action = tester.getRect(find.byKey(actionKey));
        final share = tester.getRect(_share);
        final back = tester.getRect(_back);
        final rtl =
            Directionality.of(tester.element(_back)) == TextDirection.rtl;
        // Visual circles, s8 apart, the action on the share button's start
        // side; back alone at the start.
        if (rtl) {
          expect(action.left, greaterThan(share.right));
          expect(back.left, greaterThan(action.right));
        } else {
          expect(action.right, lessThan(share.left));
          expect(back.right, lessThan(action.left));
        }
      },
      gutter: false,
    );

    await pumpComponent(tester, (c) => _hero(onBack: () {}), gutter: false);
    expect(inBar(find.byType(AppIconButton)), findsOneWidget);
  });
}
