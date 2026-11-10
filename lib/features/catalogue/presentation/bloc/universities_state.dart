import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'universities_state.freezed.dart';

/// The Universities list and its search (U.4–U.6, U.8, U.9, U.11,
/// data-model §5).
@Freezed(toStringOverride: false)
abstract class UniversitiesState with _$UniversitiesState {
  /// Creates a [UniversitiesState].
  ///
  /// [all] is every university in catalogue order. [matches] are the ones
  /// whose name holds [query], and [others] the rest; with no query,
  /// [matches] is [all] and [others] is empty. [failure] is why the first
  /// load failed; [refreshFailure] why a pull failed while the list stayed
  /// on screen.
  const factory UniversitiesState({
    @Default(CatalogueStatus.loading) CatalogueStatus status,
    @Default(<University>[]) List<University> all,
    @Default('') String query,
    @Default(<University>[]) List<University> matches,
    @Default(<University>[]) List<University> others,
    Failure? failure,
    Failure? refreshFailure,
  }) = _UniversitiesState;

  const UniversitiesState._();

  // The query is what the student typed: it never goes in a log or a
  // bloc observer's output (FR-040). Only whether there is one shows.
  @override
  String toString() =>
      'UniversitiesState(status: $status, all: ${all.length}, '
      'query: ${query.isEmpty ? 'none' : 'hidden'}, '
      'matches: ${matches.length}, others: ${others.length}, '
      'failure: $failure, refreshFailure: $refreshFailure)';
}
