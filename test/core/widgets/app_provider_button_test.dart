import 'dart:typed_data';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_provider_brand.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_provider_button.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/provider_logo.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/pump_app.dart';

const Map<SocialProvider, String> _label = {
  SocialProvider.apple: 'Continue with Apple',
  SocialProvider.google: 'Continue with Google',
};

const Map<SocialProvider, String> _arabicLabel = {
  SocialProvider.apple: 'المتابعة باستخدام Apple',
  SocialProvider.google: 'المتابعة باستخدام Google',
};

String _labelIn(BuildContext context, SocialProvider provider) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? _arabicLabel[provider]!
    : _label[provider]!;

Finder _button(SocialProvider provider) => find.byWidgetPredicate(
  (widget) => widget is AppProviderButton && widget.provider == provider,
);

/// The button's painted pill: the one decoration with a fill and a shape
/// (the surface's own overlay has neither).
ShapeDecoration _decoration(WidgetTester tester, SocialProvider provider) {
  final boxes = find
      .descendant(of: _button(provider), matching: find.byType(DecoratedBox))
      .evaluate()
      .map((element) => element.widget as DecoratedBox)
      .where(
        (box) =>
            box.decoration is ShapeDecoration &&
            (box.decoration as ShapeDecoration).color != null,
      );
  expect(boxes, hasLength(1), reason: 'the pill');
  return boxes.single.decoration as ShapeDecoration;
}

/// The colour of the pixel at ([x], [y]) in [bytes], as an opaque colour.
Color _pixel(ByteData bytes, int width, int x, int y) {
  final offset = (y * width + x) * 4;
  return Color.fromARGB(
    bytes.getUint8(offset + 3),
    bytes.getUint8(offset),
    bytes.getUint8(offset + 1),
    bytes.getUint8(offset + 2),
  );
}

void main() {
  group('AppProviderButton', () {
    testWidgets('Apple is a black pill, Google a white one with a grey '
        'outline', (tester) async {
      await pumpComponent(
        tester,
        (_) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppProviderButton(
              provider: SocialProvider.apple,
              label: _label[SocialProvider.apple]!,
              onPressed: () {},
            ),
            AppProviderButton(
              provider: SocialProvider.google,
              label: _label[SocialProvider.google]!,
              onPressed: () {},
            ),
          ],
        ),
      );

      final apple = _decoration(tester, SocialProvider.apple);
      expect(apple.color, AppProviderBrand.appleFill);
      expect(apple.shape, isA<StadiumBorder>());

      final google = _decoration(tester, SocialProvider.google);
      expect(google.color, AppProviderBrand.googleFill);
      final shape = google.shape as StadiumBorder;
      expect(shape.side.color, AppProviderBrand.googleOutline);
      expect(shape.side.width, greaterThan(0));

      final appleText = tester.widget<Text>(
        find.descendant(
          of: _button(SocialProvider.apple),
          matching: find.text(_label[SocialProvider.apple]!),
        ),
      );
      expect(appleText.style?.color, AppProviderBrand.appleContent);
      final googleText = tester.widget<Text>(
        find.descendant(
          of: _button(SocialProvider.google),
          matching: find.text(_label[SocialProvider.google]!),
        ),
      );
      expect(googleText.style?.color, AppProviderBrand.googleText);
    });

    testWidgets('both are the same size, full width and at least 52 tall, '
        'with no overflow in either language', (tester) async {
      await forEachLayout(
        tester,
        (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final provider in SocialProvider.values)
              AppProviderButton(
                provider: provider,
                label: _labelIn(context, provider),
                onPressed: () {},
              ),
          ],
        ),
        (layout) {
          expectNoOverflow(tester);
          final apple = tester.getSize(_button(SocialProvider.apple));
          final google = tester.getSize(_button(SocialProvider.google));
          expect(apple, google);
          expect(
            apple.width,
            layout.size.width -
                2 * tester.getTopLeft(_button(SocialProvider.apple)).dx,
          );
          expect(apple.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
          expect(
            apple.height,
            greaterThanOrEqualTo(AppSizes.providerButtonHeight),
          );
          expectMinTapTarget(tester, find.byType(InteractiveSurface));
        },
      );
    });

    testWidgets('a long label wraps and the button grows, at text scale '
        '1.3', (tester) async {
      await pumpComponent(
        tester,
        (_) => const AppProviderButton(
          provider: SocialProvider.apple,
          label:
              'Continue with Apple and carry on with everything you saved '
              'on this phone',
        ),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );

      expectNoOverflow(tester);
      expect(
        tester.getSize(_button(SocialProvider.apple)).height,
        greaterThan(AppSizes.providerButtonHeight),
      );
    });

    testWidgets('the logo is on the leading side: left in English, right in '
        'Arabic', (tester) async {
      await forEachLayout(
        tester,
        (context) => AppProviderButton(
          provider: SocialProvider.apple,
          label: _labelIn(context, SocialProvider.apple),
          onPressed: () {},
        ),
        (layout) {
          final logo = tester.getCenter(find.byType(ProviderLogo)).dx;
          final text = tester
              .getCenter(
                find.descendant(
                  of: _button(SocialProvider.apple),
                  matching: find.byType(Text),
                ),
              )
              .dx;
          final isArabic = layout.locale.languageCode == 'ar';
          expect(logo < text, !isArabic);
        },
      );
    });

    testWidgets('compact is a small pill as wide as its label, 48 tall to '
        'tap, with the same colours and a tap that works', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        (_) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppProviderButton.compact(
            provider: SocialProvider.apple,
            label: 'Connect',
            onPressed: () => taps++,
          ),
        ),
      );

      final size = tester.getSize(find.byType(AppProviderButton));
      expect(size.height, greaterThanOrEqualTo(48), reason: 'hit area');
      expect(size.width, lessThan(200), reason: 'not full width');
      expect(
        _decoration(tester, SocialProvider.apple).color,
        AppProviderBrand.appleFill,
      );
      await tester.tap(find.byType(AppProviderButton));
      expect(taps, 1);
    });

    testWidgets('a tap calls onPressed once', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        (_) => AppProviderButton(
          provider: SocialProvider.google,
          label: _label[SocialProvider.google]!,
          onPressed: () => taps++,
        ),
      );

      await tester.tap(find.byType(AppProviderButton));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('with no onPressed it is disabled: no tap, announced as '
        'disabled', (tester) async {
      await pumpComponent(
        tester,
        (_) => AppProviderButton(
          provider: SocialProvider.google,
          label: _label[SocialProvider.google]!,
        ),
      );

      expect(
        tester.getSemantics(find.byType(InteractiveSurface)),
        containsSemantics(
          label: 'Continue with Google',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
    });

    testWidgets('while loading it shows a spinner instead of the content, '
        'keeps its size, ignores taps and says what is happening', (
      tester,
    ) async {
      var taps = 0;
      Widget build({required bool loading}) => AppProviderButton(
        provider: SocialProvider.apple,
        label: _label[SocialProvider.apple]!,
        isLoading: loading,
        busyLabel: 'Signing in with Apple',
        onPressed: () => taps++,
      );

      await pumpComponent(tester, (_) => build(loading: false));
      final idle = tester.getSize(find.byType(AppProviderButton));
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await pumpComponent(tester, (_) => build(loading: true), animated: true);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.getSize(find.byType(AppProviderButton)), idle);

      await tester.tap(find.byType(AppProviderButton), warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);

      expectLocalizedLabel(
        tester,
        find.byType(AppProviderButton),
        en: 'Signing in with Apple',
        ar: 'Signing in with Apple',
      );
      expect(
        tester.getSemantics(find.byType(InteractiveSurface)),
        containsSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
    });

    testWidgets('without a busyLabel, a loading button is announced as '
        'Loading', (tester) async {
      await forEachLayout(
        tester,
        (context) => const AppProviderButton(
          provider: SocialProvider.google,
          label: 'Continue with Google',
          isLoading: true,
        ),
        (layout) {
          expectLocalizedLabel(
            tester,
            find.byType(AppProviderButton),
            en: AppLocalizationsEn().loadingLabel,
            ar: AppLocalizationsAr().loadingLabel,
          );
        },
        animated: true,
      );
    });

    testWidgets('the logo adds nothing to what a screen reader hears', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => AppProviderButton(
          provider: SocialProvider.google,
          label: _label[SocialProvider.google]!,
          onPressed: () {},
        ),
      );

      expect(
        tester.getSemantics(find.byType(InteractiveSurface)),
        containsSemantics(label: 'Continue with Google', isButton: true),
      );
    });
  });

  group('ProviderLogo', () {
    // Draws [provider]'s logo large, on [background], and returns its
    // pixels: the paths are checked by what they paint, where the viewBox
    // puts each colour.
    Future<(ByteData, int)> paintLogo(
      WidgetTester tester,
      SocialProvider provider,
      Color background,
    ) async {
      final key = GlobalKey();
      await tester.pumpApp(
        Center(
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: background,
              child: ProviderLogo(provider: provider),
            ),
          ),
        ),
      );
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      const ratio = 8.0;
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: ratio);
        final data = await image.toByteData();
        image.dispose();
        return data;
      });
      return (bytes!, (boundary.size.width * ratio).round());
    }

    testWidgets('Google paints its four colours where the G has them', (
      tester,
    ) async {
      final (bytes, side) = await paintLogo(
        tester,
        SocialProvider.google,
        AppProviderBrand.googleFill,
      );
      int at(double fraction) => (side * fraction).round();

      // The G's arcs in a 48 viewBox: red on top, blue at the right bar,
      // yellow on the left, green along the bottom.
      expect(
        _pixel(bytes, side, at(0.5), at(0.1)),
        AppProviderBrand.googleRed,
      );
      expect(
        _pixel(bytes, side, at(0.95), at(0.5)),
        AppProviderBrand.googleBlue,
      );
      expect(
        _pixel(bytes, side, at(0.05), at(0.5)),
        AppProviderBrand.googleYellow,
      );
      expect(
        _pixel(bytes, side, at(0.5), at(0.95)),
        AppProviderBrand.googleGreen,
      );
      // The G is open inside, left of its bar.
      expect(
        _pixel(bytes, side, at(0.3), at(0.5)),
        AppProviderBrand.googleFill,
      );
    });

    testWidgets('Apple paints a white apple on black', (tester) async {
      final (bytes, side) = await paintLogo(
        tester,
        SocialProvider.apple,
        AppProviderBrand.appleFill,
      );
      int at(double fraction) => (side * fraction).round();

      expect(
        _pixel(bytes, side, at(0.5), at(0.65)),
        AppProviderBrand.appleContent,
      );
      expect(
        _pixel(bytes, side, at(0.04), at(0.04)),
        AppProviderBrand.appleFill,
      );
    });

    testWidgets('it is 19 square at the design size', (tester) async {
      await pumpComponent(
        tester,
        (_) => const ProviderLogo(provider: SocialProvider.google),
      );

      expect(tester.getSize(find.byType(ProviderLogo)), const Size(19, 19));
    });
  });
}
