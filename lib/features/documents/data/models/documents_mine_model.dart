import 'package:apply_uni_app/features/documents/data/models/document_slot_model.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'documents_mine_model.freezed.dart';
part 'documents_mine_model.g.dart';

/// The `data` of `GET Documents/mine`: `{complete, documents: [slot]}`
/// (spec 007 data-model §2.2; `mine_*_200.json`, 2026-11-25).
@Freezed(toJson: false)
abstract class DocumentsMineModel with _$DocumentsMineModel {
  /// Creates a [DocumentsMineModel].
  const factory DocumentsMineModel({
    @Default(false) bool complete,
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

  // The filled slot of each known type; a slot of an unknown type is
  // skipped, and the first filled slot of a type wins.
  Map<DocumentType, StoredDocument> get _stored {
    final stored = <DocumentType, StoredDocument>{};
    // Reversed, so the first slot of a type is the one left in the map.
    for (final slot in documents.reversed) {
      final document = slot.toStoredDocument();
      if (document != null) stored[document.type] = document;
    }
    return stored;
  }

  /// The status the domain reads.
  ///
  /// `complete` is the server's value; the two slots are mapped on their
  /// own. When they disagree, see [completeDisagrees].
  DocumentsStatus toEntity() {
    final stored = _stored;
    return DocumentsStatus(
      passport: stored[DocumentType.passport],
      attachment: stored[DocumentType.attachment],
      complete: complete,
    );
  }

  /// Whether the server's `complete` differs from "both slots are filled".
  ///
  /// The server's value wins in [toEntity]; the repository logs the
  /// disagreement at `warning`, without names.
  bool get completeDisagrees =>
      complete != (_stored.length == DocumentType.values.length);

  /// How many slots are filled, for that log line.
  int get filledSlots => _stored.length;

  // The slots hold the student's file names (FR-030).
  @override
  String toString() =>
      'DocumentsMineModel(complete: $complete, slots: ${documents.length})';
}
