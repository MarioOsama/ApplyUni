import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show VoidCallback;

/// Something the heart wants the student told once (spec 006, F.7, F.8 and
/// the two notices), carried by a [HeartState].
///
/// An effect is compared by identity, like Review's removed notice: two of
/// the same kind in a row are two effects, so a second failure shows again.
/// The constructors are not `const` for that reason: constant instances
/// would be identical.
sealed class HeartEffect {
  HeartEffect();
}

/// The programme went into the list (F.7): "Saved to your programmes" with
/// "View".
final class HeartSaved extends HeartEffect {
  /// Creates the effect.
  HeartSaved();
}

/// A save or a removal failed and was undone (F.8).
final class HeartFailed extends HeartEffect {
  /// Creates the effect; [removing] picks the message, and [retry] repeats
  /// the same change.
  HeartFailed({required this.removing, required this.retry});

  /// Whether the failed change was a removal, not a save.
  final bool removing;

  /// Makes the same change again; the message's "Retry".
  final VoidCallback retry;
}

/// There was no connection: nothing was changed (FR-023).
final class HeartOffline extends HeartEffect {
  /// Creates the effect.
  HeartOffline();
}

/// The server no longer has the programme (400 "Program not found."): it
/// left the catalogue and nothing was saved.
final class HeartProgrammeGone extends HeartEffect {
  /// Creates the effect for the programme called [name].
  HeartProgrammeGone(this.name);

  /// The programme's name, as the catalogue sent it.
  final String name;
}

/// The heart of one programme on P.1 (spec 006, US7).
///
/// [enabled] is false until the Saved list has loaded and while a change
/// to this programme is in flight. A failed load leaves it enabled: the
/// next tap asks again.
class HeartState extends Equatable {
  /// Creates a state.
  const HeartState({this.saved = false, this.enabled = false, this.effect});

  /// Whether the programme is in the student's Saved list.
  final bool saved;

  /// Whether a tap does anything now.
  final bool enabled;

  /// The last effect, or null; listeners act on a change of it.
  final HeartEffect? effect;

  /// This state with [effect] set.
  HeartState withEffect(HeartEffect effect) =>
      HeartState(saved: saved, enabled: enabled, effect: effect);

  @override
  List<Object?> get props => [saved, enabled, effect];
}
