import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_provider_brand.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/provider_logo.dart';
import 'package:flutter/material.dart';

/// The small "Signed in with Google" pill above the title of Complete your
/// account (spec 009, A.17/A.18): the provider's logo and a label.
///
/// Each follows its provider's branding like `AppProviderButton`: Apple is a
/// black pill with a white logo and label, Google a white pill with the
/// four-colour G and dark grey text on the app's hairline. It is a label, not
/// a control: it takes no taps, and screen readers read [label] once, with
/// the logo left out.
class AppProviderPill extends StatelessWidget {
  /// Creates the pill of [provider] saying [label], such as "Signed in with
  /// Google".
  const AppProviderPill({
    required this.provider,
    required this.label,
    super.key,
  });

  /// Whose pill this is.
  final SocialProvider provider;

  /// The visible text.
  final String label;

  @override
  Widget build(BuildContext context) {
    final isApple = provider == SocialProvider.apple;
    final foreground = isApple
        ? AppProviderBrand.appleContent
        : AppProviderBrand.googleText;
    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isApple
                ? AppProviderBrand.appleFill
                : AppProviderBrand.googleFill,
            borderRadius: AppRadii.pillBorder,
            border: isApple
                ? null
                : Border.all(
                    color: AppColors.lineStrong,
                    width: AppStrokes.hairline,
                  ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: AppSizes.providerPillHeight,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s10,
                vertical: AppSpacing.s2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.s4,
                children: [
                  ProviderLogo(
                    provider: provider,
                    size: AppIconSizes.providerPillLogo,
                  ),
                  Flexible(
                    child: Text(
                      label,
                      style: context.appText.badge.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
