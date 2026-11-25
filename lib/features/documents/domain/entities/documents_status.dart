import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:equatable/equatable.dart';

/// What the student has uploaded: the two slots (spec 007, data-model
/// §2.1).
class DocumentsStatus extends Equatable {
  /// Creates a [DocumentsStatus].
  const DocumentsStatus({
    required this.complete,
    this.passport,
    this.attachment,
  });

  /// The passport slot; null while it is empty.
  final StoredDocument? passport;

  /// The attachment slot; null while it is empty.
  final StoredDocument? attachment;

  /// Whether the server says both are uploaded. The server's value wins
  /// over the slots when they disagree.
  final bool complete;

  /// The slot of [type].
  StoredDocument? of(DocumentType type) => switch (type) {
    DocumentType.passport => passport,
    DocumentType.attachment => attachment,
  };

  /// The types whose slot is empty.
  Set<DocumentType> get missing => {
    if (passport == null) DocumentType.passport,
    if (attachment == null) DocumentType.attachment,
  };

  @override
  List<Object?> get props => [passport, attachment, complete];
}
