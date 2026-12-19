import 'package:apply_uni_app/features/documents/data/models/document_slot_model.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'documents_mine_model.freezed.dart';
part 'documents_mine_model.g.dart';

/// The `data` of `GET Documents/mine`:
/// `{complete, maxAttachments, documents: [slot]}` (spec 007 data-model
/// §2.2; `mine_*_200.json`, 2026-11-27 and 2026-11-29).
@Freezed(toJson: false)
abstract class DocumentsMineModel with _$DocumentsMineModel {
  /// Creates a [DocumentsMineModel].
  const factory DocumentsMineModel({
    @Default(false) bool complete,
    int? maxAttachments,
    @Default(<DocumentSlotModel>[]) List<DocumentSlotModel> documents,
  }) = _DocumentsMineModel;

  const DocumentsMineModel._();

  /// Parses the reply's `data`: a `data` that is not an object throws a
  /// [FormatException], which the API client turns into a parse failure.
  factory DocumentsMineModel.fromData(Object? data) => switch (data) {
    final Map<String, dynamic> map => DocumentsMineModel.fromJson(map),
    _ => throw const FormatException('Expected a JSON object'),
  };

  /// Parses the reply's `data` object.
  factory DocumentsMineModel.fromJson(Map<String, dynamic> json) =>
      _$DocumentsMineModelFromJson(json);

  // The files of every known slot of [type], in the server's order.
  List<StoredDocument> _filesOf(DocumentType type) => [
    for (final slot in documents)
      if (slot.documentType == type) ...slot.toStoredDocuments(),
  ];

  // A passport is one file; should the server ever list more, the first
  // wins.
  StoredDocument? get _passport => _filesOf(DocumentType.passport).firstOrNull;

  List<StoredDocument> get _attachments => _filesOf(DocumentType.attachment);

  /// The status the domain reads.
  ///
  /// `complete` is the server's value; the passport and the attachments are
  /// mapped on their own. When they disagree, see [completeDisagrees]. A
  /// missing or non-positive `maxAttachments` is
  /// [DocumentsStatus.defaultMaxAttachments].
  DocumentsStatus toEntity() {
    final max = maxAttachments;
    return DocumentsStatus(
      passport: _passport,
      attachments: _attachments,
      maxAttachments: max != null && max > 0
          ? max
          : DocumentsStatus.defaultMaxAttachments,
      complete: complete,
    );
  }

  /// Whether the server's `complete` differs from "a passport and at least
  /// one attachment are listed".
  ///
  /// The server's value wins in [toEntity]; the repository logs the
  /// disagreement at `warning`, without names.
  bool get completeDisagrees => complete != (filledSlots == 2);

  /// How many types hold a file (0 to 2), for that log line.
  int get filledSlots =>
      (_passport == null ? 0 : 1) + (_attachments.isEmpty ? 0 : 1);

  // The slots hold the student's file names (FR-030).
  @override
  String toString() =>
      'DocumentsMineModel(complete: $complete, slots: ${documents.length})';
}
