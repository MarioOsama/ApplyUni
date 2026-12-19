import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_push_banner.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/pump_app.dart';

typedef _Sample = ({String title, String body});

/// The N.8 copy, per language of the app.
const _short = <String, _Sample>{
  'en': (
    title: 'Document needed',
    body: 'Please upload a clear copy of your passport’s photo page.',
  ),
  'ar': (
    title: 'مستند مطلوب',
    body: 'يرجى رفع نسخة واضحة من صفحة الصورة في جواز سفرك.',
  ),
};

/// 400 characters of body, in the script of the app's language, and an
/// English title inside the Arabic app and the reverse (PTS).
final _long = <String, _Sample>{
  'en': (
    title: 'مستند مطلوب لإكمال طلبك إلى البرنامج التأسيسي الدولي الجديد',
    body: List.filled(
      15,
      'Please upload a clear copy of your passport.',
    ).join(' ').substring(0, 400),
  ),
  'ar': (
    title: 'Document needed to finish your application to the programme',
    body: List.filled(
      15,
      'يرجى رفع نسخة واضحة من جواز سفرك الآن.',
    ).join(' ').substring(0, 400),
  ),
};

_Sample _sample(BuildContext context, Map<String, _Sample> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

const ValueKey<String> _key = ValueKey('banner');

Widget _banner(
  BuildContext context, {
  Map<String, _Sample> samples = _short,
  VoidCallback? onTap,
  VoidCallback? onDismissed,
}) {
  final s = _sample(context, samples);
  return AppPushBanner(
    key: _key,
    title: s.title,
    body: s.body,
    semanticLabel: 'New notification: ${s.title}',
    onTap: onTap ?? () {},
    onDismissed: onDismissed ?? () {},
  );
}

Finder get _surface => find.byType(InteractiveSurface);

/// The painted card: the one box that carries the shadow.
ShapeDecoration _cardOf(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(
      of: _surface,
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.position == DecorationPosition.background &&
            w.decoration is ShapeDecoration &&
            (w.decoration as ShapeDecoration).shadows != null,
      ),
    ),
  );
  return box.decoration as ShapeDecoration;
}

/// Hosts the banner the way the app will: removed once it is dismissed.
class _Host extends StatefulWidget {
  const _Host({required this.onDismissed, required this.onTap});

  final VoidCallback onDismissed;
  final VoidCallback onTap;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  bool _shown = true;

  @override
  Widget build(BuildContext context) {
    if (!_shown) return const SizedBox.shrink();
    return _banner(
      context,
      onTap: widget.onTap,
      onDismissed: () {
        setState(() => _shown = false);
        widget.onDismissed();
      },
    );
  }
}

void main() {
  testWidgets('the card: 96% white, radius 22, the banner shadow, padding '
      '14 × 12, in en and ar', (tester) async {
    await forEachLayout(tester, _banner, gutter: false, (
      layout,
    ) {
      expectNoOverflow(tester);
      final card = _cardOf(tester);
      expect(card.color, AppColors.pushBannerSurface);
      expect(
        card.shape,
        RoundedRectangleBorder(borderRadius: AppRadii.pushBannerBorder),
      );
      expect(card.shadows, AppShadows.pushBanner);

      final banner = tester.getRect(find.byKey(_key));
      expect(banner.width, moreOrLessEquals(layout.size.width));
      final mark = tester.getRect(find.byType(AppImage));
      final rtl = layout.locale.languageCode == 'ar';
      expect(
        rtl ? banner.right - mark.right : mark.left - banner.left,
        moreOrLessEquals(AppSpacing.s14),
      );
      expect(mark.top - banner.top, moreOrLessEquals(AppSpacing.s12));
    });
  });

  testWidgets('the mark is 38 square with the logo radius, decorative, and '
      'the texts use the row styles', (tester) async {
    await forEachLayout(tester, _banner, gutter: false, (
      layout,
    ) {
      final mark = tester.widget<AppImage>(find.byType(AppImage));
      expect(mark.image, AppPushBanner.mark);
      expect(mark.width, AppSizes.pushBannerMark);
      expect(mark.height, AppSizes.pushBannerMark);
      expect(mark.borderRadius, AppRadii.logoBorder);
      expect(mark.semanticLabel, isNull);

      final context = tester.element(find.byKey(_key));
      final text = context.appText;
      final colors = context.appColors;
      final s = _sample(context, _short);
      final title = tester.widget<Text>(find.text(s.title));
      final body = tester.widget<Text>(find.text(s.body));
      expect(title.style, text.rowTitle.copyWith(color: colors.textPrimary));
      expect(title.maxLines, 1);
      expect(title.overflow, TextOverflow.ellipsis);
      expect(
        body.style,
        text.bodyNotification.copyWith(color: colors.textPrimary),
      );
      expect(body.maxLines, 2);
      expect(body.overflow, TextOverflow.ellipsis);
      // The title sits over the body, both starting after the mark.
      final t = tester.getRect(find.text(s.title));
      final b = tester.getRect(find.text(s.body));
      expect(b.top, moreOrLessEquals(t.bottom));
      // Both texts start s12 after the mark, in reading order.
      final markRect = tester.getRect(find.byType(AppImage));
      final rtl = layout.locale.languageCode == 'ar';
      expect(
        rtl ? markRect.left - t.right : t.left - markRect.right,
        moreOrLessEquals(AppSpacing.s12, epsilon: 0.5),
      );
    });
  });

  testWidgets('a 400-character body is cut at two lines and a long title at '
      'one, with no overflow, in every layout and script', (tester) async {
    await forEachLayout(
      tester,
      (context) => _banner(context, samples: _long),
      gutter: false,
      (layout) {
        expectNoOverflow(tester);
        final context = tester.element(find.byKey(_key));
        final s = _sample(context, _long);
        final title = tester.widget<Text>(find.text(s.title));
        final body = tester.widget<Text>(find.text(s.body));
        expect(s.body.length, 400);
        expect(title.maxLines, 1);
        expect(body.maxLines, 2);
        // At most two body lines tall: well under the whole screen.
        final banner = tester.getSize(find.byKey(_key));
        expect(banner.height, lessThan(layout.size.height / 3));
        expect(banner.width, moreOrLessEquals(layout.size.width));
      },
    );
  });

  testWidgets('each text keeps its own direction: an English title in the '
      'Arabic app and the reverse', (tester) async {
    await forEachLayout(
      tester,
      (context) => _banner(context, samples: _long),
      gutter: false,
      (layout) {
        final context = tester.element(find.byKey(_key));
        final s = _sample(context, _long);
        final other = layout.locale.languageCode == 'ar'
            ? TextDirection.ltr
            : TextDirection.rtl;
        expect(tester.widget<Text>(find.text(s.title)).textDirection, other);
      },
    );
  });

  testWidgets('a push with a title only has no second line (T045)', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => AppPushBanner(
        key: _key,
        title: _sample(context, _short).title,
        body: '',
        semanticLabel: 'New notification',
        onTap: () {},
        onDismissed: () {},
      ),
      gutter: false,
      (layout) {
        expectNoOverflow(tester);
        final context = tester.element(find.byKey(_key));
        final s = _sample(context, _short);
        expect(find.text(s.title), findsOneWidget);
        // The title is the only text in the card.
        expect(
          find.descendant(of: _surface, matching: find.byType(Text)),
          findsOneWidget,
        );
        expectMinTapTarget(tester, _surface);
      },
    );
  });

  testWidgets('the whole banner is one tap target of at least 48', (
    tester,
  ) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (context) => _banner(context, onTap: () => taps++),
      gutter: false,
      (layout) async {
        expectMinTapTarget(tester, _surface);
        final rect = tester.getRect(find.byKey(_key));
        // On the padding, the mark and the body.
        await tester.tapAt(rect.topLeft + const Offset(2, 2));
        await tester.tapAt(rect.center);
        await tester.tapAt(rect.bottomRight - const Offset(2, 2));
      },
    );
    expect(taps, ComponentLayout.all.length * 3);
  });

  testWidgets('swiping up dismisses it once; a tap does not', (tester) async {
    var dismissed = 0;
    var taps = 0;
    await tester.pumpApp(
      Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: _Host(onDismissed: () => dismissed++, onTap: () => taps++),
        ),
      ),
    );
    await tester.tap(find.byKey(_key));
    await tester.pumpAndSettle();
    expect((dismissed, taps), (0, 1));
    expect(find.byKey(_key), findsOneWidget);

    await tester.fling(find.byKey(_key), const Offset(0, -200), 1500);
    await tester.pumpAndSettle();
    expect(dismissed, 1);
    expect(taps, 1);
    expect(find.byKey(_key), findsNothing);
  });

  testWidgets('swiping sideways or down does not dismiss it', (tester) async {
    var dismissed = 0;
    await tester.pumpApp(
      Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: _Host(onDismissed: () => dismissed++, onTap: () {}),
        ),
      ),
    );
    for (final offset in [
      const Offset(300, 0),
      const Offset(-300, 0),
      const Offset(0, 200),
    ]) {
      await tester.fling(find.byKey(_key), offset, 1500);
      await tester.pumpAndSettle();
    }
    expect(dismissed, 0);
    expect(find.byKey(_key), findsOneWidget);
  });

  testWidgets('a screen reader hears the passed label, then the body, and '
      'the title only once; it is a tappable button', (tester) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(tester, _banner, gutter: false, (
      layout,
    ) {
      final ar = layout.locale.languageCode == 'ar';
      final s = _short[layout.locale.languageCode]!;
      final label = 'New notification: ${s.title}';
      expect(
        tester.getSemantics(_surface).label,
        '$label\n${s.body}',
        reason: ar ? 'ar' : 'en',
      );
      expect(
        tester.getSemantics(_surface),
        containsSemantics(isButton: true, hasTapAction: true, isEnabled: true),
      );
      // The title text is not announced again on its own.
      expect(
        find.bySemanticsLabel(RegExp('^${RegExp.escape(s.title)}\$')),
        findsNothing,
      );
    });
    semantics.dispose();
  });

  testWidgets('uses only passed-in text: no feature string is read', (
    tester,
  ) async {
    // The announcement is exactly what the caller passes; the component adds
    // nothing in either language.
    final en = AppLocalizationsEn().notificationsBannerLabel(
      _short['en']!.title,
    );
    final ar = AppLocalizationsAr().notificationsBannerLabel(
      _short['ar']!.title,
    );
    final semantics = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) {
        final s = _sample(context, _short);
        return AppPushBanner(
          key: _key,
          title: s.title,
          body: s.body,
          semanticLabel: Localizations.localeOf(context).languageCode == 'ar'
              ? ar
              : en,
          onTap: () {},
          onDismissed: () {},
        );
      },
      gutter: false,
      (layout) {
        final s = _short[layout.locale.languageCode]!;
        final label = layout.locale.languageCode == 'ar' ? ar : en;
        expect(tester.getSemantics(_surface).label, '$label\n${s.body}');
      },
    );
    semantics.dispose();
  });
}
