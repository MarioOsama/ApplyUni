import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';

/// Picks a document and makes it ready to send (spec 007, FR-013..FR-016).
// A class, not a function, so the file preparer can implement it through
// get_it and tests can mock it.
abstract interface class DocumentPicker {
  /// Lets the student choose a file from [source] for the [type] slot, then
  /// checks it by content and size and reduces an image under the size cap.
  ///
  /// [takenNames] are the names of every listed document and every running
  /// upload: a photo is named so it never equals one of them (a `-2`
  /// suffix, FR-015a).
  /// Nothing is thrown: refusals, a denied permission and a cancel come back
  /// as the [PickResult] cases.
  Future<PickResult> pick(
    PickSource source,
    DocumentType type, {
    Set<String> takenNames = const {},
  });

  /// Deletes the temporary copy behind [file] and nothing else (FR-020).
  ///
  /// For a picked file nobody will upload, such as one that arrives after
  /// the student left the screen. Idempotent: a file already gone is fine.
  /// Never throws.
  Future<void> discard(PickedFile file);
}
