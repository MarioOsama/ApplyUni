import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/switch_preview.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/preview_switch_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/switch_programme_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart'
    show StartOutcome;

/// Apply on a programme's details (AP.1; spec 006 FR-001): starts or
/// extends the selection, then lets the caller open the next screen. With
/// another programme selected, it previews and makes the switch AP.2 asks
/// about (US3, FR-008).
///
/// Its state is whether an Apply is under way. While one is, another tap
/// does nothing: a quick double tap can't start twice, stack Pick
/// universities twice or open AP.2 twice (spec Edge Cases, "Duplicate
/// taps").
class ApplyStarterCubit extends Cubit<bool> {
  /// Creates the cubit.
  ApplyStarterCubit({
    required StartSelectionUseCase startSelection,
    required PreviewSwitchUseCase previewSwitch,
    required SwitchProgrammeUseCase switchProgramme,
    required WatchSelectionUseCase watchSelection,
  }) : _startSelection = startSelection,
       _previewSwitch = previewSwitch,
       _switchProgramme = switchProgramme,
       _watchSelection = watchSelection,
       super(false);

  final StartSelectionUseCase _startSelection;
  final PreviewSwitchUseCase _previewSwitch;
  final SwitchProgrammeUseCase _switchProgramme;
  final WatchSelectionUseCase _watchSelection;

  /// The selection now, or null: what AP.2 switches from.
  Selection? get selection => _watchSelection.current;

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

  /// What switching to [programme] would do; Right(null) when there is
  /// nothing to switch from any more. Changes nothing.
  Future<Either<Failure, SwitchPreview?>> previewSwitch(Programme programme) =>
      _previewSwitch(programme);

  /// Switches as [preview] says; returns how many universities went.
  int switchProgramme(SwitchPreview preview) => _switchProgramme(preview);
}
