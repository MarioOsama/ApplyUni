import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:equatable/equatable.dart';

/// What picking a document gave (spec 007, data-model §2.1).
sealed class PickResult extends Equatable {
  const PickResult();

  @override
  List<Object?> get props => const [];
}

/// A usable file.
final class Picked extends PickResult {
  /// Creates a [Picked] with [file].
  const Picked(this.file);

  /// The file to upload.
  final PickedFile file;

  @override
  List<Object?> get props => [file];
}

/// A file the app refused.
final class Rejected extends PickResult {
  /// Creates a [Rejected] for the file called [name].
  const Rejected(this.rejection, this.name);

  /// Why it was refused.
  final FileRejection rejection;

  /// The refused file's name, for the banner.
  final String name;

  @override
  List<Object?> get props => [rejection, name];

  // The name is the student's personal data (FR-030).
  @override
  String toString() => 'Rejected(rejection: $rejection)';
}

/// The student denied the permission [source] needs.
final class AccessDenied extends PickResult {
  /// Creates an [AccessDenied] for [source].
  const AccessDenied(this.source);

  /// The source whose permission was denied.
  final PickSource source;

  @override
  List<Object?> get props => [source];
}

/// The student left the picker without choosing.
final class PickCancelled extends PickResult {
  /// Creates a [PickCancelled].
  const PickCancelled();
}
