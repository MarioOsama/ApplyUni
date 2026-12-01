import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_state.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'upload_flow_state.dart';

/// The way from "Upload a document" to a started upload: D.2 (type), D.9
/// (replace, the passport only), D.3 (source), the picker and the check on
/// the phone, then the store takes the job (spec 007 US5, data-model §2.4).
///
/// An attachment goes straight from D.2 to D.3: it adds a file and replaces
/// none. When the store refuses it with `limitReached` (a race with another
/// upload or phone), the flow comes back to D.2 with Attachment disabled and
/// the limit note, so the student sees why, and nothing was sent.
///
/// The page opens each sheet for the state it sees and calls the method that
/// answers it with what the student chose; null means the sheet was
/// dismissed, which returns to idle so Upload works again (decision 8).
/// Each method checks it is called from the state it answers, and does
/// nothing otherwise: a double tap, or a sheet that answers late, makes no
/// second sheet and no second pick.
///
/// A file that arrives after the cubit closed is discarded, not uploaded.
///
/// The cubit only prepares the file. The upload itself runs in the store,
/// which outlives this cubit, so leaving the page doesn't stop it.
class UploadFlowCubit extends Cubit<UploadFlowState> {
  /// Creates the cubit, idle.
  UploadFlowCubit({
    required PickDocumentUseCase pickDocument,
    required StartUploadUseCase startUpload,
    required DiscardPickedFileUseCase discardPickedFile,
  }) : _pickDocument = pickDocument,
       _startUpload = startUpload,
       _discardPickedFile = discardPickedFile,
       super(const UploadFlowState.idle());

  final PickDocumentUseCase _pickDocument;
  final StartUploadUseCase _startUpload;
  final DiscardPickedFileUseCase _discardPickedFile;

  // What the last D.2 disabled, kept so a refused attachment reopens it with
  // the same options plus the limit.
  Set<DocumentType> _disabled = const {};
  int _maxAttachments = DocumentsStatus.defaultMaxAttachments;

  /// "Upload a document" was tapped: opens D.2 with the [disabled] types
  /// (the passport while its replacement uploads, the attachment at the
  /// limit of [maxAttachments]) shown disabled. It also clears D.6.
  ///
  /// Ignored while a sheet or a pick is open.
  void begin(
    Set<DocumentType> disabled, {
    int maxAttachments = DocumentsStatus.defaultMaxAttachments,
  }) {
    if (isClosed || state.isOpen) return;
    _disabled = disabled;
    _maxAttachments = maxAttachments;
    emit(
      UploadFlowState.typePicker(
        disabled: disabled,
        maxAttachments: maxAttachments,
      ),
    );
  }

  /// [begin] for what the list says: the passport is disabled while its
  /// replacement uploads, the attachment at the limit. With no loaded list
  /// nothing is disabled.
  void beginFor(DocumentsState documents) => switch (documents) {
    DocumentsLoaded() => begin(
      documents.disabledTypes,
      maxAttachments: documents.status.maxAttachments,
    ),
    _ => begin(const {}),
  };

  /// D.2's answer: the chosen [type], or null when it was dismissed.
  ///
  /// [currentName] is the name of the file now in the passport, when it
  /// holds one: it asks D.9 first. An attachment never asks (it adds a
  /// file), and a type D.2 showed disabled can't be chosen: the flow ends.
  void typeChosen(DocumentType? type, {String? currentName}) {
    final current = state;
    // A sheet can answer after its page, and this cubit, are gone.
    if (isClosed || current is! UploadFlowTypePicker) return;
    if (type == null || current.disabled.contains(type)) {
      return emit(const UploadFlowState.idle());
    }
    emit(
      type == DocumentType.passport && currentName != null
          ? UploadFlowState.confirmReplace(
              type: type,
              currentName: currentName,
            )
          : UploadFlowState.sourcePicker(type: type),
    );
  }

  /// D.9's answer: `true` to replace, which goes on to D.3; `false` ("Keep
  /// the current one") or null (dismissed) ends the flow and sends nothing.
  // Positional like the sheet's own answer; a named bool would only repeat
  // the method's name.
  // ignore: avoid_positional_boolean_parameters
  void replaceAnswered(bool? replace) {
    final current = state;
    if (isClosed || current is! UploadFlowConfirmReplace) return;
    if (replace ?? false) {
      emit(
        UploadFlowState.sourcePicker(
          type: current.type,
          currentName: current.currentName,
        ),
      );
    } else {
      emit(const UploadFlowState.idle());
    }
  }

  /// The preview's Replace (spec 007 US6, the passport only): the student
  /// already knows the [type] slot is filled, so it goes straight to D.3.
  ///
  /// Ignored while a sheet or a pick is open.
  void skipReplace(DocumentType type, {String? currentName}) {
    if (isClosed || state.isOpen) return;
    emit(
      UploadFlowState.sourcePicker(
        type: type,
        currentName: type == DocumentType.passport ? currentName : null,
      ),
    );
  }

  /// D.3's answer: where to pick from, or null when it was dismissed.
  ///
  /// Picks the file, then starts the upload, or says why it didn't.
  Future<void> sourceChosen(PickSource? source) async {
    final current = state;
    if (isClosed || current is! UploadFlowSourcePicker) return;
    if (source == null) return emit(const UploadFlowState.idle());
    await _pick(source, current.type, current.currentName);
  }

  /// D.7's "Choose a file instead": runs the Files pick for the slot whose
  /// camera or photos access was refused, as if D.3 had answered Files.
  /// Files needs no access, so this can't be denied again.
  ///
  /// Ignored unless access was denied.
  Future<void> chooseFileInstead() async {
    final current = state;
    if (isClosed || current is! UploadFlowAccessDenied) return;
    await _pick(PickSource.files, current.type, current.currentName);
  }

  /// D.7 is over without a pick: "Not now", a dismissal, or "Open Settings"
  /// (nothing is retried; coming back needs a new Upload tap). Returns to
  /// idle so Upload works again.
  ///
  /// Ignored unless access was denied.
  void accessDeniedClosed() {
    if (isClosed || state is! UploadFlowAccessDenied) return;
    emit(const UploadFlowState.idle());
  }

  Future<void> _pick(
    PickSource source,
    DocumentType type,
    String? currentName,
  ) async {
    emit(UploadFlowState.picking(type: type));
    final picked = await _pickDocument(
      PickDocumentParams(source, type, currentName: currentName),
    );
    if (isClosed) {
      // The student left, or the session ended, during the pick: nobody
      // will upload this file, and its copy must not stay on the phone
      // (FR-020). Once started, the store owns the file; this is the only
      // window where the cubit does.
      if (picked case Right(value: Picked(:final file))) {
        await _discardPickedFile(file);
      }
      return;
    }
    switch (picked) {
      case Right(value: Picked(:final file)):
        final started = await _startUpload(StartUploadParams(type, file));
        if (isClosed) return;
        emit(switch (started) {
          Right(value: UploadStartResult.started) => UploadFlowState.started(
            type: type,
          ),
          Right(value: UploadStartResult.offline) =>
            const UploadFlowState.offline(),
          // The limit was reached meanwhile: D.2 says so, nothing was sent.
          Right(value: UploadStartResult.limitReached) =>
            UploadFlowState.typePicker(
              disabled: {..._disabled, DocumentType.attachment},
              maxAttachments: _maxAttachments,
            ),
          // A passport job is already running; nothing was sent.
          _ => const UploadFlowState.idle(),
        });
      case Right(value: Rejected(:final rejection, :final name)):
        emit(UploadFlowState.rejected(rejection: rejection, name: name));
      case Right(value: AccessDenied(source: final denied)):
        emit(
          UploadFlowState.accessDenied(
            source: denied,
            type: type,
            currentName: currentName,
          ),
        );
      case Right(value: PickCancelled()) || Left():
        emit(const UploadFlowState.idle());
    }
  }
}
