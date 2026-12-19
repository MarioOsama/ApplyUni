import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'application_details_state.dart';

/// One application's page (MA.2, MA.7; spec 007 US2, research R3 and R4).
///
/// [load] reads the application, then shows it at once; its field and level
/// (labels) and its universities' names and fees (rows) arrive after, from
/// the catalogue, each merged into the state as it lands, in either order.
/// An id that is not a plain number never reaches the server: it reads as
/// not found, as a missing one does.
class ApplicationDetailsCubit extends Cubit<ApplicationDetailsState> {
  /// Creates the cubit. Call [load] with the path's id.
  ApplicationDetailsCubit({
    required GetApplicationUseCase getApplication,
    required GetApplicationLabelsUseCase getLabels,
    required GetUniversityRowsUseCase getRows,
    required GetConnectivityStatusUseCase getConnectivity,
  }) : _getApplication = getApplication,
       _getLabels = getLabels,
       _getRows = getRows,
       _getConnectivity = getConnectivity,
       super(const ApplicationDetailsState.loading());

  /// What an id looks like: 1 to 9 digits, so it always fits an int and a
  /// sign, a dot or a letter never reaches the server.
  static final RegExp _validId = RegExp(r'^[0-9]{1,9}$');

  final GetApplicationUseCase _getApplication;
  final GetApplicationLabelsUseCase _getLabels;
  final GetUniversityRowsUseCase _getRows;
  final GetConnectivityStatusUseCase _getConnectivity;

  String? _rawId;

  // Each load, retry and close takes a new number; an answer for an older
  // one is dropped, so a slow first read can't overwrite a newer one.
  int _generation = 0;

  /// Reads the application whose id is [rawId], the path's text, through
  /// the loading state.
  ///
  /// An id that is null, empty or not 1 to 9 digits is not found, with no
  /// request.
  Future<void> load(String? rawId) async {
    _rawId = rawId;
    final generation = ++_generation;
    if (rawId == null || !_validId.hasMatch(rawId)) {
      emit(const ApplicationDetailsState.notFound());
      return;
    }
    emit(const ApplicationDetailsState.loading());
    if (await _isOffline()) {
      if (_isCurrent(generation)) emit(const ApplicationDetailsState.offline());
      return;
    }
    final result = await _getApplication(
      GetApplicationParams(int.parse(rawId)),
    );
    if (!_isCurrent(generation)) return;
    switch (result) {
      case Right(value: ApplicationFound(:final details)):
        emit(ApplicationDetailsState.loaded(details: details));
        _fetchLabels(generation, details);
        _fetchRows(generation, details);
      case Right(value: ApplicationNotFound()):
        emit(const ApplicationDetailsState.notFound());
      // The session handler signs the student out; no error state, as on
      // the list.
      case Left(value: UnauthorizedFailure()):
        break;
      // Only a lost connection reads as offline; a timeout is an error with
      // Try again, as on the list.
      case Left(value: NetworkFailure()):
        emit(const ApplicationDetailsState.offline());
      case Left(value: final failure):
        emit(ApplicationDetailsState.failure(failure));
    }
  }

  /// Try again (the error and offline states): reads the last id again,
  /// through the loading state.
  Future<void> retry() => load(_rawId);

  void _fetchLabels(int generation, ApplicationDetails details) {
    final summary = details.summary;
    unawaited(
      _getLabels(
            GetApplicationLabelsParams(
              departmentId: summary.departmentId,
              programmeId: summary.firstProgrammeId,
            ),
          )
          .then((result) {
            if (!_isCurrent(generation)) return;
            _merge(labels: result.getOrElse((_) => ApplicationLabels.none));
          })
          // The use case never fails; this keeps a surprise from becoming an
          // unhandled error. The page just shows no label.
          .onError<Object>((_, _) {}),
    );
  }

  void _fetchRows(int generation, ApplicationDetails details) {
    final universities = details.summary.universities;
    if (universities.isEmpty) {
      // Nothing to ask the catalogue: the empty list says the rows have
      // arrived.
      _merge(rows: const <UniversityRowInfo>[]);
      return;
    }
    unawaited(
      _getRows(GetUniversityRowsParams(universities))
          .then((result) {
            if (!_isCurrent(generation)) return;
            // A failed lookup leaves the rows as the application names them:
            // no chevron, the item's own name.
            final rows = result.toNullable();
            if (rows != null) _merge(rows: rows);
          })
          .onError<Object>((_, _) {}),
    );
  }

  // Adds what arrived to the loaded page, keeping what is already there.
  void _merge({ApplicationLabels? labels, List<UniversityRowInfo>? rows}) {
    if (state case final ApplicationDetailsLoaded loaded) {
      emit(
        loaded.copyWith(
          labels: labels ?? loaded.labels,
          rows: rows ?? loaded.rows,
        ),
      );
    }
  }

  Future<bool> _isOffline() async {
    final status = await _getConnectivity(const NoParams());
    return status.getOrElse((_) => ConnectivityStatus.online) ==
        ConnectivityStatus.offline;
  }

  bool _isCurrent(int generation) => !isClosed && generation == _generation;

  @override
  Future<void> close() {
    // Invalidates every pending answer.
    _generation++;
    return super.close();
  }
}
