import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// A catalogue list's placeholders while it loads (U.8): three card
/// skeletons inside the screen margins.
///
/// Screen readers hear one "Loading" instead of three.
class CatalogueSkeleton extends StatelessWidget {
  /// Creates the placeholders.
  const CatalogueSkeleton({super.key});

  /// How many cards U.8 draws.
  static const int cards = 3;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingLabel,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenMargin,
            vertical: AppSpacing.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards; i++) ...[
                if (i > 0) SizedBox(height: AppSpacing.s12),
                const AppSkeletonCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
