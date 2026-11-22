import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_apply_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';

const _prefill = ApplicantPrefill(
  ownerUserId: 'user-1',
  fullName: 'Layla Hassan',
  countryIso: 'EG',
  phoneDigits: '1012345678',
);

const _jordan = CountryOption(
  iso: 'JO',
  dialCode: '962',
  nameEn: 'Jordan',
  nameAr: 'الأردن',
);

final CountryCatalog _catalog = CountryCatalog(const [
  CountryOption(iso: 'EG', dialCode: '20', nameEn: 'Egypt', nameAr: 'مصر'),
  _jordan,
  CountryOption(iso: 'CA', dialCode: '1', nameEn: 'Canada', nameAr: 'كندا'),
]);

void main() {
  late SelectionRepositoryImpl repository;
  late MockLoadCountriesUseCase loadCountries;
  late FakeApplyCountriesRepository countries;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    repository = SelectionRepositoryImpl(SelectionStore())
      ..start(ApplySamples.selection([1, 2, 3]));
    loadCountries = MockLoadCountriesUseCase();
    countries = FakeApplyCountriesRepository();
    when(() => loadCountries(any())).thenAnswer((_) async => Right(_catalog));
  });

  ApplyFormCubit build([ApplicantPrefill prefill = _prefill]) => ApplyFormCubit(
    prefill: prefill,
    watchSelection: WatchSelectionUseCase(repository),
    getDraft: GetApplicationDraftUseCase(repository),
    saveDraft: SaveApplicationDraftUseCase(repository),
    loadCountries: loadCountries,
    getApplyCountries: GetApplyCountriesUseCase(countries),
  );

  group('starts from (FR-011, spec Edge Cases)', () {
    test("the account's name and phone, untouched, and no message yet", () {
      final cubit = build();
      final state = cubit.state;
      expect(state.fullName.value, 'Layla Hassan');
      expect(state.fullName.isPure, isTrue);
      expect(state.phone.value, const PhoneValue(digits: '1012345678'));
      expect(state.country.dialCodeLabel, '+20');
      expect(state.selection?.count, 3);
      expect(state.fieldsToFix, isEmpty);
      addTearDown(cubit.close);
    });

    test("the same student's kept draft, as typed", () {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla H.',
          countryIso: 'JO',
          phoneDigits: '791234567',
        ),
      );
      final cubit = build();
      expect(cubit.state.fullName.value, 'Layla H.');
      expect(cubit.state.phone.value.iso, 'JO');
      expect(cubit.state.phone.value.digits, '791234567');
      // The code shows before the list loads: never a guess of +20.
      expect(cubit.state.country.dialCodeLabel, '+962');
      addTearDown(cubit.close);
    });

    test("another student's draft is ignored: the form refills", () {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: 'user-2',
          fullName: 'Someone Else',
          phoneDigits: '1111111111',
        ),
      );
      final cubit = build();
      expect(cubit.state.fullName.value, 'Layla Hassan');
      expect(cubit.state.phone.value.digits, '1012345678');
      addTearDown(cubit.close);
    });

    test('an empty owner on either side never matches', () {
      repository.saveDraft(
        const ApplicationDraft(
          ownerUserId: '',
          fullName: 'Old Session',
          phoneDigits: '1111111111',
        ),
      );
      final cubit = build(
        const ApplicantPrefill(
          ownerUserId: '',
          fullName: 'Layla Hassan',
          countryIso: 'EG',
          phoneDigits: '1012345678',
        ),
      );
      expect(cubit.state.fullName.value, 'Layla Hassan');
      addTearDown(cubit.close);
    });

    test('an account with no phone: an empty number on +20', () {
      final cubit = build(
        const ApplicantPrefill(
          ownerUserId: 'user-1',
          fullName: 'Layla Hassan',
          countryIso: 'EG',
          phoneDigits: '',
        ),
      );
      expect(cubit.state.phone.value.digits, '');
      expect(cubit.state.country.dialCodeLabel, '+20');
      addTearDown(cubit.close);
    });
  });

  group('init', () {
    test("loads the list; the country becomes the list's entry", () async {
      final cubit = build(
        const ApplicantPrefill(
          ownerUserId: 'user-1',
          fullName: 'A',
          countryIso: 'CA',
          phoneDigits: '6135550123',
        ),
      );
      await cubit.init();
      expect(cubit.state.catalog, same(_catalog));
      expect(cubit.state.country.nameEn, 'Canada');
      expect(cubit.state.country.dialCodeLabel, '+1');
      addTearDown(cubit.close);
    });

    test('a list that fails to load keeps the code shown', () async {
      when(
        () => loadCountries(any()),
      ).thenAnswer((_) async => const Left(Failure.cache()));
      final cubit = build();
      await cubit.init();
      expect(cubit.state.catalog, isNull);
      expect(cubit.state.country.dialCodeLabel, '+20');
      addTearDown(cubit.close);
    });
  });

  group('edits', () {
    test('each one is kept as the draft (Review reads it)', () {
      final cubit = build()
        ..fullNameChanged('Layla A.')
        ..phoneChanged('1098765432');
      expect(
        repository.draft,
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla A.',
          phoneDigits: '1098765432',
        ),
      );
      addTearDown(cubit.close);
    });

    test('a new country checks the number again and is kept', () async {
      final cubit = build();
      await cubit.init();
      cubit.selectCountry(_jordan);
      expect(cubit.state.country, _jordan);
      expect(cubit.state.phone.value.iso, 'JO');
      expect(cubit.state.phone.isValid, isFalse);
      expect(repository.draft?.countryIso, 'JO');
      addTearDown(cubit.close);
    });

    test('no message shows before Review is tapped (AP.7)', () {
      final cubit = build()..fullNameChanged('');
      expect(cubit.state.fullNameError, isNull);
      expect(cubit.state.fieldsToFix, isEmpty);
      addTearDown(cubit.close);
    });
  });

  group('submit (AP.8)', () {
    test('valid: Review may open, and the draft is kept even untouched', () {
      final cubit = build();
      expect(cubit.submit(), isTrue);
      expect(repository.draft?.fullName, 'Layla Hassan');
      addTearDown(cubit.close);
    });

    test('an empty phone: no Review; its message and the phone-only '
        'banner', () {
      final cubit = build()..phoneChanged('');
      expect(cubit.submit(), isFalse);
      expect(cubit.state.phoneError, PhoneInputError.empty);
      expect(cubit.state.fieldsToFix, [ApplyField.phone]);
      expect(cubit.state.onlyPhoneMissing, isTrue);
      addTearDown(cubit.close);
    });

    test('a name of spaces and a bad number: both to fix', () {
      final cubit = build()
        ..fullNameChanged('   ')
        ..phoneChanged('12');
      expect(cubit.submit(), isFalse);
      expect(cubit.state.fullNameError, FullNameInputError.empty);
      expect(cubit.state.phoneError, PhoneInputError.invalid);
      expect(cubit.state.fieldsToFix, [ApplyField.fullName, ApplyField.phone]);
      expect(cubit.state.onlyPhoneMissing, isFalse);
      addTearDown(cubit.close);
    });

    test('102 characters: too long', () {
      final cubit = build()..fullNameChanged('a' * 102);
      expect(cubit.submit(), isFalse);
      expect(cubit.state.fullNameError, FullNameInputError.tooLong);
      addTearDown(cubit.close);
    });

    test('messages follow the edits once shown', () {
      final cubit = build()
        ..phoneChanged('')
        ..submit()
        ..phoneChanged('1012345678');
      expect(cubit.state.phoneError, isNull);
      expect(cubit.state.fieldsToFix, isEmpty);
      addTearDown(cubit.close);
    });

    test('with no selection Review may not open', () {
      repository.clear();
      final cubit = build();
      expect(cubit.submit(), isFalse);
      addTearDown(cubit.close);
    });
  });

  group('the server rejected fields (FR-016)', () {
    test('they show as to fix, and block Review until edited', () {
      final cubit = build()..serverRejected({ApplyField.phone});
      expect(cubit.state.isRejected(ApplyField.phone), isTrue);
      expect(cubit.state.fieldsToFix, [ApplyField.phone]);
      expect(cubit.submit(), isFalse);
      cubit.phoneChanged('1012345679');
      expect(cubit.state.isRejected(ApplyField.phone), isFalse);
      expect(cubit.submit(), isTrue);
      addTearDown(cubit.close);
    });
  });

  test('the selection is followed; its going keeps the last one shown', () {
    final cubit = build();
    addTearDown(cubit.close);
    return Future(() async {
      repository.remove(3);
      await pumpEventQueue();
      expect(cubit.state.selection?.count, 2);
      repository.clear();
      await pumpEventQueue();
      expect(cubit.state.selection?.count, 2);
    });
  });

  test('toString names nothing personal (FR-033)', () {
    final cubit = build();
    final text = '${cubit.state}';
    expect(text, isNot(contains('Layla')));
    expect(text, isNot(contains('1012345678')));
    expect(text, isNot(contains('user-1')));
    addTearDown(cubit.close);
  });
}
