import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// Where a country row sits in its card, which decides its corners and
/// borders.
enum CountryRowPosition {
  /// The card's only row: every corner rounded.
  only,

  /// The top row: top corners rounded, no bottom border.
  first,

  /// A row between others: a divider above, no corners.
  middle,

  /// The bottom row: a divider above, bottom corners rounded.
  last;

  /// The position of row [index] of [count].
  static CountryRowPosition of(int index, int count) => count == 1
      ? only
      : index == 0
      ? first
      : index == count - 1
      ? last
      : middle;
}

/// A row of the country sheet (A.13): the name (15 / 700, one line), the
/// dialling code when there is one (Slate, left to right) and, when
/// [selected], a navy check.
///
/// The rows of one card are drawn one by one, so the list can build them
/// lazily: each draws its share of the card's Line border from
/// [position]. A tap picks the country; screen readers hear the name and
/// the code as one button, selected or not.
class CountryRow extends StatelessWidget {
  /// Creates a row for the country [name] with [dialCode].
  const CountryRow({
    required this.name,
    required this.position,
    required this.selected,
    required this.onTap,
    this.dialCode,
    super.key,
  });

  /// The country's name.
  final String name;

  /// The dialling code as shown, such as `+20`; null shows no code and no
  /// gap before the check.
  final String? dialCode;

  /// Where the row sits in its card.
  final CountryRowPosition position;

  /// Whether this is the current country.
  final bool selected;

  /// Picks the country.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    final radius = _radius();
    final side = BorderSide(color: AppColors.line, width: AppStrokes.hairline);
    final topRounded =
        position == CountryRowPosition.only ||
        position == CountryRowPosition.first;
    final bottomRounded =
        position == CountryRowPosition.only ||
        position == CountryRowPosition.last;

    final row = Container(
      constraints: BoxConstraints(minHeight: fieldMinHeight),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.rowPaddingX,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: radius,
        // A middle or last row's top border is the divider under the row
        // above; only a bottom row closes the card.
        border: Border(
          top: side,
          left: side,
          right: side,
          bottom: bottomRounded ? side : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: text.rowTitle.copyWith(color: colors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (dialCode case final code?) ...[
            SizedBox(width: AppSpacing.s12),
            Text(
              ltr(code),
              style: text.input.copyWith(color: colors.textSecondary),
            ),
          ],
          if (selected) ...[
            SizedBox(width: AppSpacing.s12),
            Container(
              width: AppSizes.trailingCheck,
              height: AppSizes.trailingCheck,
              decoration: const BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
              ),
              child: Icon(
                AppIcons.check,
                size: AppIconSizes.inlineTiny,
                color: AppColors.white,
              ),
            ),
          ],
        ],
      ),
    );

    return InteractiveSurface(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: topRounded ? AppRadii.card : Radius.zero,
          bottom: bottomRounded ? AppRadii.card : Radius.zero,
        ),
      ),
      onTap: onTap,
      selected: selected,
      insetFocusRing: true,
      child: row,
    );
  }

  BorderRadius _radius() => switch (position) {
    CountryRowPosition.only => AppRadii.cardBorder,
    CountryRowPosition.first => BorderRadius.vertical(top: AppRadii.card),
    CountryRowPosition.middle => BorderRadius.zero,
    CountryRowPosition.last => BorderRadius.vertical(bottom: AppRadii.card),
  };
}
