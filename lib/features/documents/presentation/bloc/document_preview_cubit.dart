import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/delete_outcome.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'delete_outcome.dart';
export 'document_preview_state.dart';

/// The preview of one document (D.15 – D.19; spec 007 US6).
///
/// [open] fetches the file of a slot and shows it by what its bytes are:
/// images and PDFs are shown, any other file is `cannotShow` (D.18 with no
/// Try again). A lost connection, before or during the fetch, is `offline`
/// (D.19); every other failure, a 404 included, is `failure` with Try
/// again, as a missing file may be a race with a delete. A 401 emits
/// nothing: the session handler signs the student out, and the opening
/// state stays under it until the router replaces the page.
///
/// This cubit owns screen privacy (FR-022a): the first [open] turns it on,
/// before any bytes are fetched, and [close] turns it off, once. The page
/// must not enable or disable it itself (research R10 had the page do it;
/// the page can only reach the service through the locator, which CLAUDE.md
/// §4 keeps for route builders).
///
/// [delete] removes the slot's file (D.8 confirmed) and answers with a
/// [DeleteOutcome], like the list's cubit does. While it runs every state has
/// `deleting`; a failure clears it and leaves the preview as it was. After
/// [DeleteOutcome.deleted] the cubit emits nothing more: the page closes, and
/// a late answer of the fetch must not draw a file that is gone. The list
/// follows through the repository's status stream, which the route's
/// summary cubit also hears.
///
/// The bytes live only in the state, and go with the cubit when [close]
/// runs (FR-022). Nothing is logged here.
class DocumentPreviewCubit extends Cubit<DocumentPreviewState> {
  /// Creates the cubit. Call [open] to fetch the file.
  DocumentPreviewCubit({
    required GetDocumentContentUseCase getContent,
    required DeleteDocumentUseCase deleteDocument,
    required GetConnectivityStatusUseCase getConnectivity,
    required ScreenPrivacy screenPrivacy,
  }) : _getContent = getContent,
       _deleteDocument = deleteDocument,
       _getConnectivity = getConnectivity,
       _screenPrivacy = screenPrivacy,
       super(const DocumentPreviewState.opening()) {
    // Listening starts before the first enable: iOS answers it with the
    // current state at once, and a broadcast stream drops what nobody hears.
    _capturedSubscription = screenPrivacy.captured.listen(_onCaptured);
  }

  final GetDocumentContentUseCase _getContent;
  final DeleteDocumentUseCase _deleteDocument;
  final GetConnectivityStatusUseCase _getConnectivity;
  final ScreenPrivacy _screenPrivacy;
  late final StreamSubscription<bool> _capturedSubscription;

  DocumentType? _type;
  bool _captured = false;
  bool _privacyOn = false;
  // Kept here, like `_captured`, so every emit carries it, whichever state
  // the fetch or a recording produces meanwhile.
  bool _deleting = false;
  // Set once the server removed the file: nothing is emitted after it.
  bool _deleted = false;

  // Each open, retry and close takes a new number; an answer for an older
  // one is dropped.
  int _generation = 0;

  /// Fetches the [type] slot's file, through the opening state.
  ///
  /// The first call turns screen privacy on.
  Future<void> open(DocumentType type) async {
    // The file is gone: nothing to fetch, and nothing more to emit.
    if (_deleted) return;
    _type = type;
    final generation = ++_generation;
    emit(
      DocumentPreviewState.opening(captured: _captured, deleting: _deleting),
    );
    await _enablePrivacy();
    if (!_isCurrent(generation)) return;
    if (await isOffline()) {
      if (_isCurrent(generation)) {
        emit(
          DocumentPreviewState.offline(
            captured: _captured,
            deleting: _deleting,
          ),
        );
      }
      return;
    }
    final result = await _getContent(type);
    if (!_isCurrent(generation)) return;
    switch (result) {
      case Right(value: final content):
        emit(_shown(content));
      // The session handler signs the student out; no error state.
      case Left(value: UnauthorizedFailure()):
        break;
      case Left(value: NetworkFailure()):
        emit(
          DocumentPreviewState.offline(
            captured: _captured,
            deleting: _deleting,
          ),
        );
      case Left():
        emit(_unreadable());
    }
  }

  /// Try again (D.18, D.19): fetches the same file once more. Does nothing
  /// before [open].
  Future<void> retry() async {
    final type = _type;
    if (type != null) await open(type);
  }

  /// The viewer reports the PDF's current [page] and its [pages] count.
  ///
  /// Only a PDF is paged, and only a page inside the document counts: other
  /// calls are ignored.
  void pageChanged(int page, int pages) {
    final current = state;
    if (_deleted || current is! DocumentPreviewPdf) return;
    if (pages < 1 || page < 1 || page > pages) return;
    if (current.page == page && current.pages == pages) return;
    emit(current.copyWith(page: page, pages: pages));
  }

  /// The page could not decode the bytes (a damaged image or PDF): shows
  /// D.18 with Try again. Does nothing unless a file is showing.
  void contentUnreadable() {
    if (state is! DocumentPreviewImage && state is! DocumentPreviewPdf) return;
    if (_deleted) return;
    emit(_unreadable());
  }

  DocumentPreviewState _unreadable() => DocumentPreviewState.failure(
    retryable: true,
    captured: _captured,
    deleting: _deleting,
  );

  DocumentPreviewState _shown(DocumentContent content) =>
      switch (content.kind) {
        FileKind.jpg || FileKind.png => DocumentPreviewState.image(
          bytes: content.bytes,
          captured: _captured,
          deleting: _deleting,
        ),
        FileKind.pdf => DocumentPreviewState.pdf(
          bytes: content.bytes,
          captured: _captured,
          deleting: _deleting,
        ),
        FileKind.unknown => DocumentPreviewState.cannotShow(
          captured: _captured,
          deleting: _deleting,
        ),
      };

  void _onCaptured(bool captured) {
    _captured = captured;
    if (isClosed || _deleted) return;
    emit(state.copyWith(captured: captured));
  }

  // Marked on before the first await, so a close during the call still
  // turns it off.
  Future<void> _enablePrivacy() async {
    if (_privacyOn) return;
    _privacyOn = true;
    await _screenPrivacy.enable();
  }

  /// Whether the phone has no connection right now.
  ///
  /// The page asks before it opens D.8, so an offline student gets the
  /// offline note and not a sheet that could only fail.
  Future<bool> isOffline() async {
    final status = await _getConnectivity(const NoParams());
    return status.getOrElse((_) => ConnectivityStatus.online) ==
        ConnectivityStatus.offline;
  }

  /// Removes the file of the opened slot (D.8 confirmed).
  ///
  /// [DeleteOutcome.ignored] without a call before [open], while a delete is
  /// running, or after one succeeded; [DeleteOutcome.offline] without a call
  /// when the phone has no connection. A 401 is [DeleteOutcome.signedOut],
  /// with no message; any other failure is [DeleteOutcome.failed], and the
  /// preview stays.
  Future<DeleteOutcome> delete() async {
    final type = _type;
    if (type == null || _deleting || _deleted) return DeleteOutcome.ignored;
    if (await isOffline()) return DeleteOutcome.offline;
    // The connectivity check awaited: a second tap may have got in first.
    if (isClosed || _deleting || _deleted) return DeleteOutcome.ignored;
    _deleting = true;
    emit(state.copyWith(deleting: true));
    final result = await _deleteDocument(type);
    if (result.isRight()) {
      // `deleting` stays true: the trash stays disabled while the page closes.
      _deleted = true;
      return DeleteOutcome.deleted;
    }
    _deleting = false;
    if (!isClosed) emit(state.copyWith(deleting: false));
    return switch (result) {
      Left(value: UnauthorizedFailure()) => DeleteOutcome.signedOut,
      _ => DeleteOutcome.failed,
    };
  }

  bool _isCurrent(int generation) =>
      !isClosed && !_deleted && generation == _generation;

  @override
  Future<void> close() async {
    // Invalidates every pending answer, so none lands after the close.
    _generation++;
    await _capturedSubscription.cancel();
    if (_privacyOn) {
      _privacyOn = false;
      await _screenPrivacy.disable();
    }
    return super.close();
  }
}
