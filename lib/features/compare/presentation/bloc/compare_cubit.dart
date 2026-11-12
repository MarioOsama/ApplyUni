import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_explore_overview_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/get_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_effect.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'compare_effect.dart';
export 'compare_state.dart';

/// The Compare page (C.1 – C.3, C.6; spec 006 US8, research R10, R15).
///
/// The programmes the student compares come from the shared comparison, so
/// the page shows them on its first frame, offline too (spec Edge Cases),
/// and follows every change to it. [refresh] then looks each one up in the
/// catalogue again, in the background:
///
/// - found: the fresher programme (and logo) replaces the stored one;
/// - confirmed gone (`ProgrammeNotFound`): the programme leaves the
///   comparison with the [CompareLeftCatalogue] notice (FR-034);
/// - any failure (network, timeout, server): the stored programme stays,
///   and nothing is said. The student can still compare what they have.
class CompareCubit extends Cubit<CompareState> {
  /// Creates the cubit; call [refresh] once it is on screen.
  CompareCubit({
    required WatchComparisonUseCase watchComparison,
    required RemoveFromComparisonUseCase removeFromComparison,
    required UpdateComparedProgrammeUseCase updateComparedProgramme,
    required GetProgrammeUseCase getProgramme,
    required GetExploreOverviewUseCase getOverview,
  }) : _watchComparison = watchComparison,
       _removeFromComparison = removeFromComparison,
       _updateComparedProgramme = updateComparedProgramme,
       _getProgramme = getProgramme,
       _getOverview = getOverview,
       super(CompareState(entries: watchComparison.current.entries)) {
    _subscription = watchComparison(const NoParams()).listen(_onChanged);
  }

  final WatchComparisonUseCase _watchComparison;
  final RemoveFromComparisonUseCase _removeFromComparison;
  final UpdateComparedProgrammeUseCase _updateComparedProgramme;
  final GetProgrammeUseCase _getProgramme;
  final GetExploreOverviewUseCase _getOverview;
  late final StreamSubscription<Comparison> _subscription;

  // The refresh that is running, so a second call joins it.
  Future<void>? _refreshing;
  bool _levelsAsked = false;

  void _onChanged(Comparison comparison) {
    if (isClosed) return;
    // Any state but a message's own carries no message: each is shown once.
    emit(state.copyWith(entries: comparison.entries, effect: null));
  }

  /// Turns "Only show differences" on or off (C.2).
  void setOnlyDifferences({required bool value}) {
    if (value == state.onlyDifferences) return;
    emit(state.copyWith(onlyDifferences: value, effect: null));
  }

  /// Takes the programme [programmeId] out of the comparison: a column's
  /// remove button. No message: the column leaving is the feedback.
  Future<void> remove(int programmeId) async {
    await _removeFromComparison(programmeId);
  }

  /// Looks the compared programmes up again and the levels that name them,
  /// once (a second call while one runs joins it). The returned future
  /// ends when both are done.
  Future<void> refresh() => _refreshing ??= _refresh().whenComplete(
    () => _refreshing = null,
  );

  Future<void> _refresh() async {
    final levels = _loadLevels();
    final entries = List.of(_watchComparison.current.entries);
    // Every lookup at once: three programmes, one wait.
    final lookups = await Future.wait([
      for (final entry in entries)
        _getProgramme(ProgrammeParams(programmeId: entry.id, refresh: true)),
    ]);
    if (isClosed) return;
    for (var i = 0; i < entries.length; i++) {
      await _apply(entries[i], lookups[i]);
      if (isClosed) return;
    }
    await levels;
  }

  Future<void> _apply(
    ComparedProgramme entry,
    Either<Failure, ProgrammeLookup> lookup,
  ) async {
    // A failure of any kind keeps the stored programme (offline included).
    if (lookup case Right(value: final found)) {
      switch (found) {
        case ProgrammeFound(:final programme, :final university):
          await _updateComparedProgramme(
            ComparedProgramme(
              programme: programme,
              // The list may not carry the university any more; its logo
              // is still the best the page has.
              logoUrl: university == null ? entry.logoUrl : university.logoUrl,
            ),
          );
        case ProgrammeNotFound():
          // The student may have removed it while the lookup ran: then
          // there is nothing to remove or to tell.
          if (!_watchComparison.current.contains(entry.id)) return;
          await _removeFromComparison(entry.id);
          if (!isClosed) {
            emit(
              state.copyWith(
                effect: CompareLeftCatalogue(entry.programme.name),
              ),
            );
          }
      }
    }
  }

  // The levels come from the catalogue's overview, which the repository
  // caches for the session, so Explore and P.1 have usually loaded it. A
  // failure leaves the English names, with no message.
  Future<void> _loadLevels() async {
    if (_levelsAsked || state.levels.isNotEmpty) return;
    _levelsAsked = true;
    final overview = await _getOverview(const RefreshParams());
    if (isClosed) return;
    if (overview case Right(:final value)) {
      emit(state.copyWith(levels: value.levels, effect: null));
    } else {
      // Asked again by the next refresh.
      _levelsAsked = false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
