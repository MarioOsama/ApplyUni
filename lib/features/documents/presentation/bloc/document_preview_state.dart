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
/// The bytes are the student's document (FR-022, FR-030): the generated
/// `toString` is replaced by one that prints the case, never the bytes, and
/// the states are only ever held by the cubit, which drops them on close.
@Freezed(toStringOverride: false)
sealed class DocumentPreviewState with _$DocumentPreviewState {
  /// The file is being fetched (D.17).
  const factory DocumentPreviewState.opening({
    @Default(false) bool captured,
  }) = DocumentPreviewOpening;

  /// A JPEG or PNG, ready to show (D.15).
  const factory DocumentPreviewState.image({
    required Uint8List bytes,
    @Default(false) bool captured,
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
  }) = DocumentPreviewPdf;

  /// The file is a type the app can't show, such as a text file the server
  /// accepted (D.18 with no Try again).
  const factory DocumentPreviewState.cannotShow({
    @Default(false) bool captured,
  }) = DocumentPreviewCannotShow;

  /// The file could not be opened (D.18). [retryable] says whether D.18
  /// offers Try again.
  const factory DocumentPreviewState.failure({
    required bool retryable,
    @Default(false) bool captured,
  }) = DocumentPreviewFailure;

  /// There is no connection (D.19, with Try again).
  const factory DocumentPreviewState.offline({
    @Default(false) bool captured,
  }) = DocumentPreviewOffline;

  const DocumentPreviewState._();

  @override
  String toString() => switch (this) {
    DocumentPreviewOpening(:final captured) =>
      'DocumentPreviewState.opening(captured: $captured)',
    DocumentPreviewImage(:final captured) =>
      'DocumentPreviewState.image(captured: $captured)',
    DocumentPreviewPdf(:final page, :final pages, :final captured) =>
      'DocumentPreviewState.pdf(page: $page, pages: $pages, '
          'captured: $captured)',
    DocumentPreviewCannotShow(:final captured) =>
      'DocumentPreviewState.cannotShow(captured: $captured)',
    DocumentPreviewFailure(:final retryable, :final captured) =>
      'DocumentPreviewState.failure(retryable: $retryable, '
          'captured: $captured)',
    DocumentPreviewOffline(:final captured) =>
      'DocumentPreviewState.offline(captured: $captured)',
  };
}
