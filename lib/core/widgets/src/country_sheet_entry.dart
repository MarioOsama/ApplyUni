import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/src/country_row.dart';
import 'package:flutter/widgets.dart';

/// One line of the country sheet's list: a heading or a country row, so
/// the whole list can be built lazily from one array.
sealed class CountrySheetEntry<I> {
  const CountrySheetEntry();

  /// A section heading, such as "Selected".
  const factory CountrySheetEntry.heading(String label) =
      CountrySheetHeading<I>;

  /// A country row at [position] in its card.
  const factory CountrySheetEntry.row(I item, CountryRowPosition position) =
      CountrySheetRow<I>;
}

/// [CountrySheetEntry.heading].
final class CountrySheetHeading<I> extends CountrySheetEntry<I> {
  /// See [CountrySheetEntry.heading].
  const CountrySheetHeading(this.label);

  /// The heading's text.
  final String label;
}

/// [CountrySheetEntry.row].
final class CountrySheetRow<I> extends CountrySheetEntry<I> {
  /// See [CountrySheetEntry.row].
  const CountrySheetRow(this.item, this.position);

  /// The country.
  final I item;

  /// Where the row sits in its card.
  final CountryRowPosition position;
}

/// A section heading of the country sheet (A.13): 13 / 600 Slate Dark,
/// inset 4 from the cards.
class CountrySheetHeadingView extends StatelessWidget {
  /// Creates the heading showing [label].
  const CountrySheetHeadingView(this.label, {super.key});

  /// The heading's text.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.s14,
        bottom: AppSpacing.s6,
        start: AppSpacing.s4,
        end: AppSpacing.s4,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          // The export's 13 / 600 Slate, which passes AA on the white
          // sheet (Slate only falls short on Ghost and Blush).
          style: context.appText.caption.copyWith(
            fontWeight: AppFontWeights.semiBold,
            color: context.appColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
