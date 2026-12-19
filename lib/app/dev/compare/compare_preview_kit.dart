import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/compare/compare_preview_samples.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/replace_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_cubit.dart';

/// The comparison and catalogue of one Saved or Compare preview entry
/// (spec 006, T079): the real use cases and cubits over a comparison store
/// and a stub catalogue of the entry's own, never from get_it, so the
/// student's real comparison is never read or changed.
///
/// The stub catalogue serves P.1, the comparison's refresh and F.2's
/// hand-off, with the entry's answers.
final class ComparePreviewKit {
  /// Creates the kit for [scenario], with its programmes already compared.
  ComparePreviewKit(PreviewScenario scenario)
    : _catalogue = PreviewCatalogueRepository(
        scenario.catalogue,
        offline: scenario.catalogueOffline,
      ),
      _connectivity = GetConnectivityStatusUseCase(
        PreviewCatalogueConnectivity(
          scenario.deviceOffline
              ? ConnectivityStatus.offline
              : ConnectivityStatus.online,
        ),
      ) {
    _repository.replace(ComparePreviewSamples.compared(scenario.compared));
  }

  final PreviewCatalogueRepository _catalogue;
  final GetConnectivityStatusUseCase _connectivity;
  final ComparisonRepositoryImpl _repository = ComparisonRepositoryImpl(
    ComparisonStore(),
  );

  GetProgrammeUseCase get _getProgramme => GetProgrammeUseCase(_catalogue);
  GetExploreOverviewUseCase get _getOverview =>
      GetExploreOverviewUseCase(_catalogue);

  /// How many programmes are compared now.
  int get comparedCount => _repository.current.length;

  /// The Compare page's cubit; refresh it once the page is on screen.
  CompareCubit compareCubit() => CompareCubit(
    watchComparison: WatchComparisonUseCase(_repository),
    removeFromComparison: RemoveFromComparisonUseCase(_repository),
    updateComparedProgramme: UpdateComparedProgrammeUseCase(_repository),
    getProgramme: _getProgramme,
    getOverview: _getOverview,
  );

  /// P.1's compare button cubit.
  CompareButtonCubit buttonCubit() => CompareButtonCubit(
    addToComparison: AddToComparisonUseCase(_repository),
    removeFromComparison: RemoveFromComparisonUseCase(_repository),
    watchComparison: WatchComparisonUseCase(_repository),
  );

  /// F.2's "Compare {n} programmes" cubit.
  ComparePicksCubit picksCubit() => ComparePicksCubit(
    replaceComparison: ReplaceComparisonUseCase(_repository, _getProgramme),
  );

  /// P.1's cubit over the stub catalogue; load a programme into it.
  ProgrammeDetailsCubit programmeCubit() => ProgrammeDetailsCubit(
    getProgramme: _getProgramme,
    getOverview: _getOverview,
    getConnectivity: _connectivity,
  );
}
