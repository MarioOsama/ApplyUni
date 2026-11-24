import 'package:apply_uni_app/app/dev/gallery/sections/foundations_scales_parts.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';

import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// The derived-state tokens, each drawn the way a control uses it.
class StateTokenSamples extends StatelessWidget {
  /// Creates the samples.
  const StateTokenSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final primary = context.appColors.primaryGradient;
    return Wrap(
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s12,
      children: [
        _Labelled(
          label:
              'disabledOpacity ${valueLabel(AppStateTokens.disabledOpacity)}',
          child: Opacity(
            opacity: AppStateTokens.disabledOpacity,
            child: _Fill(gradient: primary),
          ),
        ),
        _Labelled(
          label: 'removedOpacity ${valueLabel(AppStateTokens.removedOpacity)}',
          child: Opacity(
            opacity: AppStateTokens.removedOpacity,
            child: _Fill(gradient: primary),
          ),
        ),
        _Labelled(
          label: _alphaLabel(
            'pressedOverlayOnFilled',
            AppStateTokens.pressedOverlayOnFilled,
          ),
          child: _Fill(
            gradient: primary,
            overlay: AppStateTokens.pressedOverlayOnFilled,
          ),
        ),
        _Labelled(
          label: _alphaLabel(
            'pressedOverlayOnLight',
            AppStateTokens.pressedOverlayOnLight,
          ),
          child: _Fill(
            color: AppColors.white,
            overlay: AppStateTokens.pressedOverlayOnLight,
          ),
        ),
        _Labelled(
          label:
              'loadingIndicatorSize '
              '${valueLabel(AppStateTokens.loadingIndicatorSize)}, '
              'stroke ${valueLabel(AppStateTokens.loadingStroke)}',
          child: SizedBox(
            width: AppStateTokens.loadingIndicatorSize,
            height: AppStateTokens.loadingIndicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: AppStateTokens.loadingStroke,
              color: AppColors.navy,
            ),
          ),
        ),
        _Labelled(
          label:
              'focusRingWidth ${valueLabel(AppStateTokens.focusRingWidth)}, '
              'gap ${valueLabel(AppStateTokens.focusRingGap)}',
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadii.pillBorder,
              border: Border.all(
                color: AppColors.navy,
                width: AppStateTokens.focusRingWidth,
              ),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.all(AppStateTokens.focusRingGap),
              child: const _Fill(color: AppColors.white, label: 'Ring'),
            ),
          ),
        ),
        Text(
          'Overlay opacity is read from each token.',
          style: text.meta,
        ),
      ],
    );
  }

  static String _alphaLabel(String name, Color color) =>
      '$name ${(color.a * 100).round()}%';
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.cardCompactWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.appText.meta),
          SizedBox(height: AppSpacing.s4),
          child,
        ],
      ),
    );
  }
}

class _Fill extends StatelessWidget {
  const _Fill({this.gradient, this.color, this.overlay, this.label});

  final Gradient? gradient;
  final Color? color;
  final Color? overlay;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final onFilled = gradient != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        borderRadius: AppRadii.pillBorder,
        border: onFilled
            ? null
            : Border.all(color: AppColors.line, width: AppStrokes.hairline),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: overlay,
          borderRadius: AppRadii.pillBorder,
        ),
        child: SizedBox(
          width: double.infinity,
          height: AppSizes.chipMd,
          child: Center(
            child: Text(
              label ?? 'Button',
              style: context.appText.label.copyWith(
                color: onFilled ? AppColors.white : AppColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
