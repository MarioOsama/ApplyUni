import 'dart:typed_data';

import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:equatable/equatable.dart';

/// The bytes of an uploaded document, for the preview only (spec 007,
/// data-model §2.1). Never persisted.
class DocumentContent extends Equatable {
  /// Creates a [DocumentContent].
  const DocumentContent({required this.kind, required this.bytes});

  /// What the bytes are.
  final FileKind kind;

  /// The file's content.
  final Uint8List bytes;

  @override
  List<Object?> get props => [kind, bytes];

  // The content is the student's document (FR-030).
  @override
  String toString() => 'DocumentContent(kind: ${kind.name})';
}
