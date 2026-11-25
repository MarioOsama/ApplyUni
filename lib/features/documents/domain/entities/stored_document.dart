import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:equatable/equatable.dart';

/// One filled slot: a document the student has uploaded (spec 007,
/// data-model §2.1).
///
/// It holds no size and no storage id.
class StoredDocument extends Equatable {
  /// Creates a [StoredDocument].
  const StoredDocument({
    required this.type,
    required this.fileName,
    required this.kind,
    this.uploadedOn,
  });

  /// The slot it fills.
  final DocumentType type;

  /// The file's name as the student uploaded it.
  final String fileName;

  /// What the name's ending says the file is.
  final FileKind kind;

  /// The day it was uploaded, as the server wrote it; null when it sent
  /// none.
  final DateTime? uploadedOn;

  @override
  List<Object?> get props => [type, fileName, kind, uploadedOn];

  // The file name is the student's personal data (FR-030).
  @override
  String toString() => 'StoredDocument(type: ${type.name}, kind: ${kind.name})';
}
