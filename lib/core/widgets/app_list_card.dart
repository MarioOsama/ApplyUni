import 'package:apply_uni_app/core/widgets/app_card.dart';
import 'package:apply_uni_app/core/widgets/app_list_card_row.dart';
import 'package:apply_uni_app/core/widgets/src/list_card_position.dart';
import 'package:flutter/widgets.dart';

/// List rows stacked in a card, separated by Line hairlines (C:Components
/// §3, data-model §7).
///
/// An [AppCard] with no padding. Every row after the first gets its top
/// divider here, so callers pass plain rows; the first never has one, since
/// the card's own border is already there. The rows take the card's
/// corners at the ends and leave the white to the card, so the card needs
/// no clipping (see `ListCardPosition`).
class AppListCard extends StatelessWidget {
  /// Creates a card holding [rows], top to bottom.
  const AppListCard({required this.rows, super.key});

  /// The rows, in order: `AppListRow`s and `AppCheckboxRow`s. Their
  /// `divider` is set by the card.
  final List<AppListCardRow> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsetsDirectional.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++)
            ListCardPosition(
              first: i == 0,
              last: i == rows.length - 1,
              child: rows[i].copyWith(divider: i > 0),
            ),
        ],
      ),
    );
  }
}
