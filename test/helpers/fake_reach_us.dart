import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:apply_uni_app/features/settings/data/contact_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_contact_point_usecase.dart';
import 'package:get_it/get_it.dart';

import 'fake_url_launcher.dart';
import 'mocks.dart';

/// The countries of `AppContacts.standard`, with the names `ReachUs` shows.
const String reachUsCountriesJson = '''
[
  {"iso": "SA", "en": "Saudi Arabia", "ar": "المملكة العربية السعودية"},
  {"iso": "AE", "en": "United Arab Emirates", "ar": "الإمارات العربية المتحدة"},
  {"iso": "EG", "en": "Egypt", "ar": "مصر"},
  {"iso": "SD", "en": "Sudan", "ar": "السودان"},
  {"iso": "MY", "en": "Malaysia", "ar": "ماليزيا"}
]
''';

/// Registers what `ReachUs` (WhatsApp, Call us, Email us) reads from [sl]:
/// the real contact set, the real launcher use case over a fake `url_launcher`
/// platform, and the five countries' names. Returns the platform, so a test
/// can read what launched or make it fail.
///
/// Call it inside a test or `setUp` (it installs the platform with a
/// tear-down), and reset the locator in a tear-down.
FakeUrlLauncher registerFakeReachUs(
  GetIt sl, {
  Future<CountryCatalog> Function()? loadCountries,
}) {
  final platform = installFakeUrlLauncher();
  // A test that also registered the settings rows' fakes has the contacts.
  if (!sl.isRegistered<AppContacts>()) {
    sl.registerLazySingleton<AppContacts>(() => AppContacts.standard);
  }
  sl
    ..registerLazySingleton<OpenContactPointUseCase>(
      () => OpenContactPointUseCase(
        UrlContactLauncher(logger: MockAppLogger()),
      ),
    )
    ..registerLazySingleton<LoadCountriesUseCase>(
      () => LoadCountriesUseCase(
        loadCountries ??
            () async => CountryCatalog.fromJson(reachUsCountriesJson),
      ),
    );
  return platform;
}
