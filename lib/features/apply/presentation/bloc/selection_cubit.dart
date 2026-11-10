import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_programme_labels_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'selection_state.dart';

/// The selection bar (AP.5), U.7's "In your application" card and the
/// selection sheet (AP.6; spec 006 US2).
///
/// It starts from the selection as it is now, so the bar is there on the
/// first frame, then follows every change: a removal on the sheet updates
/// the bar and the card at once (US2 #2).
class SelectionCubit extends Cubit<SelectionState> {
  /// Creates the cubit and starts following the selection.
  SelectionCubit({
    required WatchSelectionUseCase watchSelection,
    required RemoveUniversityUseCase removeUniversity,
    required ClearSelectionUseCase clearSelection,
    required GetProgrammeLabelsUseCase getLabels,
  }) : _removeUniversity = removeUniversity,
       _clearSelection = clearSelection,
       _getLabels = getLabels,
       super(SelectionState(selection: watchSelection.current)) {
    _changes = watchSelection(const NoParams()).listen(_onSelection);
  }

  final RemoveUniversityUseCase _removeUniversity;
  final ClearSelectionUseCase _clearSelection;
  final GetProgrammeLabelsUseCase _getLabels;

  late final StreamSubscription<Selection?> _changes;

  bool _labelsLoaded = false;

  /// Reads the catalogue's level and field names for the sheet, once they
  /// have loaded; a failed read is tried again on the next call.
  Future<void> loadLabels() async {
    if (_labelsLoaded) return;
    final labels = await _getLabels();
    if (isClosed) return;
    _labelsLoaded = labels.levels.isNotEmpty && labels.fields.isNotEmpty;
    if (labels != state.labels) emit(state.copyWith(labels: labels));
  }

  /// Takes [universityId] out of the selection; the last one clears it.
  void remove(int universityId) => _removeUniversity(universityId);

  /// Clears the selection.
  void clear() => _clearSelection();

  void _onSelection(Selection? selection) {
    if (!isClosed) emit(state.copyWith(selection: selection));
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
