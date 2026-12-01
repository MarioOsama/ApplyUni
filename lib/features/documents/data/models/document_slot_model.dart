import 'package:apply_uni_app/features/documents/data/models/document_file_model.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_slot_model.freezed.dart';
part 'document_slot_model.g.dart';

/// One type's entry of `GET Documents/mine`, written from the captured
/// replies (`test/fixtures/api/documents/mine_*_200.json`, 2026-11-27 and
/// 2026-11-29; spec 007 data-model §2.2).
///
/// Both types are always present. `files` is empty when there is none and
/// holds the type's files oldest first: one for a passport, up to
/// `maxAttachments` for attachments.
@Freezed(toJson: false)
abstract class DocumentSlotModel with _$DocumentSlotModel {
  /// Creates a [DocumentSlotModel].
  const factory DocumentSlotModel({
    required String type,
    @Default(false) bool uploaded,
    @Default(<DocumentFileModel>[]) List<DocumentFileModel> files,
  }) = _DocumentSlotModel;

  const DocumentSlotModel._();

  /// Parses one slot.
  factory DocumentSlotModel.fromJson(Map<String, dynamic> json) =>
      _$DocumentSlotModelFromJson(json);

  /// The slot's type; null when the server named one the app doesn't know.
  DocumentType? get documentType => DocumentType.fromWire(type);

  /// The slot's files, in the server's order; empty when the type is unknown.
  /// A file with no name is skipped.
  List<StoredDocument> toStoredDocuments() {
    final documentType = this.documentType;
    if (documentType == null) return const [];
    return [
      for (final file in files) ?file.toStoredDocument(documentType),
    ];
  }

  // The files hold the student's file names and storage ids (FR-030).
  @override
  String toString() =>
      'DocumentSlotModel(type: $type, uploaded: $uploaded, '
      'files: ${files.length})';
}
