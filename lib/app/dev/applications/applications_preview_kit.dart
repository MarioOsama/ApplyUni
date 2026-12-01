import 'package:apply_uni_app/app/dev/applications/applications_preview_entry.dart';
import 'package:apply_uni_app/app/dev/applications/applications_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/applications/applications_preview_repository.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_catalogue.dart';
import 'package:apply_uni_app/app/dev/preview_connectivity.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/watch_applications_changes_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';

/// The world of one Applications screens entry (spec 007, T066): its own
/// stub repository and connectivity, the sample catalogue the labels and
/// rows read, and the real use cases and cubits over them, never from
/// get_it.
///
/// The student's own applications are never read: the entry starts from
/// [ApplicationsPreviewEntry]'s samples.
final class ApplicationsPreviewKit {
  /// Creates the kit for [entry].
  ApplicationsPreviewKit(this.entry)
    : _repository = ApplicationsPreviewRepository(
        entry.reply,
        failRefresh: entry.opening == ApplicationsPreviewOpening.refreshFails,
      ),
      connectivity = PreviewConnectivity(offline: entry.offline);

  /// The entry the kit is for.
  final ApplicationsPreviewEntry entry;

  /// The entry's phone connection; `goOffline` drops it.
  final PreviewConnectivity connectivity;

  final ApplicationsPreviewRepository _repository;

  // The catalogue the labels and the university rows read: the Apply
  // screens' samples, which hold the fields, levels, fees and universities
  // the sample applications name.
  final ApplyPreviewCatalogue _catalogue = ApplyPreviewCatalogue();

  late final GetConnectivityStatusUseCase _getConnectivity =
      GetConnectivityStatusUseCase(connectivity);

  /// The banner's connectivity cubit, which hears [connectivity].
  ConnectivityCubit connectivityCubit() => ConnectivityCubit(
    // No debounce: a timer pending when a test ends would fail it.
    watchConnectivity: WatchConnectivityUseCase(
      connectivity,
      debounce: Duration.zero,
    ),
  );

  /// The Applications tab's cubit; the page loads it itself.
  ApplicationsCubit applicationsCubit() => ApplicationsCubit(
    getApplications: GetApplicationsUseCase(_repository),
    watchChanges: WatchApplicationsChangesUseCase(_repository),
    getLabels: GetApplicationLabelsUseCase(_catalogue),
    getConnectivity: _getConnectivity,
  );

  /// One application's cubit; the route calls `load` on it.
  ApplicationDetailsCubit detailsCubit() => ApplicationDetailsCubit(
    getApplication: GetApplicationUseCase(_repository),
    getLabels: GetApplicationLabelsUseCase(_catalogue),
    getRows: GetUniversityRowsUseCase(_catalogue),
    getConnectivity: _getConnectivity,
  );

  /// Ends the entry's streams.
  Future<void> close() => connectivity.close();
}
