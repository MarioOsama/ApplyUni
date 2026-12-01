import 'package:apply_uni_app/core/utils/written_day.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_file_model.freezed.dart';
part 'document_file_model.g.dart';

/// One file of `GET Documents/mine` and of the `POST Documents/upload`
/// reply, written from the captured replies
/// (`test/fixtures/api/documents/mine_*_200.json`, `upload_*_200.json`,
/// 2026-11-27 and 2026-11-29; spec 007 data-model §2.2).
///
/// `driveId` is parsed but never mapped: the app doesn't use it, and it must
/// not reach the domain or a log.
@Freezed(toJson: false)
abstract class DocumentFileModel with _$DocumentFileModel {
  /// Creates a [DocumentFileModel].
  const factory DocumentFileModel({
    required int id,
    String? fileName,
    String? driveId,
    String? createdDate,
  }) = _DocumentFileModel;

  const DocumentFileModel._();

  /// Parses one file.
  factory DocumentFileModel.fromJson(Map<String, dynamic> json) =>
      _$DocumentFileModelFromJson(json);

  /// The file as a [StoredDocument] of [type]; null when it has no file name.
  ///
  /// `uploadedOn` is the day written in `createdDate`, with no zone
  /// conversion (spec 007, research R4). The kind comes from the name's
  /// ending.
  StoredDocument? toStoredDocument(DocumentType type) {
    final name = fileName?.trim() ?? '';
    if (name.isEmpty) return null;
    return StoredDocument(
      id: id,
      type: type,
      fileName: name,
      kind: FileKind.fromFileName(name),
      uploadedOn: writtenDay(createdDate),
    );
  }

  // The file name and the storage id are the student's data (FR-030).
  @override
  String toString() => 'DocumentFileModel(id: $id)';
}
