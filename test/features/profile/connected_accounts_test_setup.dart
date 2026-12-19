import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';
import '../auth/auth_samples.dart';

/// Mocked use cases behind real [ConnectedAccountsCubit]s (spec 009, US9),
/// for cubit, page and route tests.
///
/// By default the account has a password and no provider, the phone offers
/// Google and Apple, a provider sign-in gives a grant, a connection answers
/// `LinkSignedIn`, there is no wait and the device is online; restub any in a
/// test.
final class FakeConnectedAccounts {
  /// Creates the mocks with their default answers.
  FakeConnectedAccounts({
    SignInMethods methods = const SignInMethods(),
    List<SocialProvider> available = const [
      SocialProvider.google,
      SocialProvider.apple,
    ],
  }) {
    registerFallbackValue(const NoParams());
    registerFallbackValue(SocialProvider.google);
    registerFallbackValue(
      const ConnectProviderParams(
        grant: ConnectGrant(provider: SocialProvider.google, idToken: 'x'),
        password: 'x',
      ),
    );
    answerMethods(methods);
    when(() => start.available).thenReturn(available);
    when(() => start(any())).thenAnswer(
      (i) async => ConnectStartReady(
        ConnectGrant(
          provider: i.positionalArguments.single as SocialProvider,
          idToken: grantToken,
          providerEmail: 'layla@gmail.com',
        ),
      ),
    );
    when(
      () => connectUseCase(any()),
    ).thenAnswer((_) async => Right(LinkSignedIn(sampleSession)));
    when(discard.call).thenAnswer((_) async {});
    when(
      () => getAttempts(any()),
    ).thenAnswer((_) async => const Right(ChangePasswordAttempts.none));
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
  }

  /// The token every default grant carries.
  static const String grantToken = 'sentinel.id-token.sig';

  /// The sign-in methods reader.
  final MockGetSignInMethodsUseCase getMethods = MockGetSignInMethodsUseCase();

  /// The provider's sheet.
  final MockStartConnectProviderUseCase start =
      MockStartConnectProviderUseCase();

  /// The connection.
  final MockConnectProviderUseCase connectUseCase =
      MockConnectProviderUseCase();

  /// The sign-out of the provider.
  final MockDiscardSocialSignInUseCase discard =
      MockDiscardSocialSignInUseCase();

  /// The wait's reader.
  final MockGetChangePasswordAttemptsUseCase getAttempts =
      MockGetChangePasswordAttemptsUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The countdown's ticker; ticks only when a test asks.
  final FakeTicker ticker = FakeTicker();

  /// The clock the cubit measures its wait with.
  DateTime Function() now = DateTime.now;

  /// Sets what the rows read, for example after a connection.
  void answerMethods(SignInMethods value) => when(
    () => getMethods(any()),
  ).thenAnswer((_) async => Right(value));

  /// A new cubit over the mocks.
  ConnectedAccountsCubit cubit() => ConnectedAccountsCubit(
    getMethods: getMethods,
    startConnect: start,
    connectProvider: connectUseCase,
    discard: discard,
    getAttempts: getAttempts,
    getConnectivity: connectivity,
    ticker: ticker,
    now: () => now(),
  );
}

/// Registers a [ConnectedAccountsCubit] factory in [sl] over a
/// [FakeConnectedAccounts], and removes it when the test ends.
FakeConnectedAccounts registerFakeConnectedAccounts(
  GetIt sl, {
  SignInMethods methods = const SignInMethods(),
  List<SocialProvider> available = const [
    SocialProvider.google,
    SocialProvider.apple,
  ],
}) {
  final fake = FakeConnectedAccounts(methods: methods, available: available);
  sl.registerFactory<ConnectedAccountsCubit>(fake.cubit);
  addTearDown(() async {
    if (sl.isRegistered<ConnectedAccountsCubit>()) {
      await sl.unregister<ConnectedAccountsCubit>();
    }
  });
  return fake;
}
