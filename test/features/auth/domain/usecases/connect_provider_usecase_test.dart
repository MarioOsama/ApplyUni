import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_connect_provider_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_social_auth_service.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_samples.dart';

class _MockSocialAuthRepository extends Mock implements SocialAuthRepository {}

const _token = 'sentinel.id-token.sig';
final _now = DateTime.utc(2026, 12, 11, 9);
const _grant = ConnectGrant(
  provider: SocialProvider.google,
  idToken: _token,
  providerEmail: 'layla@gmail.com',
);

void main() {
  late List<String> calls;
  late FakeSocialAuthService service;
  late _MockSocialAuthRepository repository;
  late MockAuthPreferencesRepository preferences;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(SocialProvider.google);
  });

  setUp(() {
    calls = [];
    service = FakeSocialAuthService(callLog: calls);
    repository = _MockSocialAuthRepository();
    preferences = MockAuthPreferencesRepository();
    when(() => preferences.clearChangeAttempts()).thenAnswer((_) async {
      calls.add('clearChangeAttempts');
    });
    when(() => preferences.recordChangeFailure(any())).thenAnswer((_) async {
      calls.add('recordChangeFailure');
      return ChangePasswordAttempts.none;
    });
  });

  group('StartConnectProviderUseCase', () {
    late StartConnectProviderUseCase start;

    setUp(() => start = StartConnectProviderUseCase(service));

    test('offers what the service offers', () {
      service.available = const [SocialProvider.google];

      expect(start.available, const [SocialProvider.google]);
    });

    test("a sign-in is a grant with the token and the provider's email, "
        'and stays signed in for the password step', () async {
      service.queueSignedIn(
        idToken: _token,
        hints: const ProviderHints(email: 'layla@gmail.com'),
      );

      final result = await start(SocialProvider.google);

      expect(result, const ConnectStartReady(_grant));
      expect(calls, ['signIn:google.com']);
    });

    test('a cancel is nothing, and signs out', () async {
      service.queueCancelled();

      final result = await start(SocialProvider.apple);

      expect(result, const ConnectStartCancelled());
      expect(calls, ['signIn:apple.com', 'signOut']);
    });

    test('each failure keeps its reason and signs out', () async {
      const pairs = {
        SocialFailureReason.network: SocialSignInFailure.network,
        SocialFailureReason.otherAccountExists:
            SocialSignInFailure.otherAccountExists,
        SocialFailureReason.unavailable: SocialSignInFailure.unavailable,
        SocialFailureReason.unknown: SocialSignInFailure.unknown,
      };
      for (final MapEntry(key: reason, value: failure) in pairs.entries) {
        calls.clear();
        service.queueFailed(reason);

        expect(
          await start(SocialProvider.google),
          ConnectStartFailed(failure),
        );
        expect(calls, ['signIn:google.com', 'signOut']);
      }
    });

    test('a grant hides the token and the email when printed', () {
      expect(_grant.toString(), isNot(contains(_token)));
      expect(_grant.toString(), isNot(contains('layla')));
      expect(
        const ConnectProviderParams(grant: _grant, password: 'pw').toString(),
        isNot(contains('pw')),
      );
    });
  });

  group('ConnectProviderUseCase', () {
    late ConnectProviderUseCase useCase;

    setUp(() {
      useCase = ConnectProviderUseCase(
        repository,
        preferences,
        service,
        now: () => _now,
      );
    });

    void answerWith(LinkOutcome outcome) => when(
      () => repository.connect(
        provider: any(named: 'provider'),
        idToken: any(named: 'idToken'),
        password: any(named: 'password'),
        providerEmail: any(named: 'providerEmail'),
      ),
    ).thenAnswer((_) async => Right(outcome));

    Future<Either<Failure, LinkOutcome>> run() => useCase(
      const ConnectProviderParams(grant: _grant, password: ' pass word '),
    );

    test('sends the grant and the password as typed', () async {
      answerWith(LinkSignedIn(sampleSession));

      await run();

      verify(
        () => repository.connect(
          provider: SocialProvider.google,
          idToken: _token,
          password: ' pass word ',
          providerEmail: 'layla@gmail.com',
        ),
      ).called(1);
    });

    test('connected: clears the count, signs out, and never touches guest '
        'mode', () async {
      answerWith(LinkSignedIn(sampleSession));

      final result = await run();

      expect(result.getRight().toNullable(), LinkSignedIn(sampleSession));
      expect(calls, ['clearChangeAttempts', 'signOut']);
      verifyNever(() => preferences.leaveGuestMode());
    });

    test('already connected ends like a connection', () async {
      answerWith(const LinkAlreadyLinked());

      await run();

      expect(calls, ['clearChangeAttempts', 'signOut']);
    });

    test("a wrong password counts one failure on Change password's count "
        'and stays signed in for the next try', () async {
      answerWith(const LinkWrongPassword());

      final result = await run();

      expect(result.getRight().toNullable(), const LinkWrongPassword());
      expect(calls, ['recordChangeFailure']);
      verify(() => preferences.recordChangeFailure(_now)).called(1);
      verifyNever(() => preferences.recordFailure(any()));
      verifyNever(() => preferences.clearChangeAttempts());
    });

    test(
      'linked elsewhere and a refused token sign out, counting nothing',
      () async {
        for (final outcome in const [LinkLinkedElsewhere(), LinkRefused()]) {
          calls.clear();
          answerWith(outcome);

          expect((await run()).getRight().toNullable(), outcome);
          expect(calls, ['signOut']);
        }
        verifyNever(() => preferences.recordChangeFailure(any()));
      },
    );

    test('a failure is passed on and changes nothing, so the sheet can '
        'try again', () async {
      when(
        () => repository.connect(
          provider: any(named: 'provider'),
          idToken: any(named: 'idToken'),
          password: any(named: 'password'),
          providerEmail: any(named: 'providerEmail'),
        ),
      ).thenAnswer((_) async => const Left(Failure.network()));

      final result = await run();

      expect(result.getLeft().toNullable(), const Failure.network());
      expect(calls, isEmpty);
    });
  });
}
