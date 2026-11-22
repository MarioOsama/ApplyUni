import 'dart:async';
import 'dart:ui';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_apply_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/country_choices.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

// The Country field of the application form (spec 006 FR-012a, T106).

ApplicantPrefill _prefillOf(String iso, [String digits = '1012345678']) =>
    ApplicantPrefill(
      ownerUserId: 'user-1',
      fullName: 'Layla Hassan',
      countryIso: iso,
      phoneDigits: digits,
    );

const _egypt = CountryOption(
  iso: 'EG',
  dialCode: '20',
  nameEn: 'Egypt',
  nameAr: 'مصر',
);
const _jordan = CountryOption(
  iso: 'JO',
  dialCode: '962',
  nameEn: 'Jordan',
  nameAr: 'الأردن',
);
const _canada = CountryOption(
  iso: 'CA',
  dialCode: '1',
  nameEn: 'Canada',
  nameAr: 'كندا',
);

final CountryCatalog _catalog = CountryCatalog(const [
  _egypt,
  _jordan,
  _canada,
  CountryOption(iso: 'RS', dialCode: '381', nameEn: 'Serbia', nameAr: 'صربيا'),
]);

// The server lists three of the four: Serbia is missing (research R17).
const List<ApplyCountry> _server = [
  ApplyCountry(code: 'EG', serverName: 'EGYPT'),
  ApplyCountry(code: 'JO', serverName: 'JORDAN'),
  ApplyCountry(code: 'CA', serverName: 'CANADA'),
];

void main() {
  late SelectionRepositoryImpl repository;
  late MockLoadCountriesUseCase loadCountries;
  late FakeApplyCountriesRepository countries;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    repository = SelectionRepositoryImpl(SelectionStore())
      ..start(ApplySamples.selection([1, 2, 3]));
    loadCountries = MockLoadCountriesUseCase();
    when(() => loadCountries(any())).thenAnswer((_) async => Right(_catalog));
    countries = FakeApplyCountriesRepository(const Right(_server));
  });

  ApplyFormCubit build(ApplicantPrefill prefill) {
    final cubit = ApplyFormCubit(
      prefill: prefill,
      watchSelection: WatchSelectionUseCase(repository),
      getDraft: GetApplicationDraftUseCase(repository),
      saveDraft: SaveApplicationDraftUseCase(repository),
      loadCountries: loadCountries,
      getApplyCountries: GetApplyCountriesUseCase(countries),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group('the effective country', () {
    test("starts on the phone's country, named at once, with no wait for "
        'the server', () async {
      countries.hold = Completer<void>();
      final cubit = build(_prefillOf('EG'));
      final init = cubit.init();
      await pumpEventQueue();

      expect(cubit.state.countriesStatus, ApplyCountriesStatus.loading);
      expect(cubit.state.effectiveCountryIso, 'EG');
      expect(cubit.state.homeCountry?.nameEn, 'Egypt');
      expect(cubit.state.homeCountryIso, isNull);

      countries.hold?.complete();
      await init;
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.loaded);
      expect(cubit.state.homeCountry?.nameEn, 'Egypt');
    });

    test('follows the phone until picked, and not after', () async {
      final cubit = build(_prefillOf('EG'));
      await cubit.init();

      cubit.selectCountry(_jordan);
      expect(cubit.state.effectiveCountryIso, 'JO');
      expect(cubit.state.homeCountryIso, isNull);
      expect(repository.draft?.homeCountryIso, isNull);

      cubit.homeCountrySelected(_canada);
      expect(cubit.state.effectiveCountryIso, 'CA');
      expect(cubit.state.homeCountryIso, 'CA');
      expect(repository.draft?.homeCountryIso, 'CA');

      cubit.selectCountry(_egypt);
      expect(cubit.state.country, _egypt);
      expect(cubit.state.effectiveCountryIso, 'CA');
      expect(repository.draft?.homeCountryIso, 'CA');
      expect(repository.draft?.countryIso, 'EG');
    });

    test('picking the same country again changes nothing', () async {
      final cubit = build(_prefillOf('EG'));
      await cubit.init();
      cubit.homeCountrySelected(_canada);
      final emitted = <ApplyFormState>[];
      final sub = cubit.stream.listen(emitted.add);
      cubit.homeCountrySelected(_canada);
      await pumpEventQueue();
      await sub.cancel();
      expect(emitted, isEmpty);
    });
  });

  group("a phone country the server doesn't list (RS)", () {
    test('the field starts empty, and Review is blocked by the country '
        'alone once shown', () async {
      final cubit = build(_prefillOf('RS', '601234567'));
      await cubit.init();

      expect(cubit.state.effectiveCountryIso, 'RS');
      expect(cubit.state.homeCountry, isNull);
      expect(cubit.state.countryProblem, CountryProblem.notListed);
      expect(cubit.state.countryError, isNull);
      expect(cubit.state.isFormValid, isFalse);

      expect(cubit.submit(), isFalse);
      expect(cubit.state.countryError, CountryProblem.notListed);
      expect(cubit.state.fieldsToFix, [ApplyField.country]);
      expect(cubit.state.onlyPhoneMissing, isFalse);
    });

    test('picking a listed country clears the problem', () async {
      final cubit = build(_prefillOf('RS', '601234567'));
      await cubit.init();
      cubit
        ..submit()
        ..homeCountrySelected(_egypt);
      expect(cubit.state.homeCountry?.nameEn, 'Egypt');
      expect(cubit.state.countryError, isNull);
      expect(cubit.submit(), isTrue);
    });
  });

  group('a list that is not usable never holds the send back', () {
    test('a failed list accepts the phone’s country', () async {
      countries.result = const Left(Failure.server(statusCode: 500));
      final cubit = build(_prefillOf('RS', '601234567'));
      await cubit.init();
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.failed);
      expect(cubit.state.countryChoices, isNull);
      expect(cubit.state.homeCountry?.nameEn, 'Serbia');
      expect(cubit.submit(), isTrue);
    });

    test('an offline list accepts the phone’s country', () async {
      countries.result = const Left(Failure.network());
      final cubit = build(_prefillOf('RS', '601234567'));
      await cubit.init();
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.offline);
      expect(cubit.state.homeCountry?.nameEn, 'Serbia');
      expect(cubit.submit(), isTrue);
    });

    test('an empty list accepts the phone’s country', () async {
      countries.result = const Right([]);
      final cubit = build(_prefillOf('RS', '601234567'));
      await cubit.init();
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.loaded);
      expect(cubit.state.countryChoices?.isUsable, isFalse);
      expect(cubit.state.homeCountry?.nameEn, 'Serbia');
      expect(cubit.submit(), isTrue);
    });

    test('a list with no name the app knows is as good as empty', () async {
      countries.result = const Right([
        ApplyCountry(code: 'AQ', serverName: 'ANTARCTICA'),
      ]);
      final cubit = build(_prefillOf('RS', '601234567'));
      await cubit.init();
      expect(cubit.submit(), isTrue);
    });

    test('while the list loads the phone’s country is accepted', () async {
      countries.hold = Completer<void>();
      final cubit = build(_prefillOf('RS', '601234567'));
      unawaited(cubit.init());
      await pumpEventQueue();
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.loading);
      expect(cubit.submit(), isTrue);
      countries.hold?.complete();
    });

    test('a country the catalogue does not know is wrong even then', () async {
      countries.result = const Left(Failure.network());
      final cubit = build(_prefillOf('EG'));
      await cubit.init();
      final state = cubit.state.copyWith(homeCountryIso: 'ZZ');
      expect(state.countryProblem, CountryProblem.notListed);
      expect(state.homeCountry, isNull);
    });
  });

  group('the sheet', () {
    test("lists the server's countries by name in the shown language, and "
        'searches them', () async {
      final cubit = build(_prefillOf('EG'));
      await cubit.init();
      const en = Locale('en');
      expect(
        cubit.state.countryOptions(en).map((c) => c.iso).toList(),
        ['CA', 'EG', 'JO'],
      );
      expect(
        cubit.state.countryOptions(const Locale('ar')).map((c) => c.iso),
        containsAll(['CA', 'EG', 'JO']),
      );
      expect(
        cubit.state.searchCountryOptions('jor', en).map((c) => c.iso),
        ['JO'],
      );
      expect(cubit.state.searchCountryOptions('serb', en), isEmpty);
    });

    test('a loaded but unusable list offers the catalogue', () async {
      countries.result = const Right([]);
      final cubit = build(_prefillOf('EG'));
      await cubit.init();
      expect(
        cubit.state.countryOptions(const Locale('en')).map((c) => c.iso),
        containsAll(['EG', 'RS']),
      );
    });

    test('Try again after a failure reads the list again', () async {
      countries.result = const Left(Failure.network());
      final cubit = build(_prefillOf('EG'));
      await cubit.init();
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.offline);
      expect(countries.reads, 1);

      countries.result = const Left(Failure.server(statusCode: 500));
      await cubit.reloadCountries();
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.failed);

      countries.result = const Right(_server);
      final states = <ApplyCountriesStatus>[];
      final sub = cubit.stream.listen((s) => states.add(s.countriesStatus));
      await cubit.reloadCountries();
      await sub.cancel();
      expect(states.first, ApplyCountriesStatus.loading);
      expect(cubit.state.countriesStatus, ApplyCountriesStatus.loaded);
      expect(cubit.state.countryChoices?.length, 3);
      expect(countries.reads, 3);
    });

    test('Try again while a read is under way starts no second read', () async {
      countries.hold = Completer<void>();
      final cubit = build(_prefillOf('EG'));
      unawaited(cubit.init());
      await pumpEventQueue();
      await cubit.reloadCountries();
      expect(countries.reads, 1);
      countries.hold?.complete();
    });
  });

  group('the server rejected the country (FR-016)', () {
    test('it is marked, blocks Review, and an edit of the country clears '
        'it', () async {
      final cubit = build(_prefillOf('EG'));
      await cubit.init();
      cubit.serverRejected({ApplyField.country});
      expect(cubit.state.isRejected(ApplyField.country), isTrue);
      expect(cubit.state.fieldsToFix, [ApplyField.country]);
      expect(cubit.submit(), isFalse);

      cubit.homeCountrySelected(_jordan);
      expect(cubit.state.isRejected(ApplyField.country), isFalse);
      expect(cubit.submit(), isTrue);
    });

    test('a phone country change clears it while the field follows the '
        'phone, and not after a pick', () async {
      final following = build(_prefillOf('EG'));
      await following.init();
      following
        ..serverRejected({ApplyField.country})
        ..selectCountry(_jordan);
      expect(following.state.isRejected(ApplyField.country), isFalse);

      final picked = build(_prefillOf('EG'));
      await picked.init();
      picked
        ..homeCountrySelected(_canada)
        ..serverRejected({ApplyField.country})
        ..selectCountry(_jordan);
      expect(picked.state.isRejected(ApplyField.country), isTrue);
    });
  });

  group('the draft', () {
    test('keeps the pick, and the same student gets it back', () async {
      final first = build(_prefillOf('EG'));
      await first.init();
      first.homeCountrySelected(_canada);

      final second = build(_prefillOf('EG'));
      expect(second.state.homeCountryIso, 'CA');
      await second.init();
      expect(second.state.homeCountry?.nameEn, 'Canada');
    });

    test('without a pick it stays null: the field follows the phone', () {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla H.',
          countryIso: 'JO',
          phoneDigits: '791234567',
        ),
      );
      final cubit = build(_prefillOf('EG'));
      expect(cubit.state.homeCountryIso, isNull);
      expect(cubit.state.effectiveCountryIso, 'JO');
    });

    test("another student's pick is not carried over", () {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-2',
          fullName: 'Someone Else',
          phoneDigits: '1111111111',
          homeCountryIso: 'CA',
        ),
      );
      final cubit = build(_prefillOf('EG'));
      expect(cubit.state.homeCountryIso, isNull);
      expect(cubit.state.effectiveCountryIso, 'EG');
    });
  });

  group('the state', () {
    test('every field counts: the name, the phone and the country', () async {
      final cubit = build(_prefillOf('RS', ''));
      await cubit.init();
      cubit.fullNameChanged('');
      expect(cubit.submit(), isFalse);
      expect(cubit.state.fieldsToFix, [
        ApplyField.fullName,
        ApplyField.phone,
        ApplyField.country,
      ]);
    });

    test('an empty effective country is required', () async {
      final cubit = build(_prefillOf('EG'));
      await cubit.init();
      final state = cubit.state.copyWith(homeCountryIso: ' ');
      expect(state.countryProblem, CountryProblem.required);
      expect(state.homeCountry, isNull);
      expect(state.isFormValid, isFalse);
    });

    test('before the names load only an empty code is wrong', () {
      final cubit = build(_prefillOf('EG'));
      expect(cubit.state.catalog, isNull);
      expect(cubit.state.countryProblem, isNull);
      expect(cubit.state.homeCountry, isNull);
      expect(
        cubit.state.copyWith(homeCountryIso: '').countryProblem,
        CountryProblem.required,
      );
    });

    test('toString names no country (FR-033)', () async {
      final cubit = build(_prefillOf('RS', '601234567'));
      await cubit.init();
      cubit.homeCountrySelected(_canada);
      final text = '${cubit.state}';
      expect(text, isNot(contains('CA')));
      expect(text, isNot(contains('Canada')));
      expect(text, isNot(contains('RS')));
    });
  });
}
