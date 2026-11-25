import 'package:apply_uni_app/core/utils/written_day.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_slot_model.freezed.dart';
part 'document_slot_model.g.dart';

/// One slot of `GET Documents/mine`, written from the captured replies
/// (`test/fixtures/api/documents/mine_*_200.json`, 2026-11-25; spec 007
/// data-model §2.2).
///
/// An empty slot has `uploaded: false` and null `fileName`, `driveId` and
/// `createdDate`. `driveId` is parsed but never mapped: the app doesn't use
/// it, and it must not reach the domain or a log.
@Freezed(toJson: false)
abstract class DocumentSlotModel with _$DocumentSlotModel {
  /// Creates a [DocumentSlotModel].
  const factory DocumentSlotModel({
    required String type,
    @Default(false) bool uploaded,
    String? fileName,
    String? driveId,
    String? createdDate,
  }) = _DocumentSlotModel;

  const DocumentSlotModel._();

  /// Parses one slot.
  factory DocumentSlotModel.fromJson(Map<String, dynamic> json) =>
      _$DocumentSlotModelFromJson(json);

  /// The slot's type; null when the server named one the app doesn't know.
  DocumentType? get documentType => DocumentType.fromWire(type);

  /// The document in this slot; null when the slot is empty (not uploaded,
  /// or no file name) or its type is unknown.
  ///
  /// `uploadedOn` is the day written in `createdDate`, with no zone
  /// conversion (spec 007, research R4).
  StoredDocument? toStoredDocument() {
    final documentType = this.documentType;
    final name = fileName?.trim() ?? '';
    if (documentType == null || !uploaded || name.isEmpty) return null;
    return StoredDocument(
      type: documentType,
      fileName: name,
      kind: FileKind.fromFileName(name),
      uploadedOn: writtenDay(createdDate),
    );
  }

  // The file name and the storage id are the student's data (FR-030).
  @override
  String toString() => 'DocumentSlotModel(type: $type, uploaded: $uploaded)';
}
