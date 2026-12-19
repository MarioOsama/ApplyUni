import 'package:flutter/widgets.dart';

/// Where a list row sits inside an `AppListCard`: set by the card, read by
/// `AppListRow`.
///
/// The export stacks rows in a white rounded card that clips them
/// (`overflow: hidden`). The card does not clip; each row adapts instead:
/// - it paints no background of its own, the card's white shows through,
///   so no row paints over its neighbour or the card's hairline border;
/// - the first row rounds its top corners and the last row its bottom
///   ones, to the card's inner radius, so the pressed overlay stays inside
///   the card. The row's focus ring is drawn inset, inside the row, and
///   follows those corners too.
///
/// Not clipping also leaves the outside focus ring of any other control
/// placed in the card whole.
///
/// A row without this scope is a standalone row: white, square corners.
class ListCardPosition extends InheritedWidget {
  /// Marks [child] as a row of a list card, the [first] and/or [last] one.
  const ListCardPosition({
    required this.first,
    required this.last,
    required super.child,
    super.key,
  });

  /// Whether the row is the card's first: its top corners follow the
  /// card's.
  final bool first;

  /// Whether the row is the card's last: its bottom corners follow the
  /// card's.
  final bool last;

  /// The position set by the nearest card, or null for a standalone row.
  static ListCardPosition? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ListCardPosition>();

  @override
  bool updateShouldNotify(ListCardPosition oldWidget) =>
      first != oldWidget.first || last != oldWidget.last;
}
