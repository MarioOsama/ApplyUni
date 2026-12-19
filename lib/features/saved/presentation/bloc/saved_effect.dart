import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';

/// Something the Saved page tells the student once, as a snackbar (F.1, F.7,
/// F.8; spec 006 US7, FR-021a, FR-023).
///
/// Effects ride in `SavedListState.effect` and are compared by identity, so
/// the page shows each one once, and the same kind twice in a row still
/// shows twice. Create a new instance every time: never a `const` one.
sealed class SavedEffect {
  /// Creates an effect.
  SavedEffect();
}

/// The row left the list: "Removed from Saved", with Undo.
final class SavedRemovedEffect extends SavedEffect {
  /// Creates the effect for [row], which sat at [index].
  SavedRemovedEffect(this.row, this.index);

  /// The row that went.
  final SavedProgramme row;

  /// Where it sat, so Undo puts it back in its place.
  final int index;
}

/// Removing failed and the row is back: F.8's removal text, with Retry.
final class SavedRemoveFailedEffect extends SavedEffect {
  /// Creates the effect for programme [programmeId].
  SavedRemoveFailedEffect(this.programmeId);

  /// The programme whose removal failed; Retry removes it again.
  final int programmeId;
}

/// Undo could not save the row again: F.8's text, with Retry.
final class SavedSaveFailedEffect extends SavedEffect {
  /// Creates the effect for [row], which belongs at [index].
  SavedSaveFailedEffect(this.row, this.index);

  /// The row to save again.
  final SavedProgramme row;

  /// Its old place in the list.
  final int index;
}

/// The phone has no connection: nothing changed (FR-023).
final class SavedOfflineEffect extends SavedEffect {
  /// Creates the effect.
  SavedOfflineEffect();
}

/// The programme left the catalogue, so Undo could not save it again.
final class SavedProgrammeGoneEffect extends SavedEffect {
  /// Creates the effect for the programme called [name].
  SavedProgrammeGoneEffect(this.name);

  /// The programme's name.
  final String name;
}

/// The list was read again and the programmes called [names] are no longer
/// in the catalogue, so they left it (FR-034).
///
/// **PROVISIONAL**: the server's way of saying so (a wishlist item with
/// `program: null`) was never captured; re-check it when it is.
final class SavedLeftCatalogueEffect extends SavedEffect {
  /// Creates the effect for the programmes called [names], in list order.
  SavedLeftCatalogueEffect(this.names);

  /// The names of the programmes that left, as the list last showed them.
  final List<String> names;
}

/// A pull to refresh failed; the list on screen stays.
final class SavedRefreshFailedEffect extends SavedEffect {
  /// Creates the effect for [failure].
  SavedRefreshFailedEffect(this.failure);

  /// Why the pull failed; the page shows its localized message.
  final Failure failure;
}
