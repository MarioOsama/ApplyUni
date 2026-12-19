import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:flutter/material.dart';

/// The 72 Raspberry circle with a white [icon] that opens a success screen:
/// a check on Account created (A.4) and on Sent (spec 006, AP.13), a key
/// on Password updated (A.9).
///
/// Decorative: the title under it says the same.
class SuccessBubble extends StatelessWidget {
  /// Creates the bubble around [icon].
  const SuccessBubble({required this.icon, super.key});

  /// The glyph in the circle.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.successBubble,
        height: AppSizes.successBubble,
        decoration: const BoxDecoration(
          color: AppColors.raspberry,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: AppIconSizes.empty, color: AppColors.white),
      ),
    );
  }
}
