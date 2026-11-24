import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'compare_button_state.dart';

/// The compare button on P.1 (spec 006 US8, FR-025, C.4 and C.5).
///
/// It follows the shared comparison, which lives in memory for the life of
/// the app: a tap adds the programme or takes it out, and the answer is an
/// effect for the button to show. Nothing here asks for an account or
/// touches the server, so it works the same for a guest.
///
/// There is no in-flight guard: the store changes synchronously and the use
/// cases only wrap it, so a second tap can only run after the first has
/// finished.
///
/// Every effect goes through the state, compared by identity (see
/// [CompareButtonEffect]). Nothing is emitted once the cubit is closed.
class CompareButtonCubit extends Cubit<CompareButtonState> {
  /// Creates the cubit and starts following the comparison.
  CompareButtonCubit({
    required AddToComparisonUseCase addToComparison,
    required RemoveFromComparisonUseCase removeFromComparison,
    required WatchComparisonUseCase watchComparison,
  }) : _addToComparison = addToComparison,
       _removeFromComparison = removeFromComparison,
       _watchComparison = watchComparison,
       super(CompareButtonState(ids: _idsOf(watchComparison.current))) {
    _changes = watchComparison(const NoParams()).listen(_onChanged);
  }

  final AddToComparisonUseCase _addToComparison;
  final RemoveFromComparisonUseCase _removeFromComparison;
  final WatchComparisonUseCase _watchComparison;

  late final StreamSubscription<Comparison> _changes;

  /// A tap on the button: takes [programme] out of the comparison if it is
  /// in, else adds it. At three nothing changes and C.5 is shown.
  ///
  /// [programme] is taken now because the stored entry is built from it.
  Future<void> toggle(Programme programme) async {
    if (_watchComparison.current.contains(programme.id)) {
      await _remove(programme.id);
    } else {
      await _add(programme);
    }
  }

  Future<void> _add(Programme programme) async {
    final result = await _addToComparison(programme);
    if (isClosed) return;
    result.fold((_) {}, (outcome) {
      switch (outcome) {
        case AddToComparisonResult.added:
          _announce(CompareAdded(_watchComparison.current.length));
        case AddToComparisonResult.full:
          _announce(CompareFull());
        // In already (another tap got there first): nothing to say.
        case AddToComparisonResult.alreadyIn:
          break;
      }
    });
  }

  Future<void> _remove(int programmeId) async {
    final result = await _removeFromComparison(programmeId);
    if (isClosed) return;
    result.fold((_) {}, (_) => _announce(CompareRemoved()));
  }

  // The state from the comparison as it is now, so the button changes with
  // the message rather than a frame after it.
  void _announce(CompareButtonEffect effect) => emit(
    CompareButtonState(
      ids: _idsOf(_watchComparison.current),
      effect: effect,
    ),
  );

  void _onChanged(Comparison comparison) {
    if (isClosed) return;
    emit(CompareButtonState(ids: _idsOf(comparison), effect: state.effect));
  }

  static List<int> _idsOf(Comparison comparison) => [
    for (final entry in comparison.entries) entry.id,
  ];

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
