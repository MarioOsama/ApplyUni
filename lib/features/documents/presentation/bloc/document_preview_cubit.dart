import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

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
/// The bytes live only in the state, and go with the cubit when [close]
/// runs (FR-022). Nothing is logged here.
class DocumentPreviewCubit extends Cubit<DocumentPreviewState> {
  /// Creates the cubit. Call [open] to fetch the file.
  DocumentPreviewCubit({
    required GetDocumentContentUseCase getContent,
    required GetConnectivityStatusUseCase getConnectivity,
    required ScreenPrivacy screenPrivacy,
  }) : _getContent = getContent,
       _getConnectivity = getConnectivity,
       _screenPrivacy = screenPrivacy,
       super(const DocumentPreviewState.opening()) {
    // Listening starts before the first enable: iOS answers it with the
    // current state at once, and a broadcast stream drops what nobody hears.
    _capturedSubscription = screenPrivacy.captured.listen(_onCaptured);
  }

  final GetDocumentContentUseCase _getContent;
  final GetConnectivityStatusUseCase _getConnectivity;
  final ScreenPrivacy _screenPrivacy;
  late final StreamSubscription<bool> _capturedSubscription;

  DocumentType? _type;
  bool _captured = false;
  bool _privacyOn = false;

  // Each open, retry and close takes a new number; an answer for an older
  // one is dropped.
  int _generation = 0;

  /// Fetches the [type] slot's file, through the opening state.
  ///
  /// The first call turns screen privacy on.
  Future<void> open(DocumentType type) async {
    _type = type;
    final generation = ++_generation;
    emit(DocumentPreviewState.opening(captured: _captured));
    await _enablePrivacy();
    if (!_isCurrent(generation)) return;
    if (await _isOffline()) {
      if (_isCurrent(generation)) {
        emit(DocumentPreviewState.offline(captured: _captured));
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
        emit(DocumentPreviewState.offline(captured: _captured));
      case Left():
        emit(
          DocumentPreviewState.failure(retryable: true, captured: _captured),
        );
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
    if (current is! DocumentPreviewPdf) return;
    if (pages < 1 || page < 1 || page > pages) return;
    if (current.page == page && current.pages == pages) return;
    emit(current.copyWith(page: page, pages: pages));
  }

  /// The page could not decode the bytes (a damaged image or PDF): shows
  /// D.18 with Try again. Does nothing unless a file is showing.
  void contentUnreadable() {
    if (state is! DocumentPreviewImage && state is! DocumentPreviewPdf) return;
    emit(DocumentPreviewState.failure(retryable: true, captured: _captured));
  }

  DocumentPreviewState _shown(DocumentContent content) =>
      switch (content.kind) {
        FileKind.jpg || FileKind.png => DocumentPreviewState.image(
          bytes: content.bytes,
          captured: _captured,
        ),
        FileKind.pdf => DocumentPreviewState.pdf(
          bytes: content.bytes,
          captured: _captured,
        ),
        FileKind.unknown => DocumentPreviewState.cannotShow(
          captured: _captured,
        ),
      };

  void _onCaptured(bool captured) {
    _captured = captured;
    if (isClosed) return;
    emit(state.copyWith(captured: captured));
  }

  // Marked on before the first await, so a close during the call still
  // turns it off.
  Future<void> _enablePrivacy() async {
    if (_privacyOn) return;
    _privacyOn = true;
    await _screenPrivacy.enable();
  }

  Future<bool> _isOffline() async {
    final status = await _getConnectivity(const NoParams());
    return status.getOrElse((_) => ConnectivityStatus.online) ==
        ConnectivityStatus.offline;
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;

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
