import 'dart:async';

import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'university_programmes_event.freezed.dart';

/// What P.2 reports (data-model §5, research R9).
@freezed
sealed class UniversityProgrammesEvent with _$UniversityProgrammesEvent {
  /// The page opened on university [universityId] (null: an id that isn't
  /// a number, U.10) at [levelId], or every level when the university has
  /// nothing at it (US4 #4).
  const factory UniversityProgrammesEvent.started({
    required int? universityId,
    int? levelId,
  }) = UniversityProgrammesStarted;

  /// A level chip, or P.3's "Show all programmes" (null): the list starts
  /// again at that level, with no fallback (P.3 says when there is none).
  const factory UniversityProgrammesEvent.levelChanged(int? levelId) =
      UniversityProgrammesLevelChanged;

  /// The list came within a screen of its end ([retry] false), or the
  /// "Try again" row was tapped after a next page failed ([retry] true).
  /// One that comes while a page loads is dropped.
  const factory UniversityProgrammesEvent.nextPageRequested({
    @Default(false) bool retry,
  }) = UniversityProgrammesNextPageRequested;

  /// "Try again" on P.8 or P.9: the first page again.
  const factory UniversityProgrammesEvent.retried() =
      UniversityProgrammesRetried;

  /// Pull to refresh. [done] completes when the reload ends, so the
  /// indicator shows until then.
  const factory UniversityProgrammesEvent.refreshed({Completer<void>? done}) =
      UniversityProgrammesRefreshed;

  /// The visible levels arrived, for the chips. The bloc adds it itself:
  /// they load beside the list and never hold it up.
  const factory UniversityProgrammesEvent.levelsLoaded(List<Level> levels) =
      UniversityProgrammesLevelsLoaded;
}
