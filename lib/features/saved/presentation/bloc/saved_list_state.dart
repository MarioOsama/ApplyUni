import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_effect.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'saved_list_state.freezed.dart';

/// Which of F.1 and F.3 – F.6 the Saved tab shows.
enum SavedListStatus {
  /// The first load is running (F.4).
  loading,

  /// The list has programmes (F.1).
  loaded,

  /// The list is loaded and empty (F.3).
  empty,

  /// The load failed for another reason than the connection (F.5).
  error,

  /// The load failed with no connection (F.6).
  offline,
}

/// The Saved tab (F.1 – F.6; spec 006 US7).
///
/// Named `SavedListState` because the domain's `SavedState` is the shared
/// list the hearts read.
@Freezed(toStringOverride: false)
abstract class SavedListState with _$SavedListState {
  /// Creates a [SavedListState].
  ///
  /// [programmes] is the list, newest first, kept while a pull runs or
  /// fails. [pending] holds the programmes with a write in flight: their
  /// hearts wait. [effect] is the last message to show once.
  const factory SavedListState({
    @Default(SavedListStatus.loading) SavedListStatus status,
    @Default(<SavedProgramme>[]) List<SavedProgramme> programmes,
    @Default(<int>{}) Set<int> pending,
    @Default(false) bool picking,
    @Default(<int>[]) List<int> picked,
    @Default(false) bool comparing,
    SavedEffect? effect,
  }) = _SavedListState;

  const SavedListState._();

  // Counts only: the rows are the student's own list.
  @override
  String toString() =>
      'SavedListState(status: $status, programmes: ${programmes.length}, '
      'pending: ${pending.length}, picking: $picking, '
      'picked: ${picked.length})';
}
