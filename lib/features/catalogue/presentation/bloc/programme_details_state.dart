import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'programme_details_state.freezed.dart';

/// A programme's details (P.1, P.5, P.10, its not-found, error and
/// offline states; data-model §5). P.6 reads the same state.
@freezed
abstract class ProgrammeDetailsState with _$ProgrammeDetailsState {
  /// Creates a [ProgrammeDetailsState].
  ///
  /// [status] is loading until the programme is known (P.5), then
  /// success; offline or failure when it couldn't be loaded ([failure]);
  /// notFound for an id the catalogue doesn't have. [university] is the
  /// programme's university from the list, null when it isn't listed (the
  /// header is then name-only). [levels] and [fields] name the tags in the
  /// app's language; empty until the overview arrives, which never holds
  /// the screen up. [refreshFailure] is a failed pull to refresh: what is
  /// on screen stays.
  const factory ProgrammeDetailsState({
    @Default(CatalogueStatus.loading) CatalogueStatus status,
    Programme? programme,
    University? university,
    @Default(<Level>[]) List<Level> levels,
    @Default(<Field>[]) List<Field> fields,
    Failure? failure,
    Failure? refreshFailure,
  }) = _ProgrammeDetailsState;
}
