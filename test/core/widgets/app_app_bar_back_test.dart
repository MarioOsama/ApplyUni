// Tests for AppAppBar.back (S:NavBar `isBack`). The shared frame is tested
// in app_app_bar_test.dart.
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/app_app_bar.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import 'app_app_bar_helpers.dart';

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

Widget _back(
  BuildContext context, {
  Map<String, _Text> samples = _short,
  bool trailing = true,
  VoidCallback? onBack,
}) {
  final s = _text(context, samples);
  return AppAppBar.back(
    key: appBarKey,
    title: s.title,
    onBack: onBack,
    trailing: trailing ? s.trailing : null,
  );
}

Finder get _backIcon => inBar(find.byIcon(AppIcons.chevronLeft));
Finder get _backSurface => surfaceOf(_backIcon);

void main() {
  testWidgets('a 24 navy chevron in a 44 circle, a heading w800 title and '
      'a label slate trailing count', (tester) async {
    await forEachLayout(tester, (c) => _back(c, onBack: () {}), (layout) {
      expectNoOverflow(tester);
      final context = barContext(tester);
      final text = context.appText;
      final colors = context.appColors;
      final s = _short[layout.locale.languageCode]!;

      final icon = tester.widget<Icon>(_backIcon);
      expect(icon.size, AppIconSizes.nav);
      expect(icon.color, AppColors.navy);
      final circle = find.descendant(
        of: _backSurface,
        matching: find.byType(SizedBox),
      );
      expect(
        tester.getSize(circle.first),
        Size.square(AppSizes.floatingButton),
      );
      expectMinTapTarget(tester, _backSurface);

      expect(
        tester.widget<Text>(inBar(find.text(s.title))).style,
        text.heading.copyWith(
          color: colors.textPrimary,
          fontWeight: AppFontWeights.extraBold,
        ),
      );
      expect(
        tester.widget<Text>(inBar(find.text(s.trailing))).style,
        text.label.copyWith(color: colors.textSecondary),
      );

      // Back at the start, the title s6 after it, the count at the end
      // with s4 padding.
      final bar = frameRect(tester);
      final back = tester.getRect(_backSurface);
      final title = tester.getRect(inBar(find.text(s.title)));
      final trailing = tester.getRect(inBar(find.text(s.trailing)));
      if (isRtl(layout)) {
        expect(back.right, moreOrLessEquals(bar.right - AppSpacing.s16));
        expect(title.right, moreOrLessEquals(back.left - AppSpacing.s6));
        expect(
          trailing.left,
          moreOrLessEquals(bar.left + AppSpacing.s16 + AppSpacing.s4),
        );
      } else {
        expect(back.left, moreOrLessEquals(bar.left + AppSpacing.s16));
        expect(title.left, moreOrLessEquals(back.right + AppSpacing.s6));
        expect(
          trailing.right,
          moreOrLessEquals(bar.right - AppSpacing.s16 - AppSpacing.s4),
        );
      }
    }, gutter: false);
  });

  testWidgets('the chevron points right in Arabic', (tester) async {
    await forEachLayout(tester, (c) => _back(c, onBack: () {}), (layout) {
      final icon = tester.widget<Icon>(_backIcon);
      expect(icon.icon, AppIcons.chevronLeft);
      expect(icon.icon!.matchTextDirection, isTrue);
      expect(
        find.descendant(of: _backIcon, matching: find.byType(Transform)),
        isRtl(layout) ? findsOneWidget : findsNothing,
      );
    }, gutter: false);
  });

  testWidgets('announced as Back; the title is a heading', (tester) async {
    await forEachLayout(tester, (c) => _back(c, onBack: () {}), (layout) {
      expectLocalizedLabel(
        tester,
        _backSurface,
        en: AppLocalizationsEn().actionBack,
        ar: AppLocalizationsAr().actionBack,
      );
      expectEnabled(tester, _backSurface);
      final s = _short[layout.locale.languageCode]!;
      expect(
        tester.getSemantics(inBar(find.text(s.title))),
        containsSemantics(isHeader: true),
      );
    }, gutter: false);
  });

  testWidgets('back calls onBack; without it, it is disabled', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (c) => _back(c, onBack: () => taps++),
      gutter: false,
    );
    await tester.tap(_backSurface);
    expect(taps, 1);

    await forEachLayout(
      tester,
      _back,
      (layout) => expectDisabled(tester, _backSurface),
      gutter: false,
    );
  });

  testWidgets('pressed and focused are derived on the back control', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (c) => ForcedInteractionState(
        states: const {WidgetState.pressed, WidgetState.focused},
        child: _back(c, onBack: () {}),
      ),
      (layout) {
        final overlay = overlayOf(tester, _backSurface);
        expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
        expect(overlay.shape, const CircleBorder());
        expectFocusRing(tester, _backSurface);
      },
      gutter: false,
    );
  });

  testWidgets('a long title wraps without overflow; no trailing without '
      'one', (tester) async {
    await forEachLayout(
      tester,
      (c) => _back(c, samples: _long, onBack: () {}),
      (layout) {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, _backSurface);
      },
      gutter: false,
    );
    await forEachLayout(tester, (c) => _back(c, trailing: false), (layout) {
      expect(inBar(find.text('28')), findsNothing);
    }, gutter: false);
  });
}
