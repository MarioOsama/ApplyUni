import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/src/logo_tile.dart';
import 'package:flutter/widgets.dart';

enum _LogoTileSize { header, compact, column, bar }

/// A university's logo on its white tile with a Line hairline, the same
/// tile list rows and cards draw (spec 005, Maro 2026-11-08).
///
/// - [AppLogoTile.header]: 56, for a university's details (U.7).
/// - [AppLogoTile.compact]: 48, for a programme's university header
///   (P.1), inside `AppUniversityHeader`.
/// - [AppLogoTile.column]: 40, for the head of a comparison's column (C.1,
///   spec 006, Maro 2026-11-12).
/// - [AppLogoTile.bar]: 36, beside a back bar's title (P.2), passed as
///   `AppAppBar.back`'s `logo`.
///
/// A null [image] keeps the tile's size with the placeholder. The logo is
/// fitted whole, never cropped. It is announced as [semanticLabel] when
/// one is given (spec 005, FR-039), and left out of semantics otherwise.
class AppLogoTile extends StatelessWidget {
  /// U.7's 56 logo tile.
  const AppLogoTile.header({
    required this.image,
    this.semanticLabel,
    super.key,
  }) : _size = _LogoTileSize.header;

  /// P.1's 48 logo tile.
  const AppLogoTile.compact({
    required this.image,
    this.semanticLabel,
    super.key,
  }) : _size = _LogoTileSize.compact;

  /// C.1's 40 logo tile, at the head of a comparison's column.
  const AppLogoTile.column({
    required this.image,
    this.semanticLabel,
    super.key,
  }) : _size = _LogoTileSize.column;

  /// A back bar's 36 logo tile.
  const AppLogoTile.bar({
    required this.image,
    this.semanticLabel,
    super.key,
  }) : _size = _LogoTileSize.bar;

  /// The logo, or null for the placeholder.
  final ImageProvider? image;

  /// What a screen reader announces for the logo, or null to leave it out.
  final String? semanticLabel;

  final _LogoTileSize _size;

  @override
  Widget build(BuildContext context) => switch (_size) {
    _LogoTileSize.header => LogoTile(
      image: image,
      semanticLabel: semanticLabel,
      size: AppSizes.logoHeader,
      radius: AppRadii.logoHeader,
    ),
    _LogoTileSize.compact => LogoTile(
      image: image,
      semanticLabel: semanticLabel,
      size: AppSizes.logoProgramme,
      radius: AppRadii.logoProgramme,
    ),
    // The list row's 40 and 10, the size and corner the C.1 export draws.
    _LogoTileSize.column => LogoTile(
      image: image,
      semanticLabel: semanticLabel,
      size: AppSizes.logoRow,
      radius: AppRadii.logo,
    ),
    _LogoTileSize.bar => LogoTile(
      image: image,
      semanticLabel: semanticLabel,
      size: AppSizes.logoBar,
      radius: AppRadii.logoBar,
    ),
  };
}
