import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/src/logo_tile.dart';
import 'package:flutter/widgets.dart';

enum _LogoTileSize { header, compact, bar }

/// A university's logo on its white tile with a Line hairline, the same
/// tile list rows and cards draw (spec 005, Maro 2026-11-08).
///
/// - [AppLogoTile.header]: 56, for a university's details (U.7).
/// - [AppLogoTile.compact]: 48, for a programme's university header
///   (P.1), inside `AppUniversityHeader`.
/// - [AppLogoTile.bar]: 36, beside a back bar's title (P.2), passed as
///   `AppAppBar.back`'s `logo`.
///
/// A null [image] keeps the tile's size with the placeholder. The logo is
/// fitted whole, never cropped, and decorative: the name beside it already
/// says whose logo it is.
class AppLogoTile extends StatelessWidget {
  /// U.7's 56 logo tile.
  const AppLogoTile.header({required this.image, super.key})
    : _size = _LogoTileSize.header;

  /// P.1's 48 logo tile.
  const AppLogoTile.compact({required this.image, super.key})
    : _size = _LogoTileSize.compact;

  /// A back bar's 36 logo tile.
  const AppLogoTile.bar({required this.image, super.key})
    : _size = _LogoTileSize.bar;

  /// The logo, or null for the placeholder.
  final ImageProvider? image;

  final _LogoTileSize _size;

  @override
  Widget build(BuildContext context) => switch (_size) {
    _LogoTileSize.header => LogoTile(
      image: image,
      size: AppSizes.logoHeader,
      radius: AppRadii.logoHeader,
    ),
    _LogoTileSize.compact => LogoTile(
      image: image,
      size: AppSizes.logoProgramme,
      radius: AppRadii.logoProgramme,
    ),
    _LogoTileSize.bar => LogoTile(
      image: image,
      size: AppSizes.logoBar,
      radius: AppRadii.logoBar,
    ),
  };
}
