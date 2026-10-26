import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/foundations_scales_parts.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/foundations_state_tokens_parts.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/material.dart';

/// The gallery's "Scales" section: spacing, radii, sizes, strokes, shadows,
/// motion and the derived state tokens.
class FoundationsScalesSection extends StatelessWidget {
  /// Creates the section.
  const FoundationsScalesSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Scales';

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'AppSpacing',
          child: _Rows([
            for (final (name, value) in _spacing)
              SpacingBarRow(name: name, value: value),
          ]),
        ),
        GallerySpecimen(
          label: 'AppRadii',
          child: Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s12,
            children: [
              for (final (name, radius) in _radii)
                RadiusSample(name: name, radius: radius),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'AppSizes (minTapTarget is unscaled)',
          child: _Rows([
            for (final (name, value) in _sizes)
              NumberRow(name: name, value: value),
          ]),
        ),
        GallerySpecimen(
          label: 'AppStrokes',
          child: _Rows([
            for (final (name, value) in _strokes)
              StrokeRow(name: name, value: value),
          ]),
        ),
        const GallerySpecimen(
          label: 'AppShadows.segmentThumb',
          child: ShadowSample(),
        ),
        const GallerySpecimen(
          label: 'AppShadows.heroScrim, over a photo',
          child: ScrimSample(),
        ),
        GallerySpecimen(
          label: 'AppMotion',
          child: _Rows([
            TextRow(
              name: 'shimmerPeriod',
              value: ltr('${AppMotion.shimmerPeriod.inMilliseconds} ms'),
            ),
            TextRow(
              name: 'stateChange',
              value: ltr('${AppMotion.stateChange.inMilliseconds} ms'),
            ),
          ]),
        ),
        const GallerySpecimen(
          label: 'AppStateTokens',
          tag: GalleryTag.derived,
          child: StateTokenSamples(),
        ),
      ],
    );
  }

  // Names are literals because Dart cannot reflect over the token classes;
  // every value is the token's own.
  static final List<(String, double)> _spacing = [
    ('s2', AppSpacing.s2),
    ('s4', AppSpacing.s4),
    ('s6', AppSpacing.s6),
    ('s8', AppSpacing.s8),
    ('s10', AppSpacing.s10),
    ('s12', AppSpacing.s12),
    ('s14', AppSpacing.s14),
    ('s16', AppSpacing.s16),
    ('s18', AppSpacing.s18),
    ('s20', AppSpacing.s20),
    ('s22', AppSpacing.s22),
    ('s24', AppSpacing.s24),
    ('screenMargin', AppSpacing.screenMargin),
    ('cardPadding', AppSpacing.cardPadding),
    ('rowPaddingX', AppSpacing.rowPaddingX),
    ('rowPaddingY', AppSpacing.rowPaddingY),
    ('sectionGap', AppSpacing.sectionGap),
  ];

  static final List<(String, Radius)> _radii = [
    ('badgeSmall', AppRadii.badgeSmall),
    ('badge', AppRadii.badge),
    ('tag', AppRadii.tag),
    ('logo', AppRadii.logo),
    ('bubble', AppRadii.bubble),
    ('field', AppRadii.field),
    ('card', AppRadii.card),
    ('cardLarge', AppRadii.cardLarge),
    ('sheet', AppRadii.sheet),
    ('pill', AppRadii.pill),
  ];

  static final List<(String, double)> _sizes = [
    ('minTapTarget', AppSizes.minTapTarget),
    ('buttonHeight', AppSizes.buttonHeight),
    ('buttonSecondaryHeight', AppSizes.buttonSecondaryHeight),
    ('iconButton', AppSizes.iconButton),
    ('floatingButton', AppSizes.floatingButton),
    ('fieldHeight', AppSizes.fieldHeight),
    ('prefixBoxWidth', AppSizes.prefixBoxWidth),
    ('chipMd', AppSizes.chipMd),
    ('chipSm', AppSizes.chipSm),
    ('tagHeight', AppSizes.tagHeight),
    ('badgeHeight', AppSizes.badgeHeight),
    ('badgeSmallHeight', AppSizes.badgeSmallHeight),
    ('badgeClosedHeight', AppSizes.badgeClosedHeight),
    ('logoRow', AppSizes.logoRow),
    ('logoCompact', AppSizes.logoCompact),
    ('logoFull', AppSizes.logoFull),
    ('iconBubble', AppSizes.iconBubble),
    ('fieldTileBubble', AppSizes.fieldTileBubble),
    ('emptyBubble', AppSizes.emptyBubble),
    ('checkbox', AppSizes.checkbox),
    ('trailingCheck', AppSizes.trailingCheck),
    ('timelineDot', AppSizes.timelineDot),
    ('timelineConnector', AppSizes.timelineConnector),
    ('timelineHalo', AppSizes.timelineHalo),
    ('timelineConnectorMin', AppSizes.timelineConnectorMin),
    ('skeletonBarTitle', AppSizes.skeletonBarTitle),
    ('skeletonBar', AppSizes.skeletonBar),
    ('skeletonBarSmall', AppSizes.skeletonBarSmall),
    ('skeletonTrailingWidth', AppSizes.skeletonTrailingWidth),
    ('skeletonTrailingHeight', AppSizes.skeletonTrailingHeight),
    ('progressSegment', AppSizes.progressSegment),
    ('unreadDot', AppSizes.unreadDot),
    ('bellBadge', AppSizes.bellBadge),
    ('tabBarContent', AppSizes.tabBarContent),
    ('tabItemWidth', AppSizes.tabItemWidth),
    ('navTopRoot', AppSizes.navTopRoot),
    ('navTopSub', AppSizes.navTopSub),
    ('hero', AppSizes.hero),
    ('heroSheetEdge', AppSizes.heroSheetEdge),
    ('cardCompactWidth', AppSizes.cardCompactWidth),
    ('photoCompact', AppSizes.photoCompact),
    ('photoFull', AppSizes.photoFull),
    ('navLogoWidth', AppSizes.navLogoWidth),
    ('navLogoHeight', AppSizes.navLogoHeight),
  ];

  static final List<(String, double)> _strokes = [
    ('hairline', AppStrokes.hairline),
    ('outline', AppStrokes.outline),
    ('focus', AppStrokes.focus),
    ('error', AppStrokes.error),
    ('checkbox', AppStrokes.checkbox),
    ('dotRing', AppStrokes.dotRing),
  ];
}

class _Rows extends StatelessWidget {
  const _Rows(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final child in children) ...[
        child,
        SizedBox(height: AppSpacing.s6),
      ],
    ],
  );
}
