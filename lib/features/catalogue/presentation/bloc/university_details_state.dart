import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'university_details_state.freezed.dart';

/// U.7's Programmes section (data-model §5): it loads on its own, under a
/// header that is already on screen (FR-017).
@freezed
abstract class ProgrammesSection with _$ProgrammesSection {
  /// Creates a [ProgrammesSection].
  ///
  /// [levelId] is the section's level, null for every level. [items] are
  /// the first programmes at it (3 at most) and [total] how many there are
  /// on every page. [CatalogueStatus.empty] means none at [levelId];
  /// [failure] is why a load failed (offline or failure).
  const factory ProgrammesSection({
    @Default(CatalogueStatus.loading) CatalogueStatus status,
    int? levelId,
    @Default(<Programme>[]) List<Programme> items,
    @Default(0) int total,
    Failure? failure,
  }) = _ProgrammesSection;
}

/// A university's details (U.7, U.10, U.14–U.16; data-model §5).
@freezed
abstract class UniversityDetailsState with _$UniversityDetailsState {
  /// Creates a [UniversityDetailsState].
  ///
  /// [status] is the screen's: loading while the university isn't known
  /// (U.14), success once its header can show, offline or failure when it
  /// couldn't be found out ([failure]), and notFound for an id the
  /// catalogue doesn't have (U.10). [levels] are the visible levels, for
  /// the level sheet; empty until they load. [refreshFailure] is a failed
  /// pull to refresh: what is on screen stays.
  const factory UniversityDetailsState({
    @Default(CatalogueStatus.loading) CatalogueStatus status,
    University? university,
    @Default(<Level>[]) List<Level> levels,
    @Default(ProgrammesSection()) ProgrammesSection section,
    Failure? failure,
    Failure? refreshFailure,
  }) = _UniversityDetailsState;
}
