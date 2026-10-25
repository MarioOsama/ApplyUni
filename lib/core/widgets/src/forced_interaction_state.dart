import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Forces interaction states on the controls below it. **Dev and test
/// only**: production screens never use it.
///
/// Pressed and focused only exist while a finger is down or a keyboard has
/// focus, so neither a golden, a widget test nor the gallery could show
/// them for review (research R13). Wrapping a control in this widget makes
/// `InteractiveSurface` (and the text field frame) draw those states
/// statically.
///
/// Only [WidgetState.pressed] and [WidgetState.focused] are honoured. A
/// disabled control (no `onTap`) ignores both, as it would ignore a real
/// press or focus; disable a control by leaving out its callback instead.
class ForcedInteractionState extends InheritedWidget {
  /// Forces [states] on every interactive control in [child].
  const ForcedInteractionState({
    required this.states,
    required super.child,
    super.key,
  });

  /// The states drawn as if they were real.
  final Set<WidgetState> states;

  /// The states forced on [context], or an empty set when nothing forces
  /// any, which is always the case in the shipped app.
  static Set<WidgetState> of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<ForcedInteractionState>()
            ?.states ??
        const <WidgetState>{};
  }

  @override
  bool updateShouldNotify(ForcedInteractionState oldWidget) =>
      !setEquals(states, oldWidget.states);
}
