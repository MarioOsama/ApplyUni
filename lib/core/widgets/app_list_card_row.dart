import 'package:flutter/widgets.dart';

/// A row an `AppListCard` can stack: it takes the card's top divider.
///
/// `AppListRow` and `AppCheckboxRow` (spec 006) implement it, so both sit
/// in the same card with the same hairlines and corners.
abstract interface class AppListCardRow implements Widget {
  /// A copy of this row with [divider] replaced: how the card adds the
  /// hairline above every row after the first.
  AppListCardRow copyWith({bool? divider});
}
