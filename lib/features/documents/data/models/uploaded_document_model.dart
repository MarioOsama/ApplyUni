import 'package:apply_uni_app/features/documents/data/models/document_file_model.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'uploaded_document_model.freezed.dart';
part 'uploaded_document_model.g.dart';

/// The `data` of the `POST Documents/upload` reply
/// (`upload_passport_200.json`, `upload_attachment_200.json`, 2026-11-29;
/// spec 007 data-model §2.2): `{type, files: [file], failed: []}`.
///
/// The app sends one file, so it reads `files[0]`. `failed` stayed empty in
/// every capture and is ignored. It only confirms the upload: the list is
/// reloaded afterwards. `driveId` is parsed and never mapped.
@Freezed(toJson: false)
abstract class UploadedDocumentModel with _$UploadedDocumentModel {
  /// Creates an [UploadedDocumentModel].
  const factory UploadedDocumentModel({
    required String type,
    @Default(<DocumentFileModel>[]) List<DocumentFileModel> files,
  }) = _UploadedDocumentModel;

  const UploadedDocumentModel._();

  /// Parses the reply's `data`: a `data` that is not an object, or one with
  /// no usable file, throws a [FormatException], which the API client turns
  /// into a parse failure (a 200 that stored nothing is a failure).
  factory UploadedDocumentModel.fromData(Object? data) {
    final model = switch (data) {
      final Map<String, dynamic> map => UploadedDocumentModel.fromJson(map),
      _ => throw const FormatException('Expected a JSON object'),
    };
    if (model.toEntity() == null) {
      throw const FormatException('The upload reply has no file');
    }
    return model;
  }

  /// Parses the reply's `data` object.
  factory UploadedDocumentModel.fromJson(Map<String, dynamic> json) =>
      _$UploadedDocumentModelFromJson(json);

  /// The uploaded file, the first of `files`; null when its type is unknown,
  /// `files` is empty or the file has no name.
  StoredDocument? toEntity() {
    final documentType = DocumentType.fromWire(type);
    if (documentType == null || files.isEmpty) return null;
    return files.first.toStoredDocument(documentType);
  }

  // The files hold the student's file names and storage ids (FR-030).
  @override
  String toString() => 'UploadedDocumentModel(type: $type)';
}
