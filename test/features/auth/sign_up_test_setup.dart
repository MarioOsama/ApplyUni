import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/features/auth/domain/entities/create_account_outcome.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import 'auth_samples.dart';

/// A small country list: Egypt, Jordan and the Emirates, with their real
/// dialling codes.
final CountryCatalog sampleCatalog = CountryCatalog(const [
  CountryOption(iso: 'EG', dialCode: '20', nameEn: 'Egypt', nameAr: 'مصر'),
  CountryOption(iso: 'JO', dialCode: '962', nameEn: 'Jordan', nameAr: 'الأردن'),
  CountryOption(
    iso: 'AE',
    dialCode: '971',
    nameEn: 'United Arab Emirates',
    nameAr: 'الإمارات العربية المتحدة',
  ),
]);

/// Mocked use cases behind a real [SignUpCubit], for page and route tests.
///
/// By default the account is created and signed in
/// (`AccountCreated(sampleSession)`), the device is online and the country
/// list is [sampleCatalog]; restub any of them in a test.
final class FakeSignUp {
  /// Creates the mocks with their default answers.
  FakeSignUp() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(sampleCreateAccount);
    when(
      () => createAccount(any()),
    ).thenAnswer((_) async => Right(AccountCreated(sampleSession)));
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => countries(any()),
    ).thenAnswer((_) async => Right(sampleCatalog));
  }

  /// The create-account use case.
  final MockCreateAccountUseCase createAccount = MockCreateAccountUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The country list.
  final MockLoadCountriesUseCase countries = MockLoadCountriesUseCase();

  /// A new cubit over the mocks.
  SignUpCubit cubit() => SignUpCubit(
    createAccount: createAccount,
    getConnectivity: connectivity,
    loadCountries: countries,
  );
}

/// Registers a [SignUpCubit] factory in [sl] over a [FakeSignUp], and
/// removes it when the test ends.
FakeSignUp registerFakeSignUp(GetIt sl) {
  final fake = FakeSignUp();
  sl.registerFactory<SignUpCubit>(fake.cubit);
  addTearDown(() => sl.unregister<SignUpCubit>());
  return fake;
}
