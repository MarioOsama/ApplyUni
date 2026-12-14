import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_social_link_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_social_auth_service.dart';
import '../../helpers/mocks.dart';
import 'auth_samples.dart';
import 'sign_up_test_setup.dart';

/// Mock of [CompleteSocialAccountUseCase].
class MockCompleteSocialAccountUseCase extends Mock
    implements CompleteSocialAccountUseCase {}

/// Mock of [SocialSignInUseCase].
class MockSocialSignInUseCase extends Mock implements SocialSignInUseCase {}

/// A pending sign-in that needs an account, as Google leaves it.
PendingSocialSignIn pendingNeedsAccount({
  SocialProvider provider = SocialProvider.google,
  ProviderHints hints = const ProviderHints(
    firstName: 'Layla',
    lastName: 'Al-Sayed',
    email: 'layla.alsayed@gmail.com',
  ),
  String? returnTo,
}) => PendingSocialSignIn(
  provider: provider,
  idToken: 'sentinel.id-token.sig',
  outcome: const PendingNeedsAccount(),
  hints: hints,
  returnTo: returnTo,
);

/// Mocked use cases behind a real [CompleteAccountCubit], for the cubit,
/// page and route tests.
///
/// The pending sign-in is a real [SocialSignInSession] holding
/// [pendingNeedsAccount]; the small use cases over it are real, and the
/// provider is a [FakeSocialAuthService]. By default the account is created,
/// the device is online and the country list is [sampleCatalog]; restub any
/// of them in a test.
final class FakeCompleteAccount {
  /// Creates the mocks with their default answers.
  FakeCompleteAccount({PendingSocialSignIn? pending}) {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const CompleteSocialAccountParams(
        firstName: 'a',
        lastName: 'b',
        phoneE164: '+201000000000',
      ),
    );
    registerFallbackValue(
      const SocialSignInParams(provider: SocialProvider.google),
    );
    session.set(pending ?? pendingNeedsAccount());
    when(
      () => complete(any()),
    ).thenAnswer((_) async => Right(AccountCompleted(sampleSession)));
    when(
      () => signIn(any()),
    ).thenAnswer((_) async => const ProviderCancelled());
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => countries(any()),
    ).thenAnswer((_) async => Right(sampleCatalog));
  }

  /// The pending sign-in holder.
  final SocialSignInSession session = SocialSignInSession();

  /// The provider.
  final FakeSocialAuthService service = FakeSocialAuthService();

  /// The create-account use case.
  final MockCompleteSocialAccountUseCase complete =
      MockCompleteSocialAccountUseCase();

  /// The provider sign-in use case, for "Use another account" and "continue
  /// again".
  final MockSocialSignInUseCase signIn = MockSocialSignInUseCase();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The country list.
  final MockLoadCountriesUseCase countries = MockLoadCountriesUseCase();

  /// Answers the create with [outcome].
  void completeWith(CompleteAccountOutcome outcome) =>
      when(() => complete(any())).thenAnswer((_) async => Right(outcome));

  /// Answers the create with [failure].
  void completeFails(Failure failure) =>
      when(() => complete(any())).thenAnswer((_) async => Left(failure));

  /// A new cubit over the mocks.
  CompleteAccountCubit cubit() => CompleteAccountCubit(
    getPending: GetPendingSocialSignInUseCase(session),
    completeAccount: complete,
    signIn: signIn,
    discard: DiscardSocialSignInUseCase(session, service),
    startLink: StartSocialLinkUseCase(session),
    getConnectivity: connectivity,
    loadCountries: countries,
  );
}
