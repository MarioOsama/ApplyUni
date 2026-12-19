import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/delete_outcome.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'delete_outcome.dart';
export 'document_preview_state.dart';

/// The preview of one document (D.15 – D.19; spec 007 US6).
///
/// [open] takes the file's server id. It finds the file in the order the
/// student would expect: the [StoredDocument] the list passed in, else the
/// documents status the session holds, else one fresh read of it; a file that
/// is on none of them is `notFound` (deleted from another phone, or an id
/// that isn't theirs), which the route turns into a return to My documents.
/// The found file is kept as [document] for the bar and the footer. It then
/// fetches the bytes by that id and shows them by what they are: images and
/// PDFs are shown, any other file is `cannotShow` (D.18 with no Try again).
/// A lost connection, before or during the fetch, is `offline` (D.19). A 404
/// from the download means the file is gone (the repository refreshes the
/// status): `notFound`, like a file the lookup could not find, so the route
/// closes the preview. Every other failure is `failure` with Try again. A 401
/// emits nothing: the session handler signs the student out, and the opening
/// state stays under it until the router replaces the page.
///
/// This cubit owns screen privacy (FR-022a): the first [open] turns it on,
/// before any bytes are fetched, and [close] turns it off, once. The page
/// must not enable or disable it itself (research R10 had the page do it;
/// the page can only reach the service through the locator, which CLAUDE.md
/// §4 keeps for route builders).
///
/// [delete] removes the file by its id (D.8 confirmed) and answers with a
/// [DeleteOutcome], like the list's cubit does; the repository counts a 404
/// as deleted. While it runs every state has `deleting`; a failure clears it
/// and leaves the preview as it was. After [DeleteOutcome.deleted] the cubit
/// emits nothing more: the page closes, and a late answer of the fetch must
/// not draw a file that is gone. The list follows through the repository's
/// status stream, which the route's summary cubit also hears.
///
/// The bytes live only in the state, and go with the cubit when [close]
/// runs (FR-022). Nothing is logged here.
class DocumentPreviewCubit extends Cubit<DocumentPreviewState> {
  /// Creates the cubit. Call [open] to fetch the file.
  DocumentPreviewCubit({
    required GetDocumentsStatusUseCase getStatus,
    required GetDocumentContentUseCase getContent,
    required DeleteDocumentUseCase deleteDocument,
    required GetConnectivityStatusUseCase getConnectivity,
    required ScreenPrivacy screenPrivacy,
  }) : _getStatus = getStatus,
       _getContent = getContent,
       _deleteDocument = deleteDocument,
       _getConnectivity = getConnectivity,
       _screenPrivacy = screenPrivacy,
       super(const DocumentPreviewState.opening()) {
    // Listening starts before the first enable: iOS answers it with the
    // current state at once, and a broadcast stream drops what nobody hears.
    _capturedSubscription = screenPrivacy.captured.listen(_onCaptured);
  }

  final GetDocumentsStatusUseCase _getStatus;
  final GetDocumentContentUseCase _getContent;
  final DeleteDocumentUseCase _deleteDocument;
  final GetConnectivityStatusUseCase _getConnectivity;
  final ScreenPrivacy _screenPrivacy;
  late final StreamSubscription<bool> _capturedSubscription;

  // The id the preview was opened for, kept for Try again.
  int? _id;
  // The file being shown, once found.
  StoredDocument? _document;
  // The server id of the file being shown, once found; delete needs it.
  int? _fileId;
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

  /// The file being shown (its type, name and kind); null until [open] has
  /// found it.
  StoredDocument? get document => _document;

  /// Opens the file with the server id [id], through the opening state.
  ///
  /// [document] is the file as the list knows it, when the preview was
  /// pushed from there; it saves the lookup. The first call turns screen
  /// privacy on.
  Future<void> open(int id, {StoredDocument? document}) async {
    // The file is gone: nothing to fetch, and nothing more to emit.
    if (_deleted) return;
    _id = id;
    final known = document ?? _document;
    _document = known != null && known.id == id ? known : null;
    final generation = ++_generation;
    emit(
      DocumentPreviewState.opening(captured: _captured, deleting: _deleting),
    );
    await _enablePrivacy();
    if (!_isCurrent(generation)) return;
    if (await isOffline()) {
      if (_isCurrent(generation)) emit(_offline());
      return;
    }
    var found = _document;
    if (found == null) {
      final lookup = await _lookUp(id);
      if (!_isCurrent(generation)) return;
      switch (lookup) {
        case Right(value: final value?):
          found = value;
        case Right():
          // Gone (deleted from another phone): nothing to fetch.
          _fileId = null;
          return emit(
            DocumentPreviewState.notFound(
              captured: _captured,
              deleting: _deleting,
            ),
          );
        case Left(value: UnauthorizedFailure()):
          return;
        case Left(value: NetworkFailure()):
          return emit(_offline());
        case Left():
          return emit(_unreadable());
      }
    }
    _document = found;
    _fileId = found.id;
    final result = await _getContent(found.id);
    if (!_isCurrent(generation)) return;
    switch (result) {
      case Right(value: final content):
        emit(_shown(content));
      // The session handler signs the student out; no error state.
      case Left(value: UnauthorizedFailure()):
        break;
      case Left(value: NetworkFailure()):
        emit(_offline());
      // The file is gone (the repository refreshed the list): like a file the
      // lookup could not find, the route closes the preview. D.18 would say
      // it is still saved, which is false.
      case Left(value: ServerFailure(statusCode: 404)):
        _fileId = null;
        emit(
          DocumentPreviewState.notFound(
            captured: _captured,
            deleting: _deleting,
          ),
        );
      case Left():
        emit(_unreadable());
    }
  }

  // The file with [id] from the status the session holds, or from one fresh
  // read when that one lacks it; Right(null) when neither has it.
  Future<Either<Failure, StoredDocument?>> _lookUp(int id) async {
    final cached = await _getStatus(const GetDocumentsStatusParams());
    // A failed read stays a failure, as the caller maps it.
    final status = cached.toNullable();
    if (status == null) return cached.map<StoredDocument?>((_) => null);
    final found = status.of(id);
    if (found != null) return Right(found);
    final fresh = await _getStatus(
      const GetDocumentsStatusParams(refresh: true),
    );
    return fresh.map((status) => status.of(id));
  }

  /// Try again (D.18, D.19): fetches the same file once more. Does nothing
  /// before [open].
  Future<void> retry() async {
    final id = _id;
    if (id != null) await open(id);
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

  DocumentPreviewState _offline() =>
      DocumentPreviewState.offline(captured: _captured, deleting: _deleting);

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

  /// Removes the file being shown (D.8 confirmed), by its id.
  ///
  /// [DeleteOutcome.ignored] without a call before [open], while a delete is
  /// running, or after one succeeded; [DeleteOutcome.offline] without a call
  /// when the phone has no connection. A 401 is [DeleteOutcome.signedOut],
  /// with no message; any other failure is [DeleteOutcome.failed], and the
  /// preview stays.
  Future<DeleteOutcome> delete() async {
    final id = _fileId;
    if (id == null || _deleting || _deleted) return DeleteOutcome.ignored;
    if (await isOffline()) return DeleteOutcome.offline;
    // The connectivity check awaited: a second tap may have got in first.
    if (isClosed || _deleting || _deleted) return DeleteOutcome.ignored;
    _deleting = true;
    emit(state.copyWith(deleting: true));
    final result = await _deleteDocument(id);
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
