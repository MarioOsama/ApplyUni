import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'field_results_state.freezed.dart';

/// A field's results (U.2, U.3, U.8, U.12, U.13; data-model §5).
@freezed
abstract class FieldResultsState with _$FieldResultsState {
  /// Creates a [FieldResultsState].
  ///
  /// [field] and [levels] come from Explore's overview (the session cache),
  /// so the header shows while the results load. [levelId] is the chosen
  /// level, null for every level: it is what U.2 closes with, so it is set
  /// from the route before anything loads. [results] stay while a pull to
  /// refresh runs or fails ([refreshFailure]); [failure] is why a load
  /// failed. [expanded] holds the universities whose cards show every
  /// programme. [CatalogueStatus.notFound] means no field has the id.
  const factory FieldResultsState({
    @Default(CatalogueStatus.loading) CatalogueStatus status,
    Field? field,
    @Default(<Level>[]) List<Level> levels,
    int? levelId,
    FieldResults? results,
    @Default(<int>{}) Set<int> expanded,
    Failure? failure,
    Failure? refreshFailure,
  }) = _FieldResultsState;
}
