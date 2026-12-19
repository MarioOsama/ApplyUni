import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const _en = Locale('en');
const _ar = Locale('ar');

/// The English line height of every style that has one, written out from
/// data-model §2 rather than read from AppTextRole, so the test can't agree
/// with a wrong table. These 17 are exactly the styles Arabic boosts
/// (FR-005, research R2): spec 002's data-model §2 lists 15, and spec
/// 003's data-model §11 adds `authTitle`, and spec 009 adds
/// `inputMultiline`.
/// Every other style uses the font's natural height.
const _designLineHeights = <AppTextRole, double>{
  AppTextRole.display: 1.15,
  AppTextRole.hero: 1.15,
  AppTextRole.titleL: 1.2,
  AppTextRole.title: 1.25,
  AppTextRole.titleS: 1.25,
  AppTextRole.heading: 1.3,
  AppTextRole.body: 1.6,
  AppTextRole.bodySmall: 1.5,
  AppTextRole.bodySmallLoose: 1.55,
  AppTextRole.bodyNotification: 1.45,
  AppTextRole.bodyNote: 1.55,
  AppTextRole.detailValue: 1.35,
  AppTextRole.fieldTileLabel: 1.3,
  AppTextRole.feeNote: 1.5,
  AppTextRole.navSubtitle: 1.5,
  AppTextRole.authTitle: 1.3,
  AppTextRole.inputMultiline: 1.55,
};

/// What Arabic adds to each of those line heights (research R2).
const _arabicBoost = 0.15;

/// The Material slots `AppTextStyles.toTextTheme` fills, by name.
Map<String, TextStyle> _slots(TextTheme theme) {
  final slots = <String, TextStyle?>{
    'displayLarge': theme.displayLarge,
    'displayMedium': theme.displayMedium,
    'headlineLarge': theme.headlineLarge,
    'headlineMedium': theme.headlineMedium,
    'headlineSmall': theme.headlineSmall,
    'titleLarge': theme.titleLarge,
    'titleMedium': theme.titleMedium,
    'titleSmall': theme.titleSmall,
    'bodyLarge': theme.bodyLarge,
    'bodyMedium': theme.bodyMedium,
    'bodySmall': theme.bodySmall,
    'labelLarge': theme.labelLarge,
    'labelMedium': theme.labelMedium,
    'labelSmall': theme.labelSmall,
  };
  return {
    for (final MapEntry(:key, :value) in slots.entries) key: ?value,
  };
}

void main() {
  // The design hex values are written out as literals on purpose: this
  // is the one place they belong, so a token change fails exactly here.
  group('AppColors', () {
    test('match docs/design/foundations/tokens.json', () {
      expect(AppColors.raspberry, const Color(0xFFDF416A));
      expect(AppColors.raspberryDeep, const Color(0xFFB82F53));
      expect(AppColors.navy, const Color(0xFF182841));
      expect(AppColors.ink, const Color(0xFF110C2D));
      expect(AppColors.slate, const Color(0xFF737477));
      expect(AppColors.ghost, const Color(0xFFF9F8FF));
      expect(AppColors.blush, const Color(0xFFFFF5F8));
      expect(AppColors.white, const Color(0xFFFFFFFF));
    });
  });

  // AppTheme.light(_en) and the scaled tokens read ScreenUtil's `late` fields,
  // so each test pumps the app shell first. pumpApp uses the 402 x 874
  // design frame at a pixel ratio of 1, so every token scales by exactly 1.
  group('AppTheme.light', () {
    testWidgets('is a light Material 3 theme', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      final theme = AppTheme.light(_en);

      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
    });

    testWidgets('dims the page behind a sheet with ink at 45% (A.12, '
        'A.13)', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      final sheets = AppTheme.light(_en).bottomSheetTheme;

      expect(sheets.modalBarrierColor, AppColors.scrim);
      expect(AppColors.scrim, AppColors.ink.withValues(alpha: 0.45));
    });

    testWidgets('maps every ColorScheme role to its token', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      final theme = AppTheme.light(_en);
      final scheme = theme.colorScheme;

      expect(scheme.primary, AppColors.raspberry);
      expect(scheme.onPrimary, AppColors.white);
      expect(scheme.primaryContainer, AppColors.blush);
      expect(scheme.onPrimaryContainer, AppColors.raspberryDeep);
      expect(scheme.secondary, AppColors.navy);
      expect(scheme.onSecondary, AppColors.white);
      expect(scheme.surface, AppColors.white);
      expect(scheme.onSurface, AppColors.ink);
      expect(scheme.error, AppColors.raspberryDeep);
      expect(scheme.outline, AppColors.lineStrong);
      expect(scheme.outlineVariant, AppColors.line);
      // Cards and bars are White; the page behind them is Ghost (FR-015).
      expect(theme.scaffoldBackgroundColor, AppColors.ghost);
    });

    // FilledButton is not in T018's list, so it keeps the colour scheme's
    // primary (001's T134); the other button types are themed.
    testWidgets('themes every button type except FilledButton', (
      tester,
    ) async {
      await tester.pumpApp(const SizedBox.shrink());

      final theme = AppTheme.light(_en);

      expect(theme.filledButtonTheme.style, isNull);
      expect(theme.elevatedButtonTheme.style, isNotNull);
      expect(theme.outlinedButtonTheme.style, isNotNull);
      expect(theme.textButtonTheme.style, isNotNull);
      expect(theme.iconButtonTheme.style, isNotNull);
    });

    for (final locale in const [_en, _ar]) {
      testWidgets('uses Cairo and carries both extensions in '
          '${locale.languageCode}', (tester) async {
        await tester.pumpApp(const SizedBox.shrink());

        final theme = AppTheme.light(locale);

        // The family is spelled out: it is the spec's value (T font.family),
        // not whatever AppTypography.fontFamily happens to say.
        for (final MapEntry(key: slot, value: style) in _slots(
          theme.textTheme,
        ).entries) {
          expect(style.fontFamily, 'Cairo', reason: slot);
        }
        expect(
          theme.extension<AppColorsExtension>(),
          same(AppColorsExtension.light),
        );
        // Non-null is not enough: the other language's set would pass too.
        // Body is 1.6 in English and 1.75 in Arabic (data-model §2).
        final text = theme.extension<AppTextStyles>();
        expect(text, isNotNull);
        expect(
          text?.body.height,
          closeTo(locale == _ar ? 1.75 : 1.6, 1e-9),
        );
      });
    }
  });

  // Research R2: Arabic and English share one scale and differ only by
  // +0.15 on the 15 styles with a design line height.
  group('Arabic line height boost', () {
    late AppTextStyles en;
    late AppTextStyles ar;

    Future<void> readStyles(WidgetTester tester) async {
      // The sizes go through ScreenUtil, so the shell must be pumped first.
      await tester.pumpApp(const SizedBox.shrink());
      final enStyles = AppTheme.light(_en).extension<AppTextStyles>();
      final arStyles = AppTheme.light(_ar).extension<AppTextStyles>();
      expect(enStyles, isNotNull);
      expect(arStyles, isNotNull);
      // Safe: both were just checked to be non-null.
      en = enStyles!;
      ar = arStyles!;
    }

    test('the expected set is data-model §2 plus authTitle and '
        'inputMultiline', () {
      expect(_designLineHeights, hasLength(17));
    });

    testWidgets('adds exactly 0.15 to every style with a line height', (
      tester,
    ) async {
      await readStyles(tester);

      for (final MapEntry(key: role, value: height)
          in _designLineHeights.entries) {
        final enHeight = en[role].height;
        final arHeight = ar[role].height;
        expect(enHeight, closeTo(height, 1e-9), reason: '${role.name} en');
        expect(arHeight, isNotNull, reason: '${role.name} ar');
        expect(
          (arHeight ?? 0) - (enHeight ?? 0),
          closeTo(_arabicBoost, 1e-9),
          reason: '${role.name} ar - en',
        );
      }
    });

    testWidgets('leaves every other style at the natural line height', (
      tester,
    ) async {
      await readStyles(tester);

      for (final role in AppTextRole.values) {
        if (_designLineHeights.containsKey(role)) continue;
        expect(en[role].height, isNull, reason: '${role.name} en');
        expect(ar[role].height, isNull, reason: '${role.name} ar');
      }
      // A new style with a line height must be added to the table above,
      // with a decision about its Arabic boost.
      Set<AppTextRole> withHeight(AppTextStyles styles) => {
        for (final role in AppTextRole.values)
          if (styles[role].height != null) role,
      };
      expect(withHeight(en), _designLineHeights.keys.toSet());
      expect(withHeight(ar), _designLineHeights.keys.toSet());
    });

    testWidgets('changes nothing else between the languages', (tester) async {
      await readStyles(tester);

      for (final role in AppTextRole.values) {
        expect(ar[role].fontFamily, 'Cairo', reason: role.name);
        expect(ar[role].fontSize, en[role].fontSize, reason: role.name);
        expect(ar[role].fontWeight, en[role].fontWeight, reason: role.name);
        expect(ar[role].color, en[role].color, reason: role.name);
        // TextStyle equality covers every other field (letter spacing,
        // decoration, …); only the line height may differ.
        expect(
          ar[role],
          en[role].copyWith(height: ar[role].height),
          reason: role.name,
        );
      }
    });
  });

  // Research R7: directional alignments mirror the 135° gradient to 225°
  // in Arabic with no extra code.
  group('AppGradients.primary', () {
    test('runs top-left to bottom-right (135°) in LTR', () {
      const gradient = AppGradients.primary;
      expect(gradient.begin.resolve(TextDirection.ltr), Alignment.topLeft);
      expect(gradient.end.resolve(TextDirection.ltr), Alignment.bottomRight);
    });

    test('mirrors to top-right to bottom-left (225°) in RTL', () {
      const gradient = AppGradients.primary;
      expect(gradient.begin.resolve(TextDirection.rtl), Alignment.topRight);
      expect(gradient.end.resolve(TextDirection.rtl), Alignment.bottomLeft);
    });
  });

  // ThemeData.localize merges Material's per-script geometry (sizes, line
  // heights, letter spacing) under the text theme. These read the theme
  // back through Theme.of, after that merge, and require every mapped slot
  // to keep exactly AppTypography's values: natural (null) line heights and
  // letter spacing must not pick up M3's, and Arabic must not get the
  // `tall` geometry.
  group('Theme.of text theme', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('keeps AppTypography geometry in ${locale.languageCode}', (
        tester,
      ) async {
        late TextTheme localized;
        await tester.pumpApp(
          Builder(
            builder: (context) {
              localized = Theme.of(context).textTheme;
              return const SizedBox.shrink();
            },
          ),
          locale: locale,
        );

        final styles = locale.languageCode == 'ar'
            ? AppTypography.ar
            : AppTypography.en;
        final expected = _slots(styles.toTextTheme());
        final actual = _slots(localized);

        expect(actual.keys, expected.keys);
        for (final MapEntry(key: slot, value: style) in expected.entries) {
          final got = actual[slot];
          expect(got?.fontSize, style.fontSize, reason: '$slot fontSize');
          expect(got?.height, style.height, reason: '$slot height');
          expect(
            got?.letterSpacing,
            style.letterSpacing,
            reason: '$slot letterSpacing',
          );
          expect(got?.fontWeight, style.fontWeight, reason: '$slot weight');
          expect(got?.fontFamily, AppTypography.fontFamily, reason: slot);
          // Material still needs the script's baseline to lay text out.
          expect(got?.textBaseline, TextBaseline.alphabetic, reason: slot);
        }

        // The cases the M3 geometry used to change, spelled out.
        expect(localized.bodyLarge!.height, isNull);
        expect(localized.labelLarge!.letterSpacing, isNull);
        expect(localized.bodyMedium!.height, styles.body.height);
      });

      // InputDecorator reads the text theme's baseline with a `!`, so an
      // empty geometry would crash every TextField.
      testWidgets('lays out a bare TextField in ${locale.languageCode}', (
        tester,
      ) async {
        await tester.pumpApp(
          const Material(
            child: TextField(decoration: InputDecoration(errorText: '!')),
          ),
          locale: locale,
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(TextField), findsOneWidget);
      });
    }
  });

  group('scaled tokens', () {
    // Smoke checks only; tokens_test.dart (T020) matches every value.
    testWidgets('spacing keeps its design values and aliases', (
      tester,
    ) async {
      await tester.pumpApp(const SizedBox.shrink());

      expect(AppSpacing.s4, lessThan(AppSpacing.s8));
      expect(AppSpacing.s8, lessThan(AppSpacing.s16));
      expect(AppSpacing.s16, lessThan(AppSpacing.s24));
      expect(AppSpacing.s16, 16);
      expect(AppSpacing.screenMargin, AppSpacing.s20);
    });

    testWidgets('radii and elevation build', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      expect(AppRadii.tag.x, lessThan(AppRadii.bubble.x));
      expect(AppRadii.bubble.x, lessThan(AppRadii.card.x));
      expect(AppRadii.tagBorder, BorderRadius.all(AppRadii.tag));
      expect(AppRadii.cardBorder, BorderRadius.all(AppRadii.card));
      expect(AppRadii.pillBorder, const BorderRadius.all(AppRadii.pill));
      expect(AppShadows.segmentThumb, hasLength(1));
      expect(AppShadows.heroScrim.colors, hasLength(2));
      // Spec 003's one approved exception (A.1).
      expect(AppShadows.welcomeMark, [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: 0.10),
          offset: const Offset(0, 12),
          blurRadius: 32,
        ),
      ]);
    });
  });
}
