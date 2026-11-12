import 'package:freezed_annotation/freezed_annotation.dart';

part 'compare_button_state.freezed.dart';

/// Something the compare button wants the student told once (spec 006, C.4
/// and C.5, and the removal note), carried by a [CompareButtonState].
///
/// An effect is compared by identity, like the heart's: two of the same
/// kind in a row are two effects, so adding, removing and adding again
/// shows C.4 twice. The constructors are not `const` for that reason:
/// constant instances would be identical.
sealed class CompareButtonEffect {
  CompareButtonEffect();
}

/// The programme went into the comparison (C.4): "Added to compare · {n} of
/// 3" with "View".
final class CompareAdded extends CompareButtonEffect {
  /// Creates the effect; [count] is how many programmes are in now.
  CompareAdded(this.count);

  /// How many programmes the comparison holds, this one included.
  final int count;
}

/// Three programmes are in already (C.5): nothing was added.
final class CompareFull extends CompareButtonEffect {
  /// Creates the effect.
  CompareFull();
}

/// The programme left the comparison: "Removed from compare".
final class CompareRemoved extends CompareButtonEffect {
  /// Creates the effect.
  CompareRemoved();
}

/// What P.1's compare button follows (spec 006, US8): which programmes are
/// in the comparison.
@freezed
abstract class CompareButtonState with _$CompareButtonState {
  /// Creates a state of the programmes [ids] with an optional [effect].
  ///
  /// [ids] are the ids of the programmes in the comparison, in the order
  /// added. [effect] is the last effect, or null; listeners act on a change
  /// of it. Effects have no value equality, so a state compares equal only
  /// to one holding the same effect instance.
  const factory CompareButtonState({
    @Default(<int>[]) List<int> ids,
    CompareButtonEffect? effect,
  }) = _CompareButtonState;

  const CompareButtonState._();

  /// How many programmes are in the comparison.
  int get count => ids.length;

  /// Whether the programme [programmeId] is in the comparison.
  bool contains(int programmeId) => ids.contains(programmeId);

  /// This state with [effect] set.
  CompareButtonState withEffect(CompareButtonEffect effect) =>
      CompareButtonState(ids: ids, effect: effect);
}
