import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_tone_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const light = AppColorsExtension.light;

  group('AppColorsExtension.light', () {
    test('maps each status tone to its data-model §1 pair', () {
      expect(
        light.statusRose,
        const AppToneColors(
          background: AppColors.blush,
          foreground: AppColors.raspberryDeep,
        ),
      );
      expect(
        light.statusApricot,
        const AppToneColors(
          background: AppColors.plumage2,
          foreground: AppColors.navy,
        ),
      );
      expect(
        light.statusNeutral,
        const AppToneColors(
          background: AppColors.ghost,
          foreground: AppColors.navy,
        ),
      );
      expect(
        light.statusClosed,
        const AppToneColors(
          background: AppColors.line,
          foreground: AppColors.navy,
        ),
      );
      expect(
        light.statusSuccess,
        const AppToneColors(
          background: AppColors.successTint,
          foreground: AppColors.successOnTint,
        ),
      );
    });

    test('uses the adopted gradient, not the export one', () {
      expect(light.primaryGradient, AppGradients.primary);
      expect(light.primaryGradient.colors, [
        AppColors.raspberryDeep,
        AppColors.raspberry,
      ]);
    });
  });

  group('copyWith', () {
    // A colour no role uses, so a replaced field is unmistakable.
    const probe = AppColors.controlSoft;
    const probeTone = AppToneColors(background: probe, foreground: probe);
    const probeGradient = LinearGradient(colors: [probe, probe]);

    final readers = <String, Object Function(AppColorsExtension)>{
      'primary': (e) => e.primary,
      'primaryGradient': (e) => e.primaryGradient,
      'error': (e) => e.error,
      'errorSurface': (e) => e.errorSurface,
      'errorBorder': (e) => e.errorBorder,
      'success': (e) => e.success,
      'successSurface': (e) => e.successSurface,
      'warning': (e) => e.warning,
      'warningSurface': (e) => e.warningSurface,
      'info': (e) => e.info,
      'infoInverse': (e) => e.infoInverse,
      'textPrimary': (e) => e.textPrimary,
      'textSecondary': (e) => e.textSecondary,
      'textSecondaryOnTint': (e) => e.textSecondaryOnTint,
      'statusRose': (e) => e.statusRose,
      'statusApricot': (e) => e.statusApricot,
      'statusNeutral': (e) => e.statusNeutral,
      'statusClosed': (e) => e.statusClosed,
      'statusSuccess': (e) => e.statusSuccess,
      'plumage': (e) => e.plumage,
      'shimmerBase': (e) => e.shimmerBase,
      'shimmerHighlight': (e) => e.shimmerHighlight,
    };

    final copies = <String, (AppColorsExtension, Object)>{
      'primary': (light.copyWith(primary: probe), probe),
      'primaryGradient': (
        light.copyWith(primaryGradient: probeGradient),
        probeGradient,
      ),
      'error': (light.copyWith(error: probe), probe),
      'errorSurface': (light.copyWith(errorSurface: probe), probe),
      'errorBorder': (light.copyWith(errorBorder: probe), probe),
      'success': (light.copyWith(success: probe), probe),
      'successSurface': (light.copyWith(successSurface: probe), probe),
      'warning': (light.copyWith(warning: probe), probe),
      'warningSurface': (light.copyWith(warningSurface: probe), probe),
      'info': (light.copyWith(info: probe), probe),
      'infoInverse': (light.copyWith(infoInverse: probe), probe),
      'textPrimary': (light.copyWith(textPrimary: probe), probe),
      'textSecondary': (light.copyWith(textSecondary: probe), probe),
      'textSecondaryOnTint': (
        light.copyWith(textSecondaryOnTint: probe),
        probe,
      ),
      'statusRose': (light.copyWith(statusRose: probeTone), probeTone),
      'statusApricot': (light.copyWith(statusApricot: probeTone), probeTone),
      'statusNeutral': (light.copyWith(statusNeutral: probeTone), probeTone),
      'statusClosed': (light.copyWith(statusClosed: probeTone), probeTone),
      'statusSuccess': (light.copyWith(statusSuccess: probeTone), probeTone),
      'plumage': (light.copyWith(plumage: const [probe]), const [probe]),
      'shimmerBase': (light.copyWith(shimmerBase: probe), probe),
      'shimmerHighlight': (light.copyWith(shimmerHighlight: probe), probe),
    };

    test('covers every field', () {
      expect(copies.keys, unorderedEquals(readers.keys));
    });

    for (final MapEntry(key: name, value: (copy, expected)) in copies.entries) {
      test('replaces $name and keeps every other field', () {
        // 'covers every field' above guarantees the reader exists.
        final readField = readers[name]!;
        expect(readField(copy), expected);
        expect(readField(light), isNot(expected));
        for (final MapEntry(key: other, value: read) in readers.entries) {
          if (other != name) expect(read(copy), read(light), reason: other);
        }
      });
    }
  });

  group('lerp', () {
    final other = light.copyWith(
      primary: AppColors.navy,
      statusRose: const AppToneColors(
        background: AppColors.white,
        foreground: AppColors.ink,
      ),
      plumage: const [
        AppColors.ink,
        AppColors.ink,
        AppColors.ink,
        AppColors.ink,
        AppColors.ink,
      ],
      primaryGradient: AppGradients.exportPrimary,
    );

    test('at 0 is the start and at 1 is the end', () {
      expect(light.lerp(other, 0).primary, light.primary);
      expect(light.lerp(other, 1).primary, other.primary);
      expect(light.lerp(other, 0).statusRose, light.statusRose);
      expect(light.lerp(other, 1).statusRose, other.statusRose);
      expect(light.lerp(other, 0).plumage, light.plumage);
      expect(light.lerp(other, 1).plumage, other.plumage);
      expect(
        light.lerp(other, 1).primaryGradient.colors,
        AppGradients.exportPrimary.colors,
      );
    });

    test('at 0.5 blends colours, tones, plumage and the gradient', () {
      final mid = light.lerp(other, 0.5);

      expect(mid.primary, Color.lerp(light.primary, other.primary, 0.5));
      // Color.lerp is only null when both ends are null.
      expect(
        mid.statusRose,
        AppToneColors(
          background: Color.lerp(AppColors.blush, AppColors.white, 0.5)!,
          foreground: Color.lerp(AppColors.raspberryDeep, AppColors.ink, 0.5)!,
        ),
      );
      expect(mid.plumage, [
        for (final color in light.plumage)
          Color.lerp(color, AppColors.ink, 0.5),
      ]);
      expect(
        mid.primaryGradient.colors.first,
        Color.lerp(AppColors.raspberryDeep, AppColors.raspberry, 0.5),
      );
      // Both ends are directional, so the blend keeps mirroring in RTL.
      expect(mid.primaryGradient.begin, AlignmentDirectional.topStart);
      // Fields that are equal at both ends stay put.
      expect(mid.info, light.info);
    });

    test('with null returns itself', () {
      expect(light.lerp(null, 0.5), same(light));
    });
  });

  testWidgets('context.appColors reads the extension from the theme', (
    tester,
  ) async {
    late AppColorsExtension resolved;

    await tester.pumpWidget(
      Theme(
        data: ThemeData(extensions: const [AppColorsExtension.light]),
        child: Builder(
          builder: (context) {
            resolved = context.appColors;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(resolved, same(AppColorsExtension.light));
  });
}
