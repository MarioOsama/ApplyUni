import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:flutter/material.dart';

/// The thin progress bar of an `AppFileRow`: a pill on a Line track.
///
/// A null [progress] is indeterminate, an animated sweep. The bar is
/// excluded from semantics: the row's progress label already says where
/// the upload is, in the app's own words.
class FileRowProgress extends StatelessWidget {
  /// Draws the bar at [progress] (0 to 1, or null) in [color].
  const FileRowProgress({
    required this.progress,
    required this.color,
    super.key,
  });

  /// How much is done, from 0 to 1; null while it can't be told.
  final double? progress;

  /// The fill: Raspberry while uploading, Raspberry Deep after a failure.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: progress?.clamp(0.0, 1.0),
        // The progress segments' height: the same thin bar.
        minHeight: AppSizes.progressSegment,
        color: color,
        backgroundColor: AppColors.line,
        borderRadius: AppRadii.pillBorder,
      ),
    );
  }
}
