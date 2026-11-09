import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/catalogue_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'university_programmes_state.freezed.dart';

/// Where the next page of P.2 stands.
enum NextPageStatus {
  /// None loading; one may be asked for.
  idle,

  /// One is on the wire.
  loading,

  /// The last one failed: the "Try again" row shows, and only it asks
  /// again.
  failure,
}

/// A university's programmes (P.2, P.3, P.7–P.9; data-model §5).
@freezed
abstract class UniversityProgrammesState with _$UniversityProgrammesState {
  /// Creates a [UniversityProgrammesState].
  ///
  /// [status] is the first page's: loading (P.7), success, empty for none
  /// at [levelId] (P.3), offline (P.9), failure (P.8), or notFound (U.10).
  /// [university] is known as soon as the cached list has it, before the
  /// first page. [levels] are the visible levels, for the chips; empty
  /// until they load. [items] are every page loaded so far, [page] the
  /// last one loaded and [lastPage] the last there is; [total] counts the
  /// programmes at [levelId]. [refreshFailure] is a failed pull: the list
  /// stays.
  const factory UniversityProgrammesState({
    @Default(CatalogueStatus.loading) CatalogueStatus status,
    University? university,
    @Default(<Level>[]) List<Level> levels,
    int? levelId,
    @Default(<Programme>[]) List<Programme> items,
    @Default(0) int page,
    @Default(0) int lastPage,
    @Default(0) int total,
    @Default(NextPageStatus.idle) NextPageStatus nextPageStatus,
    Failure? failure,
    Failure? refreshFailure,
  }) = _UniversityProgrammesState;

  const UniversityProgrammesState._();

  /// Whether pages remain after [page].
  bool get hasMore => status == CatalogueStatus.success && page < lastPage;

  /// The list emptied and loading again at [levelId] (a level change).
  UniversityProgrammesState reset(int? levelId) => copyWith(
    status: CatalogueStatus.loading,
    levelId: levelId,
    items: const [],
    page: 0,
    lastPage: 0,
    total: 0,
    nextPageStatus: NextPageStatus.idle,
    failure: null,
    refreshFailure: null,
  );

  /// The first [page] at [levelId] in place of the list: empty (P.3) when
  /// it has nothing. An empty page is also the last one.
  UniversityProgrammesState withFirstPage(ProgrammePage page, int? levelId) =>
      copyWith(
        status: page.total == 0 || page.items.isEmpty
            ? CatalogueStatus.empty
            : CatalogueStatus.success,
        levelId: levelId,
        items: page.items,
        page: page.page,
        lastPage: page.items.isEmpty ? page.page : page.lastPage,
        total: page.total,
        nextPageStatus: NextPageStatus.idle,
        failure: null,
        refreshFailure: null,
      );

  /// The first page failed: P.9 for a lost connection, else P.8.
  UniversityProgrammesState withFailure(Failure failure) => copyWith(
    status: failure is NetworkFailure
        ? CatalogueStatus.offline
        : CatalogueStatus.failure,
    items: const [],
    page: 0,
    lastPage: 0,
    total: 0,
    nextPageStatus: NextPageStatus.idle,
    failure: failure is NetworkFailure ? const Failure.network() : failure,
  );
}
