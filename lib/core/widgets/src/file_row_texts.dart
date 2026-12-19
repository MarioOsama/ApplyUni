import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_leading.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_progress.dart';
import 'package:flutter/material.dart';

/// The texts of an `AppFileRow`, between its icon and its controls: the
/// file name, then what the [tone] adds under it.
///
/// - [FileRowTone.stored]: [meta].
/// - [FileRowTone.uploading]: the bar (indeterminate when [progress] is
///   null), then [progressLabel].
/// - [FileRowTone.failed]: the bar if [progress] is known, then [message]
///   in the error colour.
class FileRowTexts extends StatelessWidget {
  /// Lays out the texts for [tone]; the parts a tone doesn't use are
  /// ignored.
  const FileRowTexts({
    required this.name,
    required this.tone,
    this.meta,
    this.progress,
    this.progressLabel,
    this.message,
    super.key,
  });

  /// The file's name: one line, ellipsised, always left to right.
  final String name;

  /// Which state the row is in.
  final FileRowTone tone;

  /// Stored: the second line, or null for none.
  final String? meta;

  /// Uploading and failed: how much is done (0 to 1), or null.
  final double? progress;

  /// Uploading: the line under the bar.
  final String? progressLabel;

  /// Failed: why, in words for the student.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final secondary = text.caption.copyWith(color: colors.textSecondary);
    final meta = this.meta;
    final progressLabel = this.progressLabel;
    final message = this.message;
    final failed = tone == FileRowTone.failed;
    // An uploading row always has its bar (null is indeterminate); a failed
    // one only when it knows how far it got.
    final showBar =
        tone == FileRowTone.uploading || (failed && progress != null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ltr(name),
          // The paragraph itself is left to right too, so a name that is too
          // long ends in its ellipsis on the right, where a Latin name ends.
          // The column still seats it at the row's start edge.
          textDirection: TextDirection.ltr,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.rowTitle,
        ),
        if (tone == FileRowTone.stored && meta != null)
          Text(meta, style: secondary),
        if (showBar) ...[
          SizedBox(height: AppSpacing.s6),
          FileRowProgress(
            progress: progress,
            color: failed ? AppColors.raspberryDeep : AppColors.raspberry,
          ),
        ],
        if (tone == FileRowTone.uploading && progressLabel != null) ...[
          SizedBox(height: AppSpacing.s6),
          Text(progressLabel, style: secondary),
        ],
        if (failed && message != null) ...[
          SizedBox(height: AppSpacing.s6),
          Text(message, style: text.caption.copyWith(color: colors.error)),
        ],
      ],
    );
  }
}
