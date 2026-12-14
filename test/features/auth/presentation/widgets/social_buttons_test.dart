import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_buttons.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

const List<SocialProvider> _both = [
  SocialProvider.google,
  SocialProvider.apple,
];

Finder _button(SocialProvider provider) => find.byWidgetPredicate(
  (widget) => widget is AppProviderButton && widget.provider == provider,
  description: '${provider.id} button',
);

AppProviderButton _widget(WidgetTester tester, SocialProvider provider) =>
    tester.widget<AppProviderButton>(_button(provider));

void main() {
  Future<void> pump(
    WidgetTester tester, {
    List<SocialProvider> available = _both,
    ValueChanged<SocialProvider>? onPressed,
    SocialProvider? busyProvider,
    bool enabled = true,
    bool signUp = false,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) => pumpComponent(
    tester,
    (_) => SocialButtons(
      available: available,
      onPressed: onPressed ?? (_) {},
      busyProvider: busyProvider,
      enabled: enabled,
      signUp: signUp,
    ),
    locale: locale,
    size: size,
    textScale: textScale,
    animated: busyProvider != null,
  );

  group('which buttons show', () {
    testWidgets('Android: only Google when that is all that is available', (
      tester,
    ) async {
      await pump(tester, available: const [SocialProvider.google]);

      expect(_button(SocialProvider.google), findsOneWidget);
      expect(_button(SocialProvider.apple), findsNothing);
      expect(find.byType(AppProviderButton), findsOneWidget);
    });

    testWidgets('iPhone: both, Apple above Google, the same size', (
      tester,
    ) async {
      await pump(tester);

      expect(find.byType(AppProviderButton), findsNWidgets(2));
      final apple = tester.getRect(_button(SocialProvider.apple));
      final google = tester.getRect(_button(SocialProvider.google));
      expect(apple.bottom, lessThan(google.top));
      expect(apple.size, google.size);
      expect(apple.left, google.left);
    });

    testWidgets('Apple is above Google whatever order available lists them '
        'in', (tester) async {
      await pump(tester);
      final googleFirst = tester.getTopLeft(_button(SocialProvider.apple)).dy;

      await pump(
        tester,
        available: const [SocialProvider.apple, SocialProvider.google],
      );
      final appleFirst = tester.getTopLeft(_button(SocialProvider.apple)).dy;

      expect(googleFirst, appleFirst);
      expect(
        tester.getTopLeft(_button(SocialProvider.apple)).dy,
        lessThan(tester.getTopLeft(_button(SocialProvider.google)).dy),
      );
    });

    testWidgets('nothing available shows nothing', (tester) async {
      await pump(tester, available: const []);

      expect(find.byType(AppProviderButton), findsNothing);
    });
  });

  group('labels', () {
    testWidgets('"Continue with …" on sign in, in English and Arabic', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (_) => const SocialButtons(available: _both, onPressed: _ignore),
        (layout) {
          final isArabic = layout.locale.languageCode == 'ar';
          final l10n = isArabic ? AppLocalizationsAr() : AppLocalizationsEn();
          expect(find.text(l10n.socialContinueWith('Apple')), findsOneWidget);
          expect(find.text(l10n.socialContinueWith('Google')), findsOneWidget);
          expect(
            find.text(
              isArabic ? 'المتابعة باستخدام Apple' : 'Continue with Apple',
            ),
            findsOneWidget,
          );
        },
      );
    });

    testWidgets('"Sign up with …" on Create account, in English and Arabic', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (_) => const SocialButtons(
          available: _both,
          onPressed: _ignore,
          signUp: true,
        ),
        (layout) {
          final isArabic = layout.locale.languageCode == 'ar';
          final l10n = isArabic ? AppLocalizationsAr() : AppLocalizationsEn();
          expect(find.text(l10n.socialSignUpWith('Apple')), findsOneWidget);
          expect(find.text(l10n.socialSignUpWith('Google')), findsOneWidget);
          expect(
            find.textContaining(l10n.socialContinueWith('')),
            findsNothing,
          );
          expect(
            find.text(
              isArabic ? 'التسجيل باستخدام Google' : 'Sign up with Google',
            ),
            findsOneWidget,
          );
        },
      );
    });
  });

  group('taps', () {
    testWidgets('a tap calls back with that provider', (tester) async {
      final taps = <SocialProvider>[];
      await pump(tester, onPressed: taps.add);

      await tester.tap(_button(SocialProvider.google));
      await tester.pump();
      await tester.tap(_button(SocialProvider.apple));
      await tester.pump();

      expect(taps, [SocialProvider.google, SocialProvider.apple]);
    });
  });

  group('busy and offline', () {
    testWidgets('the busy provider shows a spinner, the other is disabled, '
        'and no tap gets through', (tester) async {
      final taps = <SocialProvider>[];
      await pump(
        tester,
        onPressed: taps.add,
        busyProvider: SocialProvider.apple,
      );

      expect(_widget(tester, SocialProvider.apple).isLoading, isTrue);
      expect(_widget(tester, SocialProvider.google).isLoading, isFalse);
      expect(_widget(tester, SocialProvider.google).onPressed, isNull);
      // One spinner, on the tapped button.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        find.descendant(
          of: _button(SocialProvider.apple),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );

      await tester.tap(_button(SocialProvider.google), warnIfMissed: false);
      await tester.tap(_button(SocialProvider.apple), warnIfMissed: false);
      await tester.pump();
      expect(taps, isEmpty);
    });

    testWidgets('the busy button is announced as "Signing in with …"', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (_) => const SocialButtons(
          available: _both,
          onPressed: _ignore,
          busyProvider: SocialProvider.google,
        ),
        (layout) {
          expectLocalizedLabel(
            tester,
            _button(SocialProvider.google),
            en: AppLocalizationsEn().socialSigningIn('Google'),
            ar: AppLocalizationsAr().socialSigningIn('Google'),
          );
        },
        animated: true,
      );
    });

    testWidgets('offline: both are disabled and nothing spins', (
      tester,
    ) async {
      final taps = <SocialProvider>[];
      await pump(tester, onPressed: taps.add, enabled: false);

      for (final provider in _both) {
        expect(_widget(tester, provider).onPressed, isNull);
        expect(_widget(tester, provider).isLoading, isFalse);
      }
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(_button(SocialProvider.google), warnIfMissed: false);
      await tester.pump();
      expect(taps, isEmpty);
    });

    testWidgets('enabled again, the buttons work', (tester) async {
      final taps = <SocialProvider>[];
      await pump(tester, onPressed: taps.add, enabled: false);
      await pump(tester, onPressed: taps.add);

      await tester.tap(_button(SocialProvider.apple));
      await tester.pump();

      expect(taps, [SocialProvider.apple]);
    });
  });

  group('layout', () {
    testWidgets('no overflow in either language at 402, 360 and 440 wide, '
        'text scale 1.3 on the narrow ones', (tester) async {
      await forEachLayout(
        tester,
        (_) => const SocialButtons(available: _both, onPressed: _ignore),
        (layout) {
          expectNoOverflow(tester);
          expectMinTapTarget(tester, find.byType(AppProviderButton));
        },
      );
    });

    testWidgets('360 wide at text scale 1.3, sign up and busy, in Arabic: '
        'still no overflow', (tester) async {
      await pump(
        tester,
        signUp: true,
        busyProvider: SocialProvider.google,
        locale: const Locale('ar'),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );

      expectNoOverflow(tester);
    });
  });
}

void _ignore(SocialProvider _) {}
