import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/app_list_card_row.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_controls.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_leading.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_texts.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/list_card_position.dart';
import 'package:apply_uni_app/core/widgets/src/list_row_body.dart';
import 'package:flutter/material.dart';

/// What kind of file an [AppFileRow] shows, which picks its icon.
enum AppFileKind {
  /// A PDF: the document icon.
  pdf,

  /// A JPG or PNG: the image icon.
  image,

  /// Anything else: the generic file icon.
  unknown,
}

enum _FileRowState { stored, uploading, failed }

/// A file's row in a list: stored, uploading or failed (spec 007, D.1, D.4
/// and D.5).
///
/// All three states share the same shape: the file's icon, then the [name]
/// over a second line, then the state's control at the end edge. Put it in
/// an `AppListCard`, which adds the hairlines and the card's corners; a
/// row on its own is white with square corners.
///
/// - **Name**: one line, ellipsised, and always laid out left to right,
///   whatever the app's language (file names are Latin, `core/utils/bidi`).
/// - **Texts**: the widget has no strings of its own. [AppFileRow.stored]'s
///   `meta`, the progress label, the failure message and every button label
///   are passed in, already localized and formatted by the feature.
/// - **Controls**: trash, cancel, retry and close each take a 48 x 48
///   target and are announced with the label passed with them.
/// - **Trash rule** (stored rows): a label means a trash button. With a
///   `deleteLabel` the button is drawn, and enabled when `onDelete` is
///   given; with a label but no `onDelete` it is drawn dimmed, takes no
///   taps and is announced as disabled (offline, a delete under way). With
///   no `deleteLabel` there is no button at all, and a `deleteLabel`-less
///   row must not pass `onDelete` (an unlabelled control would be mute for
///   a screen reader).
class AppFileRow extends StatelessWidget implements AppListCardRow {
  /// A file kept on the server: tap it to open the preview, and use the
  /// trash button to delete it.
  ///
  /// [meta] is the second line, such as "JPG · 8 October 2026", or null for
  /// none. [onTap] opens the preview; null makes the row plain content.
  /// [semanticLabel] is what a screen reader announces for the tappable
  /// row, such as "Open passport.jpg"; it is used only with [onTap]. See
  /// the class doc for the trash rule.
  const AppFileRow.stored({
    required String name,
    required AppFileKind kind,
    String? meta,
    VoidCallback? onTap,
    VoidCallback? onDelete,
    String? deleteLabel,
    String? semanticLabel,
    Key? key,
  }) : this._(
         key: key,
         state: _FileRowState.stored,
         name: name,
         kind: kind,
         meta: meta,
         onTap: onTap,
         onDelete: onDelete,
         deleteLabel: deleteLabel,
         semanticLabel: semanticLabel,
       );

  /// A file going up: a progress bar and its label, and a cancel button.
  ///
  /// [progress] is from 0 to 1, or null for an indeterminate bar (while the
  /// file is prepared, and at 100% while the server stores it).
  /// [progressLabel] is shown as passed, such as "Uploading… 42%".
  /// [semanticLabel] is what a screen reader announces instead of the
  /// visible name and [progressLabel], such as "Uploading passport.pdf, 42
  /// percent" (the file name is spelled out, and the percent sign becomes a
  /// word); null leaves the announcement to the visible texts. The cancel
  /// button keeps its own [cancelLabel].
  const AppFileRow.uploading({
    required String name,
    required AppFileKind kind,
    required double? progress,
    required String progressLabel,
    required VoidCallback onCancel,
    required String cancelLabel,
    String? semanticLabel,
    Key? key,
  }) : this._(
         key: key,
         state: _FileRowState.uploading,
         name: name,
         kind: kind,
         progress: progress,
         progressLabel: progressLabel,
         onCancel: onCancel,
         cancelLabel: cancelLabel,
         semanticLabel: semanticLabel,
       );

  /// A file that did not go up: on the danger tone, with [message] under
  /// the name, a Retry button and a close button.
  ///
  /// [progress] is how far the upload got, drawn as a Raspberry Deep bar
  /// as D.5 shows it; null draws no bar. [onRetry] sends the same file
  /// again; [onDismiss] drops the row.
  ///
  /// [retryLabel] is what a screen reader announces for the button, such as
  /// "Retry uploading passport.pdf". The button's visible text is
  /// [retryText], such as "Retry"; without it the pill would repeat
  /// [retryLabel], which is too long for the row.
  ///
  /// A failure that trying again can't fix (the attachment limit) leaves
  /// [onRetry] or [retryLabel] null: the row then shows the message and the
  /// close button only.
  const AppFileRow.failed({
    required String name,
    required AppFileKind kind,
    required String message,
    required VoidCallback onDismiss,
    required String dismissLabel,
    VoidCallback? onRetry,
    String? retryLabel,
    String? retryText,
    double? progress,
    Key? key,
  }) : this._(
         key: key,
         state: _FileRowState.failed,
         name: name,
         kind: kind,
         progress: progress,
         message: message,
         onRetry: onRetry,
         retryLabel: retryLabel,
         retryText: retryText,
         onDismiss: onDismiss,
         dismissLabel: dismissLabel,
       );

  const AppFileRow._({
    required _FileRowState state,
    required this.name,
    required this.kind,
    this.meta,
    this.onTap,
    this.onDelete,
    this.deleteLabel,
    this.semanticLabel,
    this.progress,
    this.progressLabel,
    this.onCancel,
    this.cancelLabel,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.retryText,
    this.onDismiss,
    this.dismissLabel,
    this.divider = false,
    super.key,
  }) : _state = state,
       assert(
         state != _FileRowState.stored ||
             onDelete == null ||
             deleteLabel != null,
         'A trash button that can be tapped needs a deleteLabel.',
       );

  final _FileRowState _state;

  /// The file's name, shown on one line, left to right.
  final String name;

  /// The file's kind: picks the icon.
  final AppFileKind kind;

  /// Stored: the second line, or null for none.
  final String? meta;

  /// Stored: opens the preview; null for a row that is plain content.
  final VoidCallback? onTap;

  /// Stored: deletes the file; null disables the trash button.
  final VoidCallback? onDelete;

  /// Stored: the trash button's screen-reader label; null leaves the
  /// button out.
  final String? deleteLabel;

  /// Stored: the tappable row's screen-reader label. Uploading: what is
  /// announced instead of the name and the progress label. Null leaves the
  /// announcement to the row's texts.
  final String? semanticLabel;

  /// Uploading and failed: how much is done (0 to 1), or null.
  final double? progress;

  /// Uploading: the line under the bar, as passed.
  final String? progressLabel;

  /// Uploading: stops the upload.
  final VoidCallback? onCancel;

  /// Uploading: the cancel button's label.
  final String? cancelLabel;

  /// Failed: why, in words for the student.
  final String? message;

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

  /// Whether a Line hairline runs across the top of the row.
  final bool divider;

  /// A copy of this row with [divider] replaced: how `AppListCard` adds the
  /// hairline above every row after the first.
  @override
  AppFileRow copyWith({bool? divider}) => AppFileRow._(
    key: key,
    state: _state,
    name: name,
    kind: kind,
    meta: meta,
    onTap: onTap,
    onDelete: onDelete,
    deleteLabel: deleteLabel,
    semanticLabel: semanticLabel,
    progress: progress,
    progressLabel: progressLabel,
    onCancel: onCancel,
    cancelLabel: cancelLabel,
    message: message,
    onRetry: onRetry,
    retryLabel: retryLabel,
    retryText: retryText,
    onDismiss: onDismiss,
    dismissLabel: dismissLabel,
    divider: divider ?? this.divider,
  );

  Widget _texts() {
    final texts = FileRowTexts(
      name: name,
      tone: _tone,
      meta: meta,
      progress: progress,
      progressLabel: progressLabel,
      message: message,
    );
    final label = semanticLabel;
    if (_state != _FileRowState.uploading || label == null) return texts;
    // One spoken line for the name and the progress (the visible percent
    // reads badly aloud). The container keeps it apart from the cancel
    // button, which is announced by its own label.
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: texts,
    );
  }

  IconData get _icon => switch (kind) {
    AppFileKind.pdf => AppIcons.fileText,
    AppFileKind.image => AppIcons.image,
    AppFileKind.unknown => AppIcons.file,
  };

  @override
  Widget build(BuildContext context) {
    final position = ListCardPosition.maybeOf(context);
    final failed = _state == _FileRowState.failed;
    final content = Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.rowPaddingX,
        vertical: AppSpacing.rowPaddingY,
      ),
      child: Row(
        children: [
          FileRowLeading(icon: _icon, tone: _tone),
          SizedBox(width: AppSpacing.s12),
          Expanded(
            // The controls take their width, and the texts the rest (the
            // same split as an AppListRow's trailing).
            child: ListRowBody(
              gap: 0,
              texts: _texts(),
              trailing: FileRowControls(
                tone: _tone,
                onDelete: onDelete,
                deleteLabel: deleteLabel,
                onCancel: onCancel,
                cancelLabel: cancelLabel,
                onRetry: onRetry,
                retryLabel: retryLabel,
                retryText: retryText,
                onDismiss: onDismiss,
                dismissLabel: dismissLabel,
              ),
            ),
          ),
        ],
      ),
    );

    final surface = DecoratedBox(
      decoration: ShapeDecoration(
        // Inside a card the card's white shows through, except under the
        // danger tone (see ListCardPosition); a standalone row is white.
        color: failed
            ? context.appColors.errorSurface
            : (position == null ? AppColors.white : null),
        shape: _shape(position),
      ),
      child: content,
    );
    final row = _state == _FileRowState.stored && onTap != null
        ? InteractiveSurface(
            shape: _shape(position),
            onTap: onTap,
            semanticLabel: semanticLabel,
            // A row opens something; it is not announced as a button.
            button: false,
            insetFocusRing: true,
            child: surface,
          )
        // Still one item for screen readers: the container keeps the texts
        // of stacked rows from merging into one node.
        : Semantics(container: true, child: surface);

    if (!divider) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: AppStrokes.hairline, color: AppColors.line),
        row,
      ],
    );
  }

  FileRowTone get _tone => switch (_state) {
    _FileRowState.stored => FileRowTone.stored,
    _FileRowState.uploading => FileRowTone.uploading,
    _FileRowState.failed => FileRowTone.failed,
  };

  /// Square for a standalone row. In a card, the first and last rows take
  /// the card's inner corners, so the danger fill and the pressed overlay
  /// stay inside the card.
  OutlinedBorder _shape(ListCardPosition? position) {
    if (position == null) return const RoundedRectangleBorder();
    final inner = AppRadii.card - Radius.circular(AppStrokes.hairline);
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        // The divider above a later row is drawn outside this shape.
        top: position.first ? inner : Radius.zero,
        bottom: position.last ? inner : Radius.zero,
      ),
    );
  }
}
