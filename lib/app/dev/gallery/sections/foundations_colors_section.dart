import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/color_swatch_parts.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_tone_colors.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Colors" section.
class FoundationsColorsSection extends StatelessWidget {
  /// Creates the section.
  const FoundationsColorsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Colors';

  // Names are literals because Dart cannot reflect over the token class; the
  // values are the tokens themselves.
  static const List<(String, Color)> _tokens = [
    ('raspberry', AppColors.raspberry),
    ('raspberryLight', AppColors.raspberryLight),
    ('raspberryDeep', AppColors.raspberryDeep),
    ('navy', AppColors.navy),
    ('ink', AppColors.ink),
    ('slate', AppColors.slate),
    ('slateDark', AppColors.slateDark),
    ('white', AppColors.white),
    ('ghost', AppColors.ghost),
    ('blush', AppColors.blush),
    ('blushLine', AppColors.blushLine),
    ('line', AppColors.line),
    ('lineStrong', AppColors.lineStrong),
    ('control', AppColors.control),
    ('controlSoft', AppColors.controlSoft),
    ('skeletonSoft', AppColors.skeletonSoft),
    ('success', AppColors.success),
    ('successTint', AppColors.successTint),
    ('successOnTint', AppColors.successOnTint),
    ('apricotTint', AppColors.apricotTint),
    ('plumage1', AppColors.plumage1),
    ('plumage2', AppColors.plumage2),
    ('plumage3', AppColors.plumage3),
    ('plumage4', AppColors.plumage4),
    ('plumage5', AppColors.plumage5),
  ];

  @override
  Widget build(BuildContext context) {
    final roles = context.appColors;
    final plumage = roles.plumage;
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'AppColors tokens',
          child: _SwatchWrap([
            for (final (name, color) in _tokens)
              ColorSwatchTile(name: name, color: color),
          ]),
        ),
        GallerySpecimen(
          label: 'Plumage, tracker steps in order',
          child: _SwatchWrap([
            for (var i = 0; i < plumage.length; i++)
              ColorSwatchTile(name: 'plumage[$i]', color: plumage[i]),
          ]),
        ),
        GallerySpecimen(
          label: 'AppColorsExtension roles',
          child: _SwatchWrap([
            ColorSwatchTile(name: 'primary', color: roles.primary),
            ColorSwatchTile(
              name: 'primaryGradient',
              color: roles.primaryGradient.colors.first,
              gradient: roles.primaryGradient,
            ),
            ColorSwatchTile(name: 'error', color: roles.error),
            ColorSwatchTile(name: 'errorSurface', color: roles.errorSurface),
            ColorSwatchTile(name: 'errorBorder', color: roles.errorBorder),
            ColorSwatchTile(name: 'success', color: roles.success),
            ColorSwatchTile(
              name: 'successSurface',
              color: roles.successSurface,
            ),
            ColorSwatchTile(name: 'warning', color: roles.warning),
            ColorSwatchTile(
              name: 'warningSurface',
              color: roles.warningSurface,
            ),
            ColorSwatchTile(name: 'info', color: roles.info),
            ColorSwatchTile(name: 'infoInverse', color: roles.infoInverse),
            ColorSwatchTile(name: 'textPrimary', color: roles.textPrimary),
            ColorSwatchTile(name: 'textSecondary', color: roles.textSecondary),
            ColorSwatchTile(
              name: 'textSecondaryOnTint',
              color: roles.textSecondaryOnTint,
            ),
            ColorSwatchTile(name: 'shimmerBase', color: roles.shimmerBase),
            ColorSwatchTile(
              name: 'shimmerHighlight',
              color: roles.shimmerHighlight,
            ),
          ]),
        ),
        GallerySpecimen(
          label: 'Status tone pairs, text on fill',
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s12,
            children: [
              _TonePair(name: 'statusRose', tone: roles.statusRose),
              _TonePair(name: 'statusApricot', tone: roles.statusApricot),
              _TonePair(name: 'statusNeutral', tone: roles.statusNeutral),
              _TonePair(name: 'statusClosed', tone: roles.statusClosed),
              _TonePair(name: 'statusSuccess', tone: roles.statusSuccess),
            ],
          ),
        ),
      ],
    );
  }
}

class _SwatchWrap extends StatelessWidget {
  const _SwatchWrap(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.s8,
    runSpacing: AppSpacing.s12,
    children: children,
  );
}

/// A status badge tone: its fill with the paired text colour on it, and
/// the contrast of that pair.
class _TonePair extends StatelessWidget {
  const _TonePair({required this.name, required this.tone});

  final String name;
  final AppToneColors tone;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return SizedBox(
      width: AppSizes.photoFull,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: tone.background,
              borderRadius: AppRadii.badgeBorder,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.all(AppSpacing.s8),
              child: Text(
                'Status',
                style: text.badge.copyWith(color: tone.foreground),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.s4),
          Text(name, style: text.label),
          Text(
            '${hexOf(tone.foreground)} on ${hexOf(tone.background)}',
            style: text.meta,
          ),
          Text(
            ratioLabel(contrastRatio(tone.foreground, tone.background)),
            style: text.meta,
          ),
        ],
      ),
    );
  }
}
