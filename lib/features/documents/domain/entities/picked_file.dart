import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:equatable/equatable.dart';

/// A file the student picked, after the content check and any reduction
/// (spec 007, data-model §2.1).
class PickedFile extends Equatable {
  /// Creates a [PickedFile].
  const PickedFile({
    required this.name,
    required this.lengthInBytes,
    required this.kind,
    required this.path,
  });

  /// The name shown to the student and sent as the file name.
  final String name;

  /// The size in bytes.
  final int lengthInBytes;

  /// What the content says the file is.
  final FileKind kind;

  /// Where the temporary copy lives; deleted when the job leaves the store.
  final String path;

  @override
  List<Object?> get props => [name, lengthInBytes, kind, path];

  // The name and the path identify the student's file, and its size tells
  // it apart from the others (FR-030, SC-008): the kind only.
  @override
  String toString() => 'PickedFile(kind: ${kind.name})';
}
