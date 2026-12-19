import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/compare/compare_preview_samples.dart';
import 'package:apply_uni_app/app/dev/saved/saved_preview_remote.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/features/saved/data/repositories/saved_repository_impl.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:logger/logger.dart';

/// The Saved list of one Saved or Compare preview entry (spec 006, T079):
/// the real use cases, cubits, repository and store over
/// [PreviewSavedRemote], never from get_it, so the student's real Saved
/// list is never read or changed.
final class SavedPreviewKit {
  /// Creates the kit for [scenario]; nothing loads until a cubit asks.
  SavedPreviewKit(PreviewScenario scenario)
    : _connectivity = GetConnectivityStatusUseCase(
        PreviewCatalogueConnectivity(
          scenario.deviceOffline
              ? ConnectivityStatus.offline
              : ConnectivityStatus.online,
        ),
      ),
      _repository = SavedRepositoryImpl(
        remote: PreviewSavedRemote(scenario),
        store: SavedStore(),
        logger: AppLogger(
          redactor: const Redactor(),
          output: _SilentOutput(),
        ),
      );

  /// The programme "saved in flight" saves: it is not in the usual list.
  static const int extraProgrammeId = 106;

  final GetConnectivityStatusUseCase _connectivity;
  final SavedRepositoryImpl _repository;

  LoadSavedUseCase get _load => LoadSavedUseCase(_repository);
  WatchSavedUseCase get _watch => WatchSavedUseCase(_repository);
  SaveProgrammeUseCase get _save =>
      SaveProgrammeUseCase(_repository, _connectivity);
  RemoveSavedProgrammeUseCase get _remove =>
      RemoveSavedProgrammeUseCase(_repository, _connectivity);

  /// The Saved tab's cubit; call `start` on it to load the list.
  SavedCubit savedCubit() => SavedCubit(
    watchSaved: _watch,
    loadSaved: _load,
    saveProgramme: _save,
    removeSavedProgramme: _remove,
  );

  /// The heart of programme [programmeId] on P.1; call `init` on it.
  HeartCubit heartCubit(int programmeId) => HeartCubit(
    programmeId: programmeId,
    loadSaved: _load,
    watchSaved: _watch,
    saveProgramme: _save,
    removeSaved: _remove,
  );

  /// Saves the extra programme, as a tap on its heart would.
  Future<void> saveExtra() async {
    await _save(
      SaveProgrammeParams(
        SavedProgramme.fromProgramme(
          ComparePreviewSamples.programme(extraProgrammeId),
        ),
      ),
    );
  }
}

// The repository logs the type of a failure; the previews stay quiet.
final class _SilentOutput extends LogOutput {
  @override
  void output(OutputEvent event) {}
}
