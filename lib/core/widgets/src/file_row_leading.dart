import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/widgets.dart';

/// The tone of the file icon in an `AppFileRow`.
enum FileRowTone {
  /// A stored file: navy glyph on a Ghost rounded square (D.1).
  stored,

  /// A file going up: Raspberry Deep glyph on a Blush rounded square (D.4).
  uploading,

  /// A file that failed: a bare Raspberry Deep glyph (D.5).
  failed,
}

/// The file-type icon at the start of an `AppFileRow`, in the row's tone.
///
/// Decorative: the name next to it already says what the row is. Every
/// tone takes the same width, so the texts line up across the states.
class FileRowLeading extends StatelessWidget {
  /// Draws [icon] in [tone].
  const FileRowLeading({required this.icon, required this.tone, super.key});

  /// The glyph, chosen by the row from the file's kind.
  final IconData icon;

  /// Which of the three looks to draw.
  final FileRowTone tone;

  @override
  Widget build(BuildContext context) {
    return switch (tone) {
      FileRowTone.stored => IconBubble(
        icon: icon,
        size: AppSizes.iconBubble,
        iconSize: AppIconSizes.rowLarge,
        background: AppColors.ghost,
        iconColor: AppColors.navy,
        borderRadius: AppRadii.bubbleBorder,
      ),
      FileRowTone.uploading => IconBubble(
        icon: icon,
        size: AppSizes.iconBubble,
        iconSize: AppIconSizes.rowLarge,
        background: AppColors.blush,
        iconColor: AppColors.raspberryDeep,
        borderRadius: AppRadii.bubbleBorder,
      ),
      FileRowTone.failed => ExcludeSemantics(
        child: SizedBox.square(
          dimension: AppSizes.iconBubble,
          child: Icon(
            icon,
            size: AppIconSizes.rowLarge,
            color: AppColors.raspberryDeep,
          ),
        ),
      ),
    };
  }
}
