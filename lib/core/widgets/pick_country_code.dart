import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/widgets/app_country_code_sheet.dart';
import 'package:flutter/widgets.dart';

/// Opens the country code sheet (A.13) over [catalog], in the app's
/// language, with [selected] first, and returns the picked country or null.
///
/// Shared by Create account (spec 003) and the application form (spec 006,
/// AP.7); moved here from auth so both features can use it.
Future<CountryOption?> pickCountryCode(
  BuildContext context, {
  required CountryCatalog catalog,
  required CountryOption selected,
}) async {
  final locale = Localizations.localeOf(context);
  final l10n = context.l10n;
  AppCountryItem<String> item(CountryOption country) => AppCountryItem(
    value: country.iso,
    name: country.name(locale),
    dialCode: country.dialCodeLabel,
  );
  final iso = await showAppCountryCodeSheet<String>(
    context,
    title: l10n.countrySheetTitle,
    searchHint: l10n.countrySheetSearchHint,
    selectedLabel: l10n.countrySheetSelected,
    allLabel: l10n.countrySheetAll,
    noResultsTitle: l10n.countrySheetNoResultsTitle,
    noResultsBody: l10n.countrySheetNoResults,
    items: [for (final country in catalog.all(locale)) item(country)],
    selected: selected.iso,
    search: (query) => [
      for (final country in catalog.search(query, locale)) item(country),
    ],
  );
  return iso == null ? null : catalog.byIso(iso);
}
