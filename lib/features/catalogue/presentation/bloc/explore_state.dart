import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'explore_state.freezed.dart';

/// Explore (U.1, data-model §5).
@freezed
abstract class ExploreState with _$ExploreState {
  /// Creates an [ExploreState].
  ///
  /// [overview] is set once Explore has loaded, and stays while a pull to
  /// refresh runs or fails. [failure] is why the first load failed;
  /// [refreshFailure] why a pull failed while [overview] stayed on screen
  /// (spec Edge Cases: what is on screen stays). [levelId] is the chosen
  /// level, null for every level.
  const factory ExploreState({
    @Default(CatalogueStatus.loading) CatalogueStatus status,
    ExploreOverview? overview,
    int? levelId,
    Failure? failure,
    Failure? refreshFailure,
  }) = _ExploreState;
}
