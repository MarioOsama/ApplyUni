import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_samples.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';

/// A [DocumentPicker] for the My documents screens (spec 007, T066): the
/// phone's picker and camera are never opened, and what the student "picks"
/// is what [pick] says. No file is read, copied or kept.
final class DocumentsPreviewPicker implements DocumentPicker {
  /// Creates the stub.
  const DocumentsPreviewPicker(this.result);

  /// What every pick gives.
  final DocumentsPreviewPick result;

  /// The size D.6 says a too-big file has: over the 15 MB limit.
  static const int tooBigBytes = 15 * 1024 * 1024 + 1;

  @override
  Future<PickResult> pick(
    PickSource source,
    DocumentType type, {
    Set<String> takenNames = const {},
  }) async => switch (result) {
    DocumentsPreviewPick.file => _file(type),
    DocumentsPreviewPick.unsupported => const Rejected(
      UnsupportedType(),
      DocumentsPreviewSamples.refusedName,
    ),
    DocumentsPreviewPick.tooBig => const Rejected(
      TooBig(tooBigBytes),
      DocumentsPreviewSamples.attachmentUploadingName,
    ),
    DocumentsPreviewPick.unusable => const Rejected(
      Unusable(),
      DocumentsPreviewSamples.uploadingName,
    ),
    // Files needs no access, so only the camera and photos are refused;
    // "Choose a file instead" (D.7) then gets a usable file.
    DocumentsPreviewPick.denied when source != PickSource.files => AccessDenied(
      source,
    ),
    DocumentsPreviewPick.denied => _file(type),
  };

  Picked _file(DocumentType type) => Picked(
    PickedFile(
      name: switch (type) {
        DocumentType.passport => DocumentsPreviewSamples.uploadingName,
        DocumentType.attachment =>
          DocumentsPreviewSamples.attachmentUploadingName,
      },
      lengthInBytes: 1200000,
      kind: switch (type) {
        DocumentType.passport => FileKind.png,
        DocumentType.attachment => FileKind.pdf,
      },
      // Nothing is on disk: the stub store sends nothing.
      path: '',
    ),
  );

  @override
  Future<void> discard(PickedFile file) async {}
}
