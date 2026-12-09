import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:flutter/material.dart';

/// One chip per sign-in method this phone knows for the account: Password,
/// Google, Apple (spec 009, FR-034, PR.1, PR.3).
///
/// Google and Apple use their brand pills (`AppProviderPill`); Password is a
/// neutral pill with a key. The chips wrap onto a second line rather than
/// overflow. It draws nothing when no method is known, which the app never
/// reaches: a signed-in account has at least the one it signed in with.
class SignInMethodChips extends StatelessWidget {
  /// Creates the chips for [methods].
  const SignInMethodChips({required this.methods, super.key});

  /// The methods the account is known to have.
  final SignInMethods methods;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        if (methods.password) const _PasswordChip(),
        if (methods.google)
          AppProviderPill(
            provider: SocialProvider.google,
            label: SocialProvider.google.brandName,
          ),
        if (methods.apple)
          AppProviderPill(
            provider: SocialProvider.apple,
            label: SocialProvider.apple.brandName,
          ),
      ],
    );
  }
}

/// The Password chip: the pills' size, on Ghost with a hairline.
class _PasswordChip extends StatelessWidget {
  const _PasswordChip();

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.authPasswordLabel;
    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.ghost,
            borderRadius: AppRadii.pillBorder,
            border: Border.all(
              color: AppColors.lineStrong,
              width: AppStrokes.hairline,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSizes.providerPillHeight),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s10,
                vertical: AppSpacing.s2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.s4,
                children: [
                  Icon(
                    AppIcons.keyRound,
                    size: AppIconSizes.providerPillLogo,
                    color: AppColors.navy,
                  ),
                  Flexible(
                    child: Text(
                      label,
                      style: context.appText.badge.copyWith(
                        color: AppColors.navy,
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
