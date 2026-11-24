import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'selection_state.freezed.dart';

/// The selection as the bar, U.7's card and the sheet show it (AP.5, AP.6;
/// spec 006 US2).
@freezed
abstract class SelectionState with _$SelectionState {
  /// Creates a [SelectionState].
  ///
  /// [selection] is null when there is none: no bar, no card. [labels]
  /// name the programme's field and level on the sheet; until they load,
  /// the programme's own names show.
  const factory SelectionState({
    Selection? selection,
    @Default(ProgrammeLabels.none) ProgrammeLabels labels,
  }) = _SelectionState;

  const SelectionState._();

  /// Whether [universityId] is in the selection (U.7's card).
  bool contains(int universityId) => selection?.contains(universityId) ?? false;
}
