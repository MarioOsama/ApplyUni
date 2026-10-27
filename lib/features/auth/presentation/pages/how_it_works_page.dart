import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/how_it_works_steps.dart';
import 'package:flutter/material.dart';

/// How it works (A.2), step 2 of 3 on a first launch: the four steps of
/// applying, a note on what happens after, and "Continue" to Create
/// account (FR-031).
///
/// Navigation is passed in by the route, so the page doesn't depend on the
/// router.
class HowItWorksPage extends StatelessWidget {
  /// Creates the page.
  const HowItWorksPage({
    required this.onBack,
    required this.onContinue,
    super.key,
  });

  /// Goes back to Welcome.
  final VoidCallback onBack;

  /// Opens Create account as step 3 of 3.
  final VoidCallback onContinue;

  /// The onboarding step How it works is.
  static const int step = 2;

  /// The number of onboarding steps.
  static const int steps = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      background: AppColors.white,
      navBar: AuthTopBar.back(onBack: onBack, step: step, total: steps),
      scrollable: false,
      body: AuthFillScroll(
        padding: EdgeInsetsDirectional.only(
          top: AppSpacing.s24 + AppSpacing.s4,
          bottom: AppSpacing.s12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s18,
          children: [
            Padding(
              // The content insets 24, the scaffold's 20 plus 4; the button
              // keeps the screen margin (A.2).
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s18,
                children: [
                  AuthTitle(
                    title: l10n.howItWorksTitle,
                    subtitle: l10n.howItWorksSubtitle,
                  ),
                  const HowItWorksSteps(),
                  AppBanner.tint(body: l10n.howItWorksFootnote),
                ],
              ),
            ),
            // At the bottom of the screen when the steps fit (A.2).
            const Spacer(),
            AppButton.primary(
              label: l10n.howItWorksContinue,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}
