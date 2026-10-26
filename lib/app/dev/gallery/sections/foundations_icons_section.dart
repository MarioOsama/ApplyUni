import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Icons" section.
class FoundationsIconsSection extends StatelessWidget {
  /// Creates the section.
  const FoundationsIconsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Icons';

  // Names are literals because Dart cannot reflect over the token class; the
  // values are the tokens themselves.
  static final List<(String, double)> _sizes = [
    ('tab', AppIconSizes.tab),
    ('nav', AppIconSizes.nav),
    ('rowLarge', AppIconSizes.rowLarge),
    ('row', AppIconSizes.row),
    ('bubble', AppIconSizes.bubble),
    ('inline', AppIconSizes.inline),
    ('inlineSmall', AppIconSizes.inlineSmall),
    ('inlineTiny', AppIconSizes.inlineTiny),
    ('empty', AppIconSizes.empty),
  ];

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'AppIcons.all (${AppIcons.all.length})',
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s12,
            children: [
              for (var i = 0; i < AppIcons.all.length; i++)
                _IconCell(icon: AppIcons.all[i], name: AppIcons.names[i]),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'AppIconSizes',
          child: Wrap(
            spacing: AppSpacing.s16,
            runSpacing: AppSpacing.s12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final (name, size) in _sizes)
                _IconCell(
                  icon: AppIcons.heart,
                  name: '$name ${size.toStringAsFixed(0)}',
                  size: size,
                ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Chevrons mirror in RTL (matchTextDirection)',
          child: Row(
            children: [
              for (final direction in TextDirection.values) ...[
                Expanded(child: _ChevronPair(direction: direction)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _IconCell extends StatelessWidget {
  const _IconCell({required this.icon, required this.name, this.size});

  final IconData icon;
  final String name;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.tabItemWidth,
      child: Column(
        children: [
          Icon(
            icon,
            size: size ?? AppIconSizes.nav,
            color: AppColors.navy,
            semanticLabel: name,
          ),
          SizedBox(height: AppSpacing.s4),
          Text(name, style: context.appText.meta, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ChevronPair extends StatelessWidget {
  const _ChevronPair({required this.direction});

  final TextDirection direction;

  @override
  Widget build(BuildContext context) {
    final label = direction == TextDirection.ltr ? 'LTR' : 'RTL';
    return Directionality(
      textDirection: direction,
      child: Column(
        children: [
          Text(label, style: context.appText.meta),
          SizedBox(height: AppSpacing.s4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                AppIcons.chevronLeft,
                size: AppIconSizes.nav,
                color: AppColors.navy,
                semanticLabel: 'chevronLeft $label',
              ),
              SizedBox(width: AppSpacing.s16),
              Icon(
                AppIcons.chevronRight,
                size: AppIconSizes.nav,
                color: AppColors.navy,
                semanticLabel: 'chevronRight $label',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
