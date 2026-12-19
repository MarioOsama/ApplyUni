import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_provider_brand.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/provider_logo.dart';
import 'package:flutter/material.dart';

/// The round tile before a Connected accounts row (ST.4): a navy envelope on
/// Ghost for email and password, and each provider's logo the way its
/// branding sets it (Google on white with a hairline, Apple on black).
///
/// It is decoration: the row's texts name the method.
class ConnectedAccountTile extends StatelessWidget {
  /// Creates the tile for [provider], or for email and password when null.
  const ConnectedAccountTile({this.provider, super.key});

  /// The provider whose logo it draws, or null for the envelope.
  final SocialProvider? provider;

  @override
  Widget build(BuildContext context) {
    final provider = this.provider;
    final (fill, border) = switch (provider) {
      null => (AppColors.ghost, null),
      SocialProvider.google => (AppProviderBrand.googleFill, AppColors.line),
      SocialProvider.apple => (AppProviderBrand.appleFill, null),
    };
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: border == null
              ? null
              : Border.all(color: border, width: AppStrokes.hairline),
        ),
        child: SizedBox.square(
          dimension: AppSizes.logoRow,
          child: Center(
            child: provider == null
                ? Icon(
                    AppIcons.mail,
                    size: AppIconSizes.row,
                    color: AppColors.navy,
                  )
                : ProviderLogo(provider: provider, size: AppIconSizes.row),
          ),
        ),
      ),
    );
  }
}
