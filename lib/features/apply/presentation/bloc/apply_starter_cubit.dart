import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart'
    show StartOutcome;

/// Apply on a programme's details (AP.1; spec 006 FR-001): starts or
/// extends the selection, then lets the caller open the next screen.
///
/// Its state is whether an Apply is under way. While one is, another tap
/// does nothing: a quick double tap can't start twice or stack Pick
/// universities twice (spec Edge Cases, "Duplicate taps").
class ApplyStarterCubit extends Cubit<bool> {
  /// Creates the cubit.
  ApplyStarterCubit(this._startSelection) : super(false);

  final StartSelectionUseCase _startSelection;

  /// Applies to [programme], then runs [open] with what that did, and
  /// stays busy until [open]'s future ends. Ignored while busy.
  Future<void> apply(
    Programme programme,
    Future<void> Function(StartOutcome outcome) open,
  ) async {
    if (state) return;
    emit(true);
    try {
      await open(await _startSelection(programme));
    } finally {
      if (!isClosed) emit(false);
    }
  }
}
