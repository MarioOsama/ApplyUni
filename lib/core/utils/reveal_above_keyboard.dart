import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Scrolls a form so its submit button and its focused field are both in
/// view above the keyboard (spec 003 FR-035).
///
/// [action] is the submit button, below the field. [field] is the whole
/// focused field, label included, and [input] only its text input. The
/// button and the input always stay in view, and the label too when there
/// is room for all three. A small phone at a large text scale may not have
/// it, and then the label can be partly hidden. If even the input and the
/// button don't fit together, the input wins.
///
/// Call it after layout, for example from a post-frame callback. It does
/// nothing when a context is no longer laid out or not in a scroll view.
void revealAboveKeyboard({
  required BuildContext action,
  required BuildContext field,
  required BuildContext input,
}) {
  final position = Scrollable.maybeOf(action)?.position;
  final showsAction = _offsetToReveal(action, alignment: 1);
  final fieldTop = _offsetToReveal(field, alignment: 0);
  final inputTop = _offsetToReveal(input, alignment: 0);
  if (position == null ||
      showsAction == null ||
      fieldTop == null ||
      inputTop == null) {
    return;
  }

  // An offset from showsAction to a top keeps the button and that part of
  // the field in view; move as little as possible from where the student
  // is.
  final current = position.pixels;
  final target = switch (showsAction) {
    _ when showsAction <= fieldTop => current.clamp(showsAction, fieldTop),
    _ when showsAction <= inputTop => current.clamp(showsAction, inputTop),
    _ => inputTop,
  };
  final clamped = target.clamp(
    position.minScrollExtent,
    position.maxScrollExtent,
  );
  if (clamped != current) position.jumpTo(clamped);
}

/// The scroll offset that puts [context]'s leading edge (alignment 0) or
/// trailing edge (alignment 1) at the same edge of its viewport.
double? _offsetToReveal(BuildContext context, {required double alignment}) {
  final object = context.findRenderObject();
  if (object == null || !object.attached) return null;
  final viewport = RenderAbstractViewport.maybeOf(object);
  return viewport?.getOffsetToReveal(object, alignment).offset;
}
