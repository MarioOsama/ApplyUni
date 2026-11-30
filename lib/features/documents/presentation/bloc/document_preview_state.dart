import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_preview_state.freezed.dart';

/// The full-screen preview of a document (D.15 – D.19; spec 007 US6,
/// data-model §2.4).
///
/// Every case carries [captured]: true while the phone is recording or
/// mirroring the screen, when the page replaces the contents with a plain
/// cover (FR-022a). It is kept across the cases, so a recording that starts
/// while a file is loading still hides it once it shows.
///
/// Every case carries [deleting] too: true while the delete request for this
/// slot runs, when the page disables the trash and Replace (spec 007 US7).
/// It is kept across the cases like [captured].
///
/// The bytes are the student's document (FR-022, FR-030): the generated
/// `toString` is replaced by one that prints the case, never the bytes, and
/// the states are only ever held by the cubit, which drops them on close.
@Freezed(toStringOverride: false)
sealed class DocumentPreviewState with _$DocumentPreviewState {
  /// The file is being fetched (D.17).
  const factory DocumentPreviewState.opening({
    @Default(false) bool captured,
    @Default(false) bool deleting,
  }) = DocumentPreviewOpening;

  /// A JPEG or PNG, ready to show (D.15).
  const factory DocumentPreviewState.image({
    required Uint8List bytes,
    @Default(false) bool captured,
    @Default(false) bool deleting,
  }) = DocumentPreviewImage;

  /// A PDF, ready to show (D.16).
  ///
  /// [page] is the one in view, counting from 1; [pages] is how many there
  /// are, and 0 until the viewer has opened the file (the page pill stays
  /// hidden meanwhile).
  const factory DocumentPreviewState.pdf({
    required Uint8List bytes,
    @Default(1) int page,
    @Default(0) int pages,
    @Default(false) bool captured,
    @Default(false) bool deleting,
  }) = DocumentPreviewPdf;

  /// The file is a type the app can't show, such as a text file the server
  /// accepted (D.18 with no Try again).
  const factory DocumentPreviewState.cannotShow({
    @Default(false) bool captured,
    @Default(false) bool deleting,
  }) = DocumentPreviewCannotShow;

  /// The file could not be opened (D.18). [retryable] says whether D.18
  /// offers Try again.
  const factory DocumentPreviewState.failure({
    required bool retryable,
    @Default(false) bool captured,
    @Default(false) bool deleting,
  }) = DocumentPreviewFailure;

  /// There is no connection (D.19, with Try again).
  const factory DocumentPreviewState.offline({
    @Default(false) bool captured,
    @Default(false) bool deleting,
  }) = DocumentPreviewOffline;

  /// The file is not on the student's list any more, even after a refresh
  /// (deleted from another phone, or a link to an id that isn't theirs).
  /// There is nothing to show: the route sends the student back to My
  /// documents.
  const factory DocumentPreviewState.notFound({
    @Default(false) bool captured,
    @Default(false) bool deleting,
  }) = DocumentPreviewNotFound;

  const DocumentPreviewState._();

  @override
  String toString() => switch (this) {
    DocumentPreviewOpening(:final captured, :final deleting) =>
      'DocumentPreviewState.opening(captured: $captured, '
          'deleting: $deleting)',
    DocumentPreviewImage(:final captured, :final deleting) =>
      'DocumentPreviewState.image(captured: $captured, deleting: $deleting)',
    DocumentPreviewPdf(
      :final page,
      :final pages,
      :final captured,
      :final deleting,
    ) =>
      'DocumentPreviewState.pdf(page: $page, pages: $pages, '
          'captured: $captured, deleting: $deleting)',
    DocumentPreviewCannotShow(:final captured, :final deleting) =>
      'DocumentPreviewState.cannotShow(captured: $captured, '
          'deleting: $deleting)',
    DocumentPreviewFailure(
      :final retryable,
      :final captured,
      :final deleting,
    ) =>
      'DocumentPreviewState.failure(retryable: $retryable, '
          'captured: $captured, deleting: $deleting)',
    DocumentPreviewOffline(:final captured, :final deleting) =>
      'DocumentPreviewState.offline(captured: $captured, '
          'deleting: $deleting)',
    DocumentPreviewNotFound(:final captured, :final deleting) =>
      'DocumentPreviewState.notFound(captured: $captured, '
          'deleting: $deleting)',
  };
}
