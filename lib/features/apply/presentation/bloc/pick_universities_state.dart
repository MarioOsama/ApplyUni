import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'pick_universities_state.freezed.dart';

/// Where Pick universities' list stands (AP.3).
enum PickUniversitiesStatus {
  /// Finding the universities, with nothing to show yet.
  loading,

  /// The universities are on screen.
  success,

  /// The search failed with something other than a lost connection.
  failure,

  /// The phone is offline and nothing was found for this programme yet.
  offline,
}

/// Pick universities (AP.3 / AP.4; spec 006 US1).
@freezed
abstract class PickUniversitiesState with _$PickUniversitiesState {
  /// Creates a [PickUniversitiesState].
  ///
  /// [subject] and [startUniversityId] are the selection's when the screen
  /// opened; they stay when the selection is cleared on screen, so the
  /// student can tick again. [offerings] are the rows, the start first.
  /// [picked] are the ticked universities' ids, mirrored from the
  /// selection. [showAll] is true once "Show {n} more" was tapped.
  const factory PickUniversitiesState({
    @Default(PickUniversitiesStatus.loading) PickUniversitiesStatus status,
    Programme? subject,
    int? startUniversityId,
    @Default(<Offering>[]) List<Offering> offerings,
    @Default(<int>{}) Set<int> picked,
    @Default(false) bool showAll,
    Failure? failure,
  }) = _PickUniversitiesState;

  const PickUniversitiesState._();

  /// How many rows show before "Show {n} more".
  static const int firstRows = 5;

  /// Whether [Selection.max] universities are ticked: the other rows are
  /// disabled, with AP.4's note.
  bool get limitReached => picked.length >= Selection.max;

  /// The rows on screen.
  List<Offering> get visible =>
      showAll ? offerings : offerings.take(firstRows).toList();

  /// How many rows "Show {n} more" would add; 0 hides it.
  int get hiddenCount => offerings.length - visible.length;
}
