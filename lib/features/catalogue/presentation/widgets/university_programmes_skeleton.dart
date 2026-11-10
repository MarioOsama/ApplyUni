import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_rows_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/skeleton_bar.dart';
import 'package:flutter/widgets.dart';

/// P.7's placeholders under the header while the first page loads (spec
/// 005 US4): the count line's bar, then a card of three rows.
///
/// Screen readers hear one "Loading".
class UniversityProgrammesSkeleton extends StatelessWidget {
  /// Creates the placeholders.
  const UniversityProgrammesSkeleton({super.key});

  // P.7's count bar: 200 of the 362 the body gives it.
  static const double _countBar = 0.55;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingLabel,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppShimmer(
              child: SkeletonBar(
                fraction: _countBar,
                height: AppSizes.skeletonBarTitle,
                color: AppColors.line,
              ),
            ),
            SizedBox(height: AppSpacing.s12),
            const ProgrammeRowsSkeleton(),
          ],
        ),
      ),
    );
  }
}
