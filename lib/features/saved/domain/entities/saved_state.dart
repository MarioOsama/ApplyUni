import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:equatable/equatable.dart';

/// What the app knows about the student's Saved list (spec 006, research
/// R9): the one state every heart and the Saved tab read.
sealed class SavedState extends Equatable {
  const SavedState();

  @override
  List<Object?> get props => const [];
}

/// Nothing asked yet, or the student left and the list was dropped.
final class SavedIdle extends SavedState {
  /// Creates a [SavedIdle].
  const SavedIdle();
}

/// The first load is running.
final class SavedLoading extends SavedState {
  /// Creates a [SavedLoading].
  const SavedLoading();
}

/// The list is loaded.
final class SavedLoaded extends SavedState {
  /// Creates a [SavedLoaded].
  const SavedLoaded(
    this.programmes, [
    this.pending = const {},
    this.leftCatalogue = const [],
  ]);

  /// The saved programmes, newest first.
  final List<SavedProgramme> programmes;

  /// The programme ids with a save or remove in flight: their hearts are
  /// disabled.
  final Set<int> pending;

  /// The rows the previous list held that this list lost because their
  /// programme left the catalogue (spec 006 FR-034): carried by the one
  /// state a load made, so a listener can say so once. Empty in every state
  /// after it, and when there was no previous list to name them from.
  final List<SavedProgramme> leftCatalogue;

  /// Whether programme [programmeId] is in the list.
  bool contains(int programmeId) =>
      programmes.any((row) => row.programmeId == programmeId);

  /// Whether a write for [programmeId] is in flight.
  bool isPending(int programmeId) => pending.contains(programmeId);

  @override
  List<Object?> get props => [programmes, pending, leftCatalogue];
}

/// The first load failed; asking again retries.
final class SavedFailed extends SavedState {
  /// Creates a [SavedFailed].
  const SavedFailed(this.failure);

  /// Why it failed.
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
