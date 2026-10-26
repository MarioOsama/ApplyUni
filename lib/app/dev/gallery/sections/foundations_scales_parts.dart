import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// A scaled value as text without a trailing `.0`.
String valueLabel(double value) {
  final fixed = value.toStringAsFixed(1);
  return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
}

/// A token name beside a text value.
class TextRow extends StatelessWidget {
  /// Creates a row of [name] and [value].
  const TextRow({required this.name, required this.value, super.key});

  /// The token name.
  final String name;

  /// The value, already formatted.
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return Row(
      children: [
        Expanded(child: Text(name, style: text.label)),
        SizedBox(width: AppSpacing.s8),
        Text(value, style: text.meta),
      ],
    );
  }
}

/// A token name beside its numeric value.
class NumberRow extends StatelessWidget {
  /// Creates a row of [name] and [value].
  const NumberRow({required this.name, required this.value, super.key});

  /// The token name.
  final String name;

  /// The token value in points.
  final double value;

  @override
  Widget build(BuildContext context) =>
      TextRow(name: name, value: valueLabel(value));
}

/// A spacing token drawn as a bar of its own width.
class SpacingBarRow extends StatelessWidget {
  /// Creates a bar for [name] of width [value].
  const SpacingBarRow({required this.name, required this.value, super.key});

  /// The token name.
  final String name;

  /// The token value in points.
  final double value;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return Row(
      children: [
        SizedBox(
          width: AppSizes.prefixBoxWidth,
          child: Text(name, style: text.label),
        ),
        DecoratedBox(
          decoration: BoxDecoration(color: context.appColors.primary),
          child: SizedBox(width: value, height: AppSpacing.s12),
        ),
        SizedBox(width: AppSpacing.s8),
        Text(valueLabel(value), style: text.meta),
      ],
    );
  }
}

/// A radius token drawn on a square.
class RadiusSample extends StatelessWidget {
  /// Creates a square rounded by [radius].
  const RadiusSample({required this.name, required this.radius, super.key});

  /// The token name.
  final String name;

  /// The token value.
  final Radius radius;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.blush,
            borderRadius: BorderRadius.all(radius),
            border: Border.all(
              color: AppColors.blushLine,
              width: AppStrokes.outline,
            ),
          ),
          child: SizedBox(width: AppSizes.logoFull, height: AppSizes.logoFull),
        ),
        SizedBox(height: AppSpacing.s4),
        Text(name, style: text.meta),
        Text(valueLabel(radius.x), style: text.meta),
      ],
    );
  }
}

/// A stroke token drawn as a line of its own thickness.
class StrokeRow extends StatelessWidget {
  /// Creates a line for [name] of thickness [value].
  const StrokeRow({required this.name, required this.value, super.key});

  /// The token name.
  final String name;

  /// The token value in points.
  final double value;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return Row(
      children: [
        SizedBox(
          width: AppSizes.prefixBoxWidth,
          child: Text(name, style: text.label),
        ),
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.navy),
            child: SizedBox(height: value),
          ),
        ),
        SizedBox(width: AppSpacing.s8),
        Text(valueLabel(value), style: text.meta),
      ],
    );
  }
}

/// `AppShadows.segmentThumb` under a white chip.
class ShadowSample extends StatelessWidget {
  /// Creates the sample.
  const ShadowSample({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.all(AppSpacing.s8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: AppRadii.pillBorder,
          boxShadow: AppShadows.segmentThumb,
        ),
        child: SizedBox(width: AppSizes.photoFull, height: AppSizes.chipMd),
      ),
    );
  }
}

/// `AppShadows.heroScrim` over a stand-in photo.
class ScrimSample extends StatelessWidget {
  /// Creates the sample.
  const ScrimSample({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadii.cardBorder,
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.blushLine),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: AppShadows.heroScrim),
          child: SizedBox(
            width: double.infinity,
            height: AppSizes.photoFull,
          ),
        ),
      ),
    );
  }
}
