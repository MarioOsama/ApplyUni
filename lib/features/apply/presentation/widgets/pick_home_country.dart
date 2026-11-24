import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the country sheet of the application form's Country field (AP.7)
/// and returns the picked country, or null when it is closed without a pick.
///
/// The sheet is names only, with the server's countries in the shown
/// language. It follows [cubit] while it is open: the list that arrives
/// after the sheet opened, and Try again, update it in place.
Future<CountryOption?> pickHomeCountry(
  BuildContext context, {
  required ApplyFormCubit cubit,
}) async {
  final iso = await showAppCountrySheetBuilt<String>(
    context,
    // The sheet's route sits above the page's providers.
    builder: (_) => BlocProvider<ApplyFormCubit>.value(
      value: cubit,
      child: BlocBuilder<ApplyFormCubit, ApplyFormState>(
        builder: (context, state) {
          final l10n = context.l10n;
          final locale = Localizations.localeOf(context);
          AppCountryItem<String> item(CountryOption country) =>
              AppCountryItem(value: country.iso, name: country.name(locale));
          return AppCountryCodeSheet<String>(
            title: l10n.applyCountrySheetTitle,
            searchHint: l10n.applyCountrySearchHint,
            selectedLabel: l10n.countrySheetSelected,
            allLabel: l10n.countrySheetAll,
            noResultsTitle: l10n.countrySheetNoResultsTitle,
            noResultsBody: l10n.countrySheetNoResults,
            items: [for (final c in state.countryOptions(locale)) item(c)],
            selected: state.homeCountry?.iso,
            search: (query) => [
              for (final c in state.searchCountryOptions(query, locale))
                item(c),
            ],
            status: switch (state.countriesStatus) {
              ApplyCountriesStatus.loading =>
                const AppCountrySheetStatus.loading(),
              ApplyCountriesStatus.loaded =>
                const AppCountrySheetStatus.ready(),
              ApplyCountriesStatus.failed => AppCountrySheetStatus.error(
                title: l10n.applyCountriesLoadError,
                body: l10n.errorUnknown,
                retryLabel: l10n.catalogueTryAgain,
                onRetry: () => cubit.reloadCountries().ignore(),
              ),
              ApplyCountriesStatus.offline => AppCountrySheetStatus.offline(
                title: l10n.offlineBanner,
                body: l10n.errorNetwork,
                retryLabel: l10n.catalogueTryAgain,
                onRetry: () => cubit.reloadCountries().ignore(),
              ),
            },
          );
        },
      ),
    ),
  );
  return iso == null ? null : cubit.state.catalog?.byIso(iso);
}
