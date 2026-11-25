import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';

/// Deletes the temporary copies picking leaves on the phone (spec 007,
/// FR-020: documents are not kept).
///
/// A data-layer contract: the file preparer implements it and the upload
/// store depends on it.
abstract interface class PickedFileDiscarder {
  /// Deletes the file at [file]'s path and nothing else.
  ///
  /// Idempotent: a file that is already gone is fine. Never throws.
  Future<void> discard(PickedFile file);

  /// Wipes every temporary file the file picker made.
  ///
  /// That includes the copies other jobs still hold, so call it only when no
  /// job holds a file. Never throws.
  Future<void> clearPickerCache();
}
