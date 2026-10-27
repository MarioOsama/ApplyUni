import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_language_switch.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/onboarding_dots.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/welcome_picture.dart';
import 'package:flutter/material.dart';

/// Welcome (A.1), the first screen on a first launch (FR-031): the logo
/// and the language pill, the picture, the pitch, step 1 of 3, "Start
/// exploring" and "I already have an account".
///
/// The pill switches the app's language at once, and `LocaleCubit` keeps
/// it (FR-032). Navigation is passed in by the route, so the page doesn't
/// depend on the router.
class WelcomePage extends StatelessWidget {
  /// Creates the page.
  const WelcomePage({
    required this.onStart,
    required this.onHaveAccount,
    super.key,
  });

  /// Opens How it works.
  final VoidCallback onStart;

  /// Opens Sign in.
  final VoidCallback onHaveAccount;

  /// The onboarding step Welcome is.
  static const int step = 1;

  /// The number of onboarding steps: Welcome, How it works, Create account.
  static const int steps = 3;

  /// The full-colour logo bundled for the root nav bar (002, T003).
  static const AssetImage logo = AssetImage(
    'assets/images/brand/applyuni_logo_fullcolour.png',
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    return AppScaffold(
      background: AppColors.white,
      scrollable: false,
      body: AuthFillScroll(
        padding: EdgeInsetsDirectional.only(
          top: AppSizes.navTopRoot,
          bottom: AppSpacing.s12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Image(
                  image: logo,
                  width: AppSizes.welcomeLogoWidth,
                  height: AppSizes.welcomeLogoHeight,
                  fit: BoxFit.contain,
                  semanticLabel: l10n.appTitle,
                ),
                SizedBox(width: AppSpacing.s8),
                const Spacer(),
                AppLanguagePill(
                  label: AuthLanguageSwitch.label(context),
                  onTap: () => AuthLanguageSwitch.toggle(context),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.s20),
            // As tall as the screen allows; on a short screen it shrinks to
            // its own height and the page scrolls instead.
            const Expanded(child: WelcomePicture()),
            Padding(
              // The text insets 24: the scaffold's 20 plus 4 (A.1).
              padding: EdgeInsetsDirectional.only(
                top: AppSpacing.s24,
                start: AppSpacing.s4,
                end: AppSpacing.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s10,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.welcomeTitle,
                      style: text.hero.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  Text(
                    l10n.welcomeBody,
                    style: text.body.copyWith(color: AppColors.navy),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(top: AppSpacing.s4),
                    child: const OnboardingDots(step: step, total: steps),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.s20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s10,
              children: [
                AppButton.primary(label: l10n.welcomeStart, onPressed: onStart),
                AppButton.outline(
                  label: l10n.welcomeHaveAccount,
                  onPressed: onHaveAccount,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
