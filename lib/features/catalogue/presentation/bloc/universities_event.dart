import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'universities_event.freezed.dart';

/// What the Universities list reports (data-model §5).
@Freezed(toStringOverride: false)
sealed class UniversitiesEvent with _$UniversitiesEvent {
  /// The page opened: load the list, from the session cache when it has
  /// it. "Try again" sends it too.
  const factory UniversitiesEvent.started() = UniversitiesStarted;

  /// Pull to refresh: reload from the server. [done] completes when the
  /// reload ends, so the refresh indicator shows until then.
  const factory UniversitiesEvent.refreshed({Completer<void>? done}) =
      UniversitiesRefreshed;

  /// The search text changed. Debounced: only the last text of a burst is
  /// applied (research R11, FR-006).
  const factory UniversitiesEvent.queryChanged(String text) =
      UniversitiesQueryChanged;

  /// The × or "Clear search" emptied the search: every university again,
  /// at once.
  const factory UniversitiesEvent.cleared() = UniversitiesCleared;

  const UniversitiesEvent._();

  // The search text is what the student typed: it never goes in a log or a
  // bloc observer's output (FR-040).
  @override
  String toString() => switch (this) {
    UniversitiesStarted() => 'UniversitiesEvent.started()',
    UniversitiesRefreshed() => 'UniversitiesEvent.refreshed()',
    UniversitiesQueryChanged(:final text) =>
      'UniversitiesEvent.queryChanged(${text.isEmpty ? 'empty' : 'hidden'})',
    UniversitiesCleared() => 'UniversitiesEvent.cleared()',
  };
}
