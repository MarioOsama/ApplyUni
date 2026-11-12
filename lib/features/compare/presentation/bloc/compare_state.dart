import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/compare/domain/entities/compared_programme.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_effect.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'compare_state.freezed.dart';

/// The Compare page (C.1 – C.3, C.6; spec 006 US8).
///
/// It holds only public catalogue data, so its `toString` needs no
/// redaction.
@freezed
abstract class CompareState with _$CompareState {
  /// Creates a state.
  ///
  /// [entries] are the compared programmes, in the order added (0 to 3).
  /// [onlyDifferences] is whether "Only show differences" is on (C.2).
  /// [levels] are the catalogue's levels, which name the Level row in the
  /// app's language; empty until they load, or when they could not (the
  /// programmes' English names show then, as on P.1). [effect] is the last
  /// message to show once, or null; effects have no value equality, so two
  /// messages of one kind are two different states.
  const factory CompareState({
    @Default(<ComparedProgramme>[]) List<ComparedProgramme> entries,
    @Default(false) bool onlyDifferences,
    @Default(<Level>[]) List<Level> levels,
    CompareEffect? effect,
  }) = _CompareState;

  const CompareState._();

  /// Whether there are too few programmes to compare: C.6 shows.
  bool get needsMore => entries.length < 2;
}
