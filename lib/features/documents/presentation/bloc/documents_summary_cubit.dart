import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'documents_summary_state.dart';

/// The summary line of Profile's "My documents" row (D.14, spec 007 US4,
/// research R12).
///
/// [load] reads the status, from the session copy when there is one. After
/// that every status [WatchDocumentsStatusUseCase] reports (an upload or a
/// reload on My documents) replaces it, so the row follows without asking
/// the server. A read that fails leaves the row without a summary line;
/// the row never shows an error.
///
/// Creating the cubit starts no request: the shell provides it lazily and
/// only the row's `initState` calls [load], for a signed-in student.
class DocumentsSummaryCubit extends Cubit<DocumentsSummaryState> {
  /// Creates the cubit. Call [load] to read the status.
  DocumentsSummaryCubit({
    required GetDocumentsStatusUseCase getStatus,
    required WatchDocumentsStatusUseCase watchStatus,
  }) : _getStatus = getStatus,
       super(const DocumentsSummaryState.unknown()) {
    _changes = watchStatus(const NoParams()).listen(_known);
  }

  final GetDocumentsStatusUseCase _getStatus;
  late final StreamSubscription<DocumentsStatus> _changes;

  // Each load, each change and close takes a new number; an answer for an
  // older one is dropped, so a slow read can't overwrite a newer status.
  int _generation = 0;

  /// Reads the status. Success shows it; a failure leaves the row with no
  /// summary line (also when it showed one: it may be out of date).
  Future<void> load() async {
    final generation = ++_generation;
    final result = await _getStatus(const GetDocumentsStatusParams());
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Right(value: final status):
        emit(DocumentsSummaryState.known(status));
      // Nothing to say when it already shows no summary.
      case Left() when state is DocumentsSummaryKnown:
        emit(const DocumentsSummaryState.unknown());
      case Left():
        break;
    }
  }

  void _known(DocumentsStatus status) {
    if (isClosed) return;
    // A change is newer than any read still on its way.
    _generation++;
    emit(DocumentsSummaryState.known(status));
  }

  @override
  Future<void> close() async {
    _generation++;
    await _changes.cancel();
    return super.close();
  }
}
