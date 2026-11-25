import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_bare_icon_button.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_leading.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_retry_pill.dart';
import 'package:flutter/material.dart';

/// The controls at the end of an `AppFileRow`: trash, cancel, or Retry and
/// close, by the row's [tone].
///
/// Each one takes a 48 x 48 target and is announced by the label passed
/// with it. A control without its label is left out, since a screen reader
/// could not name it.
class FileRowControls extends StatelessWidget {
  /// Draws the controls of [tone]; the callbacks and labels of the other
  /// tones are ignored.
  const FileRowControls({
    required this.tone,
    this.onDelete,
    this.deleteLabel,
    this.onCancel,
    this.cancelLabel,
    this.onRetry,
    this.retryLabel,
    this.retryText,
    this.onDismiss,
    this.dismissLabel,
    super.key,
  });

  /// Which state the row is in.
  final FileRowTone tone;

  /// Stored: deletes the file; null draws the trash button disabled.
  final VoidCallback? onDelete;

  /// Stored: the trash button's label; null leaves the button out.
  final String? deleteLabel;

  /// Uploading: stops the upload.
  final VoidCallback? onCancel;

  /// Uploading: the cancel button's label.
  final String? cancelLabel;

  /// Failed: sends the file again.
  final VoidCallback? onRetry;

  /// Failed: the Retry button's screen-reader label.
  final String? retryLabel;

  /// Failed: the Retry button's visible text; null shows [retryLabel].
  final String? retryText;

  /// Failed: removes the row.
  final VoidCallback? onDismiss;

  /// Failed: the close button's label.
  final String? dismissLabel;

  // A disabled button takes no hit of its own, so a tap on it would fall
  // through to the row behind it and open the preview. A silent tap
  // recognizer here wins the arena instead, so the dimmed trash does
  // nothing at all.
  static Widget _swallowTapsIf(bool swallow, Widget child) => swallow
      ? GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () {},
          child: child,
        )
      : child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final retry = retryLabel;
    final onRetry = this.onRetry;
    final children = switch (tone) {
      FileRowTone.stored => [
        if (deleteLabel case final label?)
          _swallowTapsIf(
            onDelete == null,
            AppBareIconButton(
              icon: AppIcons.trash2,
              color: colors.textSecondary,
              label: label,
              onPressed: onDelete,
            ),
          ),
      ],
      FileRowTone.uploading => [
        if (cancelLabel case final label?)
          AppBareIconButton(
            icon: AppIcons.x,
            color: colors.textSecondary,
            label: label,
            onPressed: onCancel,
          ),
      ],
      FileRowTone.failed => [
        if (retry != null && onRetry != null)
          Flexible(
            child: FileRowRetryPill(
              label: retryText ?? retry,
              semanticLabel: retry,
              onPressed: onRetry,
            ),
          ),
        if (dismissLabel case final label?)
          AppBareIconButton(
            icon: AppIcons.x,
            color: colors.textSecondaryOnTint,
            label: label,
            onPressed: onDismiss,
          ),
      ],
    };
    if (children.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: tone == FileRowTone.failed ? AppSpacing.s8 : AppSpacing.s4,
        ),
        ...children,
      ],
    );
  }
}
