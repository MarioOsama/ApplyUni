import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_social_auth_service.dart';
import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';
import 'auth_samples.dart';

/// Mock of [LinkSocialAccountUseCase].
class MockLinkSocialAccountUseCase extends Mock
    implements LinkSocialAccountUseCase {}

/// Mock of [SocialSignInUseCase].
class MockSocialSignInUseCaseForLink extends Mock
    implements SocialSignInUseCase {}

/// A pending sign-in that waits for a link, as the server's "LinkRequired"
/// leaves it.
PendingSocialSignIn pendingNeedsLink({
  SocialProvider provider = SocialProvider.google,
  String email = 'layla@gmail.com',
  String? returnTo,
}) => PendingSocialSignIn(
  provider: provider,
  idToken: 'sentinel.id-token.sig',
  outcome: PendingNeedsLink(email),
  hints: ProviderHints(email: email),
  returnTo: returnTo,
);

/// Mocked use cases behind the real link cubits, for the cubit, page and
/// route tests (spec 009 US3).
///
/// The pending sign-in is a real [SocialSignInSession] holding
/// [pendingNeedsLink]; the small use cases over it are real, and the provider
/// is a [FakeSocialAuthService]. By default the link signs in, the device is
/// online and there is no wait; restub any of them in a test. [clock] is the
/// time the cubits read, which tests move next to [ticker]'s ticks.
final class FakeLinkAccount {
  /// Creates the mocks with their default answers.
  ///
  /// [holder] is the pending sign-in's holder when a test shares it with
  /// another fake, such as Complete your account's; [pending] replaces the
  /// default one in it.
  FakeLinkAccount({PendingSocialSignIn? pending, SocialSignInSession? holder})
    : session = holder ?? SocialSignInSession() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LinkSocialAccountParams(password: 'a'));
    registerFallbackValue(
      const SocialSignInParams(provider: SocialProvider.google),
    );
    if (pending != null || holder == null) {
      session.set(pending ?? pendingNeedsLink());
    }
    when(
      () => link(any()),
    ).thenAnswer((_) async => Right(LinkSignedIn(sampleSession)));
    when(
      () => signIn(any()),
    ).thenAnswer((_) async => const ProviderCancelled());
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => attempts(any()),
    ).thenAnswer((_) async => const Right(SignInAttempts.none));
  }

  /// The time the cubits read.
  DateTime clock = DateTime.utc(2026, 12, 10, 12);

  /// The pending sign-in holder.
  final SocialSignInSession session;

  /// The provider.
  final FakeSocialAuthService service = FakeSocialAuthService();

  /// The countdown's ticker.
  final FakeTicker ticker = FakeTicker();

  /// The link use case.
  final MockLinkSocialAccountUseCase link = MockLinkSocialAccountUseCase();

  /// The provider sign-in use case, for "continue with the provider
  /// again".
  final MockSocialSignInUseCaseForLink signIn =
      MockSocialSignInUseCaseForLink();

  /// The connectivity check.
  final MockGetConnectivityStatusUseCase connectivity =
      MockGetConnectivityStatusUseCase();

  /// The sign-in attempt count.
  final MockGetSignInAttemptsUseCase attempts = MockGetSignInAttemptsUseCase();

  /// Answers the link with [outcome].
  void linkWith(LinkOutcome outcome) =>
      when(() => link(any())).thenAnswer((_) async => Right(outcome));

  /// Answers the link with [failure].
  void linkFails(Failure failure) =>
      when(() => link(any())).thenAnswer((_) async => Left(failure));

  /// A wait that ends [seconds] after [clock].
  void waitFor(int seconds) => when(() => attempts(any())).thenAnswer(
    (_) async =>
        Right(SignInAttempts(waitUntil: clock.add(Duration(seconds: seconds)))),
  );

  /// Link account's cubit over the mocks.
  LinkAccountCubit accountCubit() => LinkAccountCubit(
    getPending: GetPendingSocialSignInUseCase(session),
    link: link,
    signIn: signIn,
    discard: DiscardSocialSignInUseCase(session, service),
    getAttempts: attempts,
    getConnectivity: connectivity,
    ticker: ticker,
    now: () => clock,
  );

  /// Link your existing account's cubit over the mocks.
  LinkExistingCubit existingCubit() => LinkExistingCubit(
    getPending: GetPendingSocialSignInUseCase(session),
    link: link,
    signIn: signIn,
    discard: DiscardSocialSignInUseCase(session, service),
    getAttempts: attempts,
    getConnectivity: connectivity,
    ticker: ticker,
    now: () => clock,
  );
}
