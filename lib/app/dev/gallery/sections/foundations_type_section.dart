import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Typography" section.
///
/// Both [AppTypography] sets are drawn whatever the gallery locale, so the
/// Arabic line-height boost is visible next to the English value.
class FoundationsTypeSection extends StatelessWidget {
  /// Creates the section.
  const FoundationsTypeSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Typography';

  static const String _englishSample = 'Apply now';
  static const String _arabicSample = 'قدّم الآن';

  @override
  Widget build(BuildContext context) {
    final en = AppTypography.en;
    final ar = AppTypography.ar;
    return GallerySection(
      title: sectionTitle,
      children: [
        for (final role in AppTextRole.values)
          GallerySpecimen(
            label: '${role.name}: ${_describe(en[role], ar[role])}',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _Sample(
                    direction: TextDirection.ltr,
                    text: _englishSample,
                    style: en[role],
                  ),
                ),
                SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: _Sample(
                    direction: TextDirection.rtl,
                    text: _arabicSample,
                    style: ar[role],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Read from the built styles so the label cannot drift from the render.
  static String _describe(TextStyle en, TextStyle ar) {
    final weight = en.fontWeight?.value;
    return 'size ${_trim(en.fontSize)}, w$weight, '
        'line ${_height(en.height)} en / ${_height(ar.height)} ar';
  }

  static String _trim(double? value) {
    if (value == null) return 'auto';
    final fixed = value.toStringAsFixed(1);
    return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  }

  static String _height(double? value) =>
      value == null ? 'auto' : value.toStringAsFixed(2);
}

class _Sample extends StatelessWidget {
  const _Sample({
    required this.direction,
    required this.text,
    required this.style,
  });

  final TextDirection direction;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: direction,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        // Component-coloured styles carry no colour of their own.
        child: Text(
          text,
          style: style.copyWith(color: style.color ?? AppColors.ink),
        ),
      ),
    );
  }
}
