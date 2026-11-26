import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'upload_flow_state.freezed.dart';

/// Where the student is on the way from "Upload a document" to a started
/// upload (spec 007 US5, data-model §2.4).
///
/// The states fall in two groups. The open ones ([UploadFlowTypePicker],
/// [UploadFlowConfirmReplace], [UploadFlowSourcePicker], [UploadFlowPicking])
/// have a sheet or a picker on screen, and the cubit ignores a new start
/// while one is open. The resting ones ([UploadFlowIdle],
/// [UploadFlowRejected], [UploadFlowAccessDenied], [UploadFlowStarted],
/// [UploadFlowOffline]) accept a new start.
///
/// A file name is the student's personal data (FR-030), so the generated
/// `toString` is replaced by one that prints the case only.
@Freezed(toStringOverride: false)
sealed class UploadFlowState with _$UploadFlowState {
  /// Nothing under way.
  const factory UploadFlowState.idle() = UploadFlowIdle;

  /// D.2 is open. The [disabled] types already have a file going up.
  const factory UploadFlowState.typePicker({
    required Set<DocumentType> disabled,
  }) = UploadFlowTypePicker;

  /// D.9 is open: the [type] slot holds [currentName], and the new file
  /// would replace it.
  const factory UploadFlowState.confirmReplace({
    required DocumentType type,
    required String currentName,
  }) = UploadFlowConfirmReplace;

  /// D.3 is open for the [type] slot. [currentName] is the file now in it,
  /// when there is one.
  const factory UploadFlowState.sourcePicker({
    required DocumentType type,
    String? currentName,
  }) = UploadFlowSourcePicker;

  /// The picker or the camera is open, or the chosen file is being checked
  /// and reduced.
  const factory UploadFlowState.picking({required DocumentType type}) =
      UploadFlowPicking;

  /// The file called [name] was refused on the phone (D.6). Nothing was
  /// sent.
  const factory UploadFlowState.rejected({
    required FileRejection rejection,
    required String name,
  }) = UploadFlowRejected;

  /// The student denied the permission [source] needs for the [type] slot
  /// (D.7, spec 007 US8). [currentName] is the file now in the slot, if any,
  /// kept for "Choose a file instead".
  const factory UploadFlowState.accessDenied({
    required PickSource source,
    required DocumentType type,
    String? currentName,
  }) = UploadFlowAccessDenied;

  /// The upload of the [type] slot started; its row now shows the progress.
  const factory UploadFlowState.started({required DocumentType type}) =
      UploadFlowStarted;

  /// The phone had no connection, so nothing was sent.
  const factory UploadFlowState.offline() = UploadFlowOffline;

  const UploadFlowState._();

  /// Whether a sheet or a picker is open: a new start is ignored.
  bool get isOpen => switch (this) {
    UploadFlowTypePicker() ||
    UploadFlowConfirmReplace() ||
    UploadFlowSourcePicker() ||
    UploadFlowPicking() => true,
    _ => false,
  };

  @override
  String toString() => switch (this) {
    UploadFlowIdle() => 'UploadFlowState.idle',
    UploadFlowTypePicker() => 'UploadFlowState.typePicker',
    UploadFlowConfirmReplace() => 'UploadFlowState.confirmReplace',
    UploadFlowSourcePicker() => 'UploadFlowState.sourcePicker',
    UploadFlowPicking() => 'UploadFlowState.picking',
    UploadFlowRejected() => 'UploadFlowState.rejected',
    UploadFlowAccessDenied() => 'UploadFlowState.accessDenied',
    UploadFlowStarted() => 'UploadFlowState.started',
    UploadFlowOffline() => 'UploadFlowState.offline',
  };
}
