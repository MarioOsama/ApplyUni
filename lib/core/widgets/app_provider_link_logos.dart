import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/provider_logo.dart';
import 'package:flutter/material.dart';

/// The provider's logo and the ApplyUni mark, each on a white round tile and
/// joined by a link icon: the top of Link account and Link your existing
/// account (spec 009, A.19, A.23).
///
/// It is a picture, not a control. Screen readers hear [label] once, with
/// the logos and the icon left out.
class AppProviderLinkLogos extends StatelessWidget {
  /// Creates the pair for [provider], announced as [label], such as "Google
  /// and ApplyUni".
  const AppProviderLinkLogos({
    required this.provider,
    required this.label,
    super.key,
  });

  /// Whose logo is on the first tile.
  final SocialProvider provider;

  /// What screen readers hear for the pair.
  final String label;

  /// The ApplyUni mark, from the design export (`applyuni-mark.png`).
  static const AssetImage mark = AssetImage(
    'assets/images/brand/applyuni_mark.png',
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s10,
          children: [
            _Tile(
              child: ProviderLogo(
                provider: provider,
                size: AppIconSizes.providerLinkLogo,
              ),
            ),
            Icon(
              AppIcons.link2,
              size: AppIconSizes.providerLinkIcon,
              color: AppColors.slate,
            ),
            _Tile(
              child: ClipRRect(
                borderRadius: AppRadii.tagBorder,
                child: Image(
                  image: mark,
                  width: AppSizes.providerLinkMark,
                  height: AppSizes.providerLinkMark,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
      ),
      child: SizedBox.square(
        dimension: AppSizes.providerLinkTile,
        child: Center(child: child),
      ),
    );
  }
}
