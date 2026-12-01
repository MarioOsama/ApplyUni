import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_skeleton_fractions.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The preview while the file opens (D.17; spec 007 US6): a pale page with
/// a few text bars under a shimmer, and a spinner with "Opening…" under it.
///
/// It fills the area between the bars on the Line colour, and screen
/// readers hear "Opening…" once, not the shapes.
class DocumentPreviewLoading extends StatelessWidget {
  /// Creates the placeholder.
  const DocumentPreviewLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ColoredBox(
      color: AppColors.line,
      child: Semantics(
        container: true,
        liveRegion: true,
        label: context.l10n.documentsPreviewOpening,
        excludeSemantics: true,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenMargin,
            vertical: AppSpacing.sectionGap,
          ),
          child: Column(
            children: [
              const Spacer(),
              Expanded(
                flex: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.ghost,
                    borderRadius: AppRadii.tagBorder,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.all(AppSpacing.s24),
                    child: AppShimmer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _bar(AppSkeletonFractions.headerTitle, colors),
                          for (final fraction
                              in AppSkeletonFractions.rowLineA) ...[
                            SizedBox(height: AppSpacing.s12),
                            _bar(fraction, colors),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.s16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: AppStateTokens.loadingIndicatorSize,
                    child: CircularProgressIndicator(
                      strokeWidth: AppStateTokens.loadingStroke,
                      color: AppColors.navy,
                    ),
                  ),
                  SizedBox(width: AppSpacing.s10),
                  Text(
                    context.l10n.documentsPreviewOpening,
                    style: context.appText.body.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(double fraction, AppColorsExtension colors) =>
      FractionallySizedBox(
        widthFactor: fraction,
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(
          height: AppSizes.skeletonBar,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.shimmerBase,
              borderRadius: AppRadii.pillBorder,
            ),
          ),
        ),
      );
}
