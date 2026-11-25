import 'package:apply_uni_app/core/utils/written_day.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'uploaded_document_model.freezed.dart';
part 'uploaded_document_model.g.dart';

/// The `data` of the `POST Documents/upload` reply
/// (`upload_passport_200.json`, `upload_attachment_200.json`, 2026-11-25;
/// spec 007 data-model §2.2).
///
/// It only confirms the upload: the list is reloaded afterwards. `driveId`
/// is parsed and never mapped.
@Freezed(toJson: false)
abstract class UploadedDocumentModel with _$UploadedDocumentModel {
  /// Creates an [UploadedDocumentModel].
  const factory UploadedDocumentModel({
    required String type,
    String? fileName,
    String? driveId,
    String? createdDate,
  }) = _UploadedDocumentModel;

  const UploadedDocumentModel._();

  /// Parses the reply's `data`: a `data` that is not an object throws a
  /// [FormatException], which the API client turns into a parse failure.
  factory UploadedDocumentModel.fromData(Object? data) => switch (data) {
    final Map<String, dynamic> map => UploadedDocumentModel.fromJson(map),
    _ => throw const FormatException('Expected a JSON object'),
  };

  /// Parses the reply's `data` object.
  factory UploadedDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$UploadedDocumentModelFromJson(json);

  /// The uploaded document; null when its type is unknown or it has no
  /// file name. `uploadedOn` is the day written in `createdDate`.
  StoredDocument? toEntity() {
    final documentType = DocumentType.fromWire(type);
    final name = fileName?.trim() ?? '';
    if (documentType == null || name.isEmpty) return null;
    return StoredDocument(
      type: documentType,
      fileName: name,
      kind: FileKind.fromFileName(name),
      uploadedOn: writtenDay(createdDate),
    );
  }

  // The file name and the storage id are the student's data (FR-030).
  @override
  String toString() => 'UploadedDocumentModel(type: $type)';
}
