import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  // The brand-book hex values are written out as literals on purpose: this
  // is the one place they belong, so a token change fails exactly here.
  group('AppColors', () {
    test('match ApplyUni Brand Book v2.0 §12', () {
      expect(AppColors.primary, const Color(0xFFDF416A));
      expect(AppColors.primaryAccessible, const Color(0xFFB82F53));
      expect(AppColors.navy, const Color(0xFF182841));
      expect(AppColors.ink, const Color(0xFF110C2D));
      expect(AppColors.body, const Color(0xFF737477));
      expect(AppColors.surface, const Color(0xFFF9F8FF));
      expect(AppColors.tint, const Color(0xFFFFF5F8));
      expect(AppColors.white, const Color(0xFFFFFFFF));
    });
  });

  // AppTheme.light() and the scaled tokens read ScreenUtil's `late` fields,
  // so each test pumps the app shell first. pumpApp uses the 402 x 874
  // design frame at a pixel ratio of 1, so every token scales by exactly 1.
  group('AppTheme.light', () {
    testWidgets('is a light Material 3 theme', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      final theme = AppTheme.light();

      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
    });

    testWidgets('maps every ColorScheme role to its token', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      final theme = AppTheme.light();
      final scheme = theme.colorScheme;

      expect(scheme.primary, AppColors.primary);
      expect(scheme.onPrimary, AppColors.white);
      expect(scheme.primaryContainer, AppColors.tint);
      expect(scheme.onPrimaryContainer, AppColors.primaryAccessible);
      expect(scheme.secondary, AppColors.navy);
      expect(scheme.onSecondary, AppColors.white);
      expect(scheme.surface, AppColors.surface);
      expect(scheme.onSurface, AppColors.ink);
      expect(theme.scaffoldBackgroundColor, AppColors.surface);
    });

    // Buttons follow the brand primary from the colour scheme; no button
    // theme overrides it (T134).
    testWidgets('leaves button colours to the colour scheme', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      final theme = AppTheme.light();

      expect(theme.filledButtonTheme.style, isNull);
      expect(theme.outlinedButtonTheme.style, isNull);
      expect(theme.textButtonTheme.style, isNull);
    });

    // Bold labels of 14 px or more count as large text, which is what lets
    // white on primary (about 4.1:1) pass contrast on narrow phones.
    for (final (width, height) in [(360.0, 780.0), (430.0, 932.0)]) {
      testWidgets('keeps button labels bold and at least 14 px at '
          '${width.toInt()} wide', (tester) async {
        await tester.pumpApp(
          const SizedBox.shrink(),
          size: Size(width, height),
        );

        final label = AppTheme.light().textTheme.labelLarge;

        expect(label?.fontWeight, FontWeight.w700);
        expect(label?.fontSize, greaterThanOrEqualTo(14));
      });
    }
  });

  group('scaled tokens', () {
    testWidgets('spacing grows from xs to xl, with md at 16', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      expect(AppSpacing.xs, lessThan(AppSpacing.sm));
      expect(AppSpacing.sm, lessThan(AppSpacing.md));
      expect(AppSpacing.md, lessThan(AppSpacing.lg));
      expect(AppSpacing.lg, lessThan(AppSpacing.xl));
      expect(AppSpacing.md, 16);
    });

    testWidgets('radii and shadows build', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      expect(AppRadii.sm.x, lessThan(AppRadii.md.x));
      expect(AppRadii.md.x, lessThan(AppRadii.lg.x));
      expect(AppRadii.smBorder, BorderRadius.all(AppRadii.sm));
      expect(AppRadii.mdBorder, BorderRadius.all(AppRadii.md));
      expect(AppRadii.lgBorder, BorderRadius.all(AppRadii.lg));
      expect(AppShadows.card, isNotEmpty);
    });
  });
}
