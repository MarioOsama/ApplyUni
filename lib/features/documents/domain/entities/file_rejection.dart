import 'package:equatable/equatable.dart';

/// Why a picked file was refused on the device (spec 007, FR-014).
///
/// A sealed class, not an enum, because [TooBig] carries the size.
sealed class FileRejection extends Equatable {
  const FileRejection();

  @override
  List<Object?> get props => const [];
}

/// The file is not a PDF, JPG or PNG (checked by content).
final class UnsupportedType extends FileRejection {
  /// Creates an [UnsupportedType].
  const UnsupportedType();
}

/// The file is over the size limit, even after reducing an image.
final class TooBig extends FileRejection {
  /// Creates a [TooBig] for a file of [sizeBytes].
  const TooBig(this.sizeBytes);

  /// The file's size in bytes.
  final int sizeBytes;

  @override
  List<Object?> get props => [sizeBytes];

  // Equatable would print the size, which tells the student's file apart
  // (FR-030, SC-008).
  @override
  String toString() => 'TooBig()';
}

/// The file could not be read or converted.
final class Unusable extends FileRejection {
  /// Creates an [Unusable].
  const Unusable();
}
