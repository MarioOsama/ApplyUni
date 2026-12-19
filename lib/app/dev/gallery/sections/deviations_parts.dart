import 'package:apply_uni_app/app/dev/gallery/sections/color_swatch_parts.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// The weakest white-on-stop contrast of [gradient].
double _weakestWhiteContrast(LinearGradient gradient) => gradient.colors
    .map((stop) => contrastRatio(AppColors.white, stop))
    .reduce((a, b) => a < b ? a : b);

/// The export and adopted primary gradients with their contrast.
class GradientPair extends StatelessWidget {
  /// Creates the sample.
  const GradientPair({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GradientButton(
          caption: 'export (raspberry to raspberryLight)',
          gradient: AppGradients.exportPrimary,
        ),
        SizedBox(height: AppSpacing.s12),
        const _GradientButton(
          caption: 'adopted (raspberryDeep to raspberry)',
          gradient: AppGradients.primary,
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.caption, required this.gradient});

  final String caption;
  final LinearGradient gradient;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final stops = gradient.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: AppRadii.pillBorder,
          ),
          child: SizedBox(
            width: double.infinity,
            height: AppSizes.buttonHeight,
            child: Center(
              child: Text(
                'Apply now',
                style: text.button.copyWith(color: AppColors.white),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s4),
        Text(
          '$caption, weakest stop '
          '${ratioLabel(_weakestWhiteContrast(gradient))}',
          style: text.meta,
        ),
        Text(
          [
            for (final stop in stops) '${hexOf(stop)} ${_whiteRatio(stop)}',
          ].join(', '),
          style: text.meta,
        ),
      ],
    );
  }
}

/// Slate and Slate Dark on Ghost and Blush.
class SlateMatrix extends StatelessWidget {
  /// Creates the sample.
  const SlateMatrix({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, background) in const [
          ('Ghost', AppColors.ghost),
          ('Blush', AppColors.blush),
        ]) ...[
          Row(
            children: [
              Expanded(
                child: _SlateSample(
                  surface: name,
                  background: background,
                  tokenName: 'slate',
                  foreground: AppColors.slate,
                ),
              ),
              SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _SlateSample(
                  surface: name,
                  background: background,
                  tokenName: 'slateDark',
                  foreground: AppColors.slateDark,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s8),
        ],
      ],
    );
  }
}

class _SlateSample extends StatelessWidget {
  const _SlateSample({
    required this.surface,
    required this.background,
    required this.tokenName,
    required this.foreground,
  });

  final String surface;
  final Color background;
  final String tokenName;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadii.fieldBorder,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(AppSpacing.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Secondary text',
              style: text.body.copyWith(color: foreground),
            ),
            Text(
              '$tokenName on $surface '
              '${ratioLabel(contrastRatio(foreground, background))}',
              style: text.meta.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

String _whiteRatio(Color stop) =>
    ratioLabel(contrastRatio(AppColors.white, stop));
