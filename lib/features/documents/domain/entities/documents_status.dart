import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:equatable/equatable.dart';

/// What the student has uploaded: the passport and the attachments (spec 007,
/// data-model §2.1).
class DocumentsStatus extends Equatable {
  /// Creates a [DocumentsStatus].
  const DocumentsStatus({
    required this.complete,
    this.passport,
    this.attachments = const [],
    this.maxAttachments = defaultMaxAttachments,
  });

  /// The most attachments a student may keep when the server names no
  /// maximum (it sends `maxAttachments: 10`).
  static const int defaultMaxAttachments = 10;

  /// The passport is one file: a new upload replaces it. D.1's counter reads
  /// "1 of 1" against it.
  static const int maxPassportFiles = 1;

  /// The passport; null while there is none. There is at most one: a new
  /// upload replaces it in place.
  final StoredDocument? passport;

  /// The attachments, oldest first, as the server sent them. Files with the
  /// same name are separate entries.
  final List<StoredDocument> attachments;

  /// The most attachments the server lets the student keep.
  final int maxAttachments;

  /// Whether the server says the student has a passport and at least one
  /// attachment. The server's value wins over the files when they disagree.
  final bool complete;

  /// The file with the server id [id], among the passport and the
  /// attachments; null when there is none.
  StoredDocument? of(int id) {
    final passport = this.passport;
    if (passport != null && passport.id == id) return passport;
    for (final attachment in attachments) {
      if (attachment.id == id) return attachment;
    }
    return null;
  }

  /// The file a screen addressed by a type shows: the passport, or the oldest
  /// attachment; null when the type has no file.
  ///
  /// Only for screens that still name a type (the preview's route); a file
  /// is addressed by its id through [of].
  StoredDocument? firstOf(DocumentType type) => switch (type) {
    DocumentType.passport => passport,
    DocumentType.attachment => attachments.firstOrNull,
  };

  /// The types the student still lacks: the passport when there is none, an
  /// attachment when the list is empty.
  Set<DocumentType> get missing => {
    if (passport == null) DocumentType.passport,
    if (attachments.isEmpty) DocumentType.attachment,
  };

  /// Whether the student already keeps the most attachments the server
  /// allows.
  bool get attachmentsFull => attachments.length >= maxAttachments;

  @override
  List<Object?> get props => [passport, attachments, maxAttachments, complete];
}
