import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Sheets" section: the bottom sheets 003 adds (A.13; the
/// sign-out confirmation, A.12, joins it with T056).
class SheetsSection extends StatelessWidget {
  /// Creates the section.
  const SheetsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Sheets';

  // A few rows in each language, enough to show the layout; the app passes
  // the full country list.
  static List<AppCountryItem<String>> _items(bool arabic) => [
    AppCountryItem(
      value: 'AF',
      name: arabic ? 'أفغانستان' : 'Afghanistan',
      dialCode: '+93',
    ),
    AppCountryItem(
      value: 'AL',
      name: arabic ? 'ألبانيا' : 'Albania',
      dialCode: '+355',
    ),
    AppCountryItem(
      value: 'EG',
      name: arabic ? 'مصر' : 'Egypt',
      dialCode: '+20',
    ),
    AppCountryItem(
      value: 'GS',
      name: arabic
          ? 'جورجيا الجنوبية وجزر ساندويتش الجنوبية'
          : 'South Georgia & South Sandwich Islands',
      dialCode: '+500',
    ),
    AppCountryItem(
      value: 'AE',
      name: arabic ? 'الإمارات العربية المتحدة' : 'United Arab Emirates',
      dialCode: '+971',
    ),
  ];

  // The preview's share of the screen: enough for the title, the search,
  // the selected row and a few countries.
  static const double _previewHeightFactor = 0.6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final items = _items(arabic);
    final sheet = AppCountryCodeSheet<String>(
      title: l10n.countrySheetTitle,
      searchHint: l10n.countrySheetSearchHint,
      selectedLabel: l10n.countrySheetSelected,
      allLabel: l10n.countrySheetAll,
      noResultsTitle: l10n.countrySheetNoResultsTitle,
      noResultsBody: l10n.countrySheetNoResults,
      items: items,
      selected: 'EG',
      search: (query) => _search(items, query),
    );
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          // A still: the sheet's list would catch the gallery's drags, and
          // its close button would pop the gallery. The button below opens
          // the real one.
          label: 'AppCountryCodeSheet, Egypt selected (preview)',
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * _previewHeightFactor,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
                  child: ColoredBox(color: AppColors.white, child: sheet),
                ),
              ),
            ),
          ),
        ),
        GallerySpecimen(
          label: 'AppCountryCodeSheet, as a modal (search and pick work)',
          child: AppButton.outline(
            label: 'Open the country code sheet',
            onPressed: () => showAppCountryCodeSheet<String>(
              context,
              title: sheet.title,
              searchHint: sheet.searchHint,
              selectedLabel: sheet.selectedLabel,
              allLabel: sheet.allLabel,
              noResultsTitle: sheet.noResultsTitle,
              noResultsBody: sheet.noResultsBody,
              items: items,
              selected: 'EG',
              search: sheet.search,
            ),
          ),
        ),
      ],
    );
  }

  static List<AppCountryItem<String>> _search(
    List<AppCountryItem<String>> items,
    String query,
  ) => [
    for (final item in items)
      if (item.name.toLowerCase().contains(query.toLowerCase()) ||
          item.dialCode.contains(query))
        item,
  ];
}
