import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:equatable/equatable.dart';

/// What one read of the Saved list from the server brought (spec 006,
/// FR-034).
///
/// Besides the rows, it names the saved programmes the server answered
/// without any programme details: the programme left the catalogue, so
/// there is nothing to show for it.
///
/// **PROVISIONAL**: that "answered without details" is a wishlist item with
/// `program: null`, a shape never captured (it rests on
/// `test/fixtures/api/saved/wishlist_item_null_program_PROVISIONAL.json`).
/// Re-check it, and this type, when the real reply is captured.
class SavedFetch extends Equatable {
  /// Creates a [SavedFetch].
  const SavedFetch(
    this.programmes, {
    this.leftCatalogueIds = const [],
  });

  /// The rows to show, in the server's order.
  final List<SavedProgramme> programmes;

  /// The ids of the saved programmes the server answered with no programme
  /// details, so the catalogue no longer has them. They are not in
  /// [programmes].
  final List<int> leftCatalogueIds;

  @override
  List<Object?> get props => [programmes, leftCatalogueIds];
}
