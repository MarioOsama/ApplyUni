import 'dart:async';
import 'dart:convert';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/session_writer.dart';
import 'package:apply_uni_app/features/auth/data/repositories/sign_in_push_address.dart';
import 'package:apply_uni_app/features/auth/data/repositories/social_auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../../helpers/fake_push_address_source.dart';
import '../../../../helpers/mocks.dart';
import '../../auth_api_harness.dart';
import '../../auth_fixtures.dart';
import '../../auth_samples.dart';
import 'known_methods_mock.dart';

const _idToken = 'sentinel.id-token.sig';

void main() {
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late MockAppLogger logger;
  late FakePushAddressSource source;
  late MockKnownSignInMethodsRepository known;
  late SocialAuthRepositoryImpl repository;
  late List<String> logged;
  late List<String> order;

  setUpAll(() {
    registerFallbackValue(sampleSession);
    registerFallbackValue(KnownProvider.google);
  });

  setUp(() {
    api = AuthApiHarness();
    local = MockAuthLocalDataSource();
    logger = MockAppLogger();
    source = FakePushAddressSource();
    known = MockKnownSignInMethodsRepository();
    logged = [];
    order = [];
    when(() => logger.warning(any())).thenAnswer(
      (i) => logged.add(i.positionalArguments.single as String),
    );
    when(() => local.saveSession(any())).thenAnswer((_) async {
      order.add('save');
    });
    when(local.clearSession).thenAnswer((_) async {});
    when(() => known.add(any(), any())).thenAnswer((_) async {
      order.add('record');
      return const Right(unit);
    });
    repository = SocialAuthRepositoryImpl(
      remote: AuthRemoteDataSource(api.client),
      sessionWriter: SessionWriter(
        local: local,
        sessionExpiredNotifier: api.sessionExpired,
        logger: logger,
      ),
      pushAddress: SignInPushAddress(source: source, logger: logger),
      knownMethods: known,
      logger: logger,
    );
  });

  tearDown(() => api.dispose());

  Map<String, Object?> sentBody() {
    final index = api.adapter.requests.indexWhere(
      (r) => r.path == ApiEndpoints.authSocialLogin,
    );
    expect(index, isNot(-1), reason: 'no social-login was sent');
    return jsonDecode(utf8.decode(api.adapter.requestBodies[index]))
        as Map<String, Object?>;
  }

  Future<Either<Failure, SocialLoginOutcome>> login({
    SocialProvider provider = SocialProvider.google,
  }) => repository.socialLogin(provider, _idToken);

  void reply(String fixtureName) =>
      api.adapter.enqueue(socialFakeResponse(fixtureName));

  void replyJson(Object? json, {int statusCode = 200}) => api.adapter.enqueue(
    FakeResponse.json(json, statusCode: statusCode),
  );

  void expectNothingSecretLogged() {
    for (final line in logged) {
      expect(line, isNot(contains(_idToken)));
      expect(line, isNot(contains(fakePushAddress)));
      expect(line, isNot(contains('student@example.com')));
    }
  }

  group('LoggedIn', () {
    test('signs in: the session is saved with hasPassword false, and the '
        'provider joins the record', () async {
      reply('social_login_logged_in_200');

      final result = await login();

      final outcome = result.getRight().toNullable();
      expect(outcome, isA<SocialLoginSignedIn>());
      final session = (outcome! as SocialLoginSignedIn).session;
      expect(session.student.hasPassword, isFalse);
      expect(session.userId, '00000000-0000-0000-0000-000000000009');
      final saved = verify(() => local.saveSession(captureAny())).captured;
      expect(saved.single, session);
      verify(() => known.add(session.userId, KnownProvider.google)).called(1);
      // The record is written after the session.
      expect(order, ['save', 'record']);
    });

    test('Apple is recorded as Apple', () async {
      reply('social_login_logged_in_200');

      await login(provider: SocialProvider.apple);

      verify(() => known.add(any(), KnownProvider.apple)).called(1);
    });

    test('the token and the push address are sent, and the address is '
        'marked only after the 200', () async {
      reply('social_login_logged_in_200');

      await login();

      final body = sentBody();
      expect(body['idToken'], _idToken);
      expect(body['deviceToken'], fakePushAddress);
      expect(source.events, ['address', 'mark']);
      // The 3 s of SC-006.
      expect(source.timeouts, [const Duration(seconds: 3)]);
    });

    test('no address: the key is left out and nothing is marked', () async {
      source.address = null;
      reply('social_login_logged_in_200');

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginSignedIn>());
      expect(sentBody().containsKey('deviceToken'), isFalse);
      expect(source.events, ['address']);
    });

    test('a source that throws: the sign-in goes without an address', () async {
      source.error = const FormatException('push down');
      reply('social_login_logged_in_200');

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginSignedIn>());
      expect(sentBody().containsKey('deviceToken'), isFalse);
      expect(logged, contains(contains('FormatException')));
      expectNothingSecretLogged();
    });

    testWidgets('a source that never answers: the request goes at 3 s '
        'without an address', (tester) async {
      source.hang = true;
      reply('social_login_logged_in_200');
      SocialLoginOutcome? outcome;
      unawaited(login().then((r) => outcome = r.toNullable()));

      await tester.pump(const Duration(milliseconds: 2900));
      expect(api.adapter.requests, isEmpty);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();

      expect(outcome, isA<SocialLoginSignedIn>());
      expect(sentBody().containsKey('deviceToken'), isFalse);
    });

    test('a record write that fails does not fail the sign-in', () async {
      when(
        () => known.add(any(), any()),
      ).thenAnswer((_) async => const Left(Failure.cache()));
      reply('social_login_logged_in_200');

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginSignedIn>());
    });

    test('a session that cannot be saved: a cache failure, the partial '
        'session is cleared, and the address was still marked', () async {
      when(() => local.saveSession(any())).thenThrow(const CacheException());
      reply('social_login_logged_in_200');

      final result = await login();

      expect(result.getLeft().toNullable(), const Failure.cache());
      verify(local.clearSession).called(1);
      verifyNever(() => known.add(any(), any()));
      expect(source.events, ['address', 'mark']);
      expect(logged, contains('Social sign-in failed: CacheException'));
    });

    test('a LoggedIn with no login is refused', () async {
      replyJson({
        'success': true,
        'message': '',
        'data': {'status': 'LoggedIn', 'provider': 'google.com'},
      });

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginRefused>());
      verifyNever(() => local.saveSession(any()));
      expect(source.events, ['address']);
    });
  });

  group('RegistrationRequired', () {
    test('needs an account, with the server hints; nothing is saved or '
        'marked', () async {
      reply('social_login_registration_required_200');

      final result = await login();

      final outcome = result.getRight().toNullable();
      expect(outcome, isA<SocialLoginNeedsAccount>());
      final hints = (outcome! as SocialLoginNeedsAccount).hints;
      expect(hints.email, 'student@example.com');
      expect(hints.firstName, 'Test');
      expect(hints.lastName, 'Student');
      verifyNever(() => local.saveSession(any()));
      verifyNever(() => known.add(any(), any()));
      // The address went with the request but signs nobody in (R9).
      expect(sentBody()['deviceToken'], fakePushAddress);
      expect(source.events, ['address']);
    });

    test('missing hints stay null', () async {
      replyJson({
        'success': true,
        'message': '',
        'data': {
          'status': 'registrationrequired',
          'provider': 'apple.com',
          'login': null,
          'email': null,
          'firstName': null,
          'lastName': null,
        },
      });

      final result = await login(provider: SocialProvider.apple);

      final outcome = result.getRight().toNullable()!;
      expect(
        (outcome as SocialLoginNeedsAccount).hints,
        const ProviderHints(),
      );
    });
  });

  group('LinkRequired', () {
    test('needs a link with the email; nothing is saved, marked or '
        'forgotten', () async {
      reply('social_login_link_required_200');

      final result = await login();

      expect(
        result.getRight().toNullable(),
        const SocialLoginNeedsLink('student@example.com'),
      );
      verifyNever(() => local.saveSession(any()));
      verifyNever(() => known.add(any(), any()));
      // The reply names no account, so the record can't be keyed (R4).
      verifyNever(() => known.forget(any(), any()));
      expect(source.events, ['address']);
    });

    test('without an email it is refused: linking could not go on', () async {
      replyJson({
        'success': true,
        'message': '',
        'data': {
          'status': 'LinkRequired',
          'provider': 'google.com',
          'login': null,
          'email': null,
        },
      });

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginRefused>());
    });
  });

  group('refusals and failures', () {
    test('an unknown status is refused and logged without the body', () async {
      replyJson({
        'success': true,
        'message': '',
        'data': {'status': 'Surprise', 'email': 'student@example.com'},
      });

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginRefused>());
      expect(logged, ['A provider sign-in reply had an unknown status']);
      expectNothingSecretLogged();
    });

    test('400 "Social sign-in failed" is refused; nothing is marked', () async {
      reply('social_login_invalid_token_400');

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginRefused>());
      expect(source.events, ['address']);
      verifyNever(() => local.saveSession(any()));
    });

    test('400 "only available for client accounts" is students only', () async {
      replyJson({
        'success': false,
        'message': 'Social sign-in is only available for client accounts.',
        'data': null,
      }, statusCode: 400);

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginStudentsOnly>());
    });

    test('another 400 message stays a server failure', () async {
      replyJson({
        'success': false,
        'message': 'Something else',
        'data': null,
      }, statusCode: 400);

      final result = await login();

      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test('400 problem details is a validation failure', () async {
      reply('social_login_validation_400');

      final result = await login();

      expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    });

    test('a 500 is a server failure', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 500));

      final result = await login();

      expect(result.getLeft().toNullable(), isA<ServerFailure>());
      expect(source.events, ['address']);
    });

    test('a lost connection is a network failure', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );

      final result = await login();

      expect(result.getLeft().toNullable(), const Failure.network());
    });

    test('a receive timeout is a timeout failure', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );

      final result = await login();

      expect(result.getLeft().toNullable(), const Failure.timeout());
    });

    test('a reply that is not an object is an unknown failure', () async {
      replyJson(['not', 'an', 'object']);

      final result = await login();

      expect(result.getLeft().toNullable(), isA<UnknownFailure>());
    });

    test('only exception types reach the log', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );

      await login();

      expect(logged, ['Social sign-in failed: NetworkException']);
      expectNothingSecretLogged();
    });
  });

  group('without a push source', () {
    test('the request has no address and nothing breaks', () async {
      repository = SocialAuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        sessionWriter: SessionWriter(
          local: local,
          sessionExpiredNotifier: api.sessionExpired,
          logger: logger,
        ),
        pushAddress: SignInPushAddress(source: null, logger: logger),
        knownMethods: known,
        logger: logger,
      );
      reply('social_login_logged_in_200');

      final result = await login();

      expect(result.getRight().toNullable(), isA<SocialLoginSignedIn>());
      expect(sentBody().containsKey('deviceToken'), isFalse);
    });
  });

  group('completeAccount', () {
    Map<String, Object?> createBody() {
      final index = api.adapter.requests.indexWhere(
        (r) => r.path == ApiEndpoints.authCreate,
      );
      expect(index, isNot(-1), reason: 'no create was sent');
      return jsonDecode(utf8.decode(api.adapter.requestBodies[index]))
          as Map<String, Object?>;
    }

    Future<Either<Failure, CompleteAccountOutcome>> complete({
      SocialProvider provider = SocialProvider.google,
      String email = ' Layla@Example.COM ',
    }) => repository.completeAccount(
      provider: provider,
      idToken: _idToken,
      firstName: ' Layla ',
      lastName: ' Al-Sayed ',
      email: email,
      phoneE164: '+201001234567',
    );

    test('created: the session is saved with hasPassword false, the '
        'provider joins the record, and the address is marked after the '
        '200', () async {
      reply('create_with_token_logged_in_200');

      final result = await complete();

      final outcome = result.getRight().toNullable();
      expect(outcome, isA<AccountCompleted>());
      final session = (outcome! as AccountCompleted).session;
      expect(session.student.hasPassword, isFalse);
      expect(session.userId, '00000000-0000-0000-0000-000000000009');
      verify(() => local.saveSession(session)).called(1);
      verify(() => known.add(session.userId, KnownProvider.google)).called(1);
      expect(order, ['save', 'record']);
      expect(source.events, ['address', 'mark']);
    });

    test('Apple is recorded as Apple', () async {
      reply('create_with_token_logged_in_200');

      await complete(provider: SocialProvider.apple);

      verify(() => known.add(any(), KnownProvider.apple)).called(1);
    });

    test('the body: no password, a lower-cased email that is also the '
        'username, trimmed names, userType 2 and the token and the '
        'address', () async {
      reply('create_with_token_logged_in_200');

      await complete();

      final body = createBody();
      expect(body, {
        'email': 'layla@example.com',
        'userName': 'layla@example.com',
        'firstName': 'Layla',
        'lastName': 'Al-Sayed',
        'phoneNumber': '+201001234567',
        'userType': 2,
        'idToken': _idToken,
        'deviceToken': fakePushAddress,
      });
      expect(body.containsKey('password'), isFalse);
    });

    test('no address: the key is left out and nothing is marked', () async {
      source.address = null;
      reply('create_with_token_logged_in_200');

      await complete();

      expect(createBody().containsKey('deviceToken'), isFalse);
      expect(source.events, ['address']);
    });

    test('phone used: phoneTaken, nothing saved or marked', () async {
      reply('create_with_token_phone_taken_400');

      final result = await complete();

      expect(result.getRight().toNullable(), isA<CompletePhoneTaken>());
      verifyNever(() => local.saveSession(any()));
      verifyNever(() => known.add(any(), any()));
      expect(source.events, ['address']);
    });

    test('email used: emailTaken (003 captured reply)', () async {
      api.adapter.enqueue(authFakeResponse('create_email_taken_400'));

      final result = await complete();

      expect(result.getRight().toNullable(), isA<CompleteEmailTaken>());
      verifyNever(() => local.saveSession(any()));
    });

    test('token refused: refused, nothing saved or marked', () async {
      replyJson({
        'success': false,
        'message': 'Social sign-in failed. Please try again.',
        'data': null,
      }, statusCode: 400);

      final result = await complete();

      expect(result.getRight().toNullable(), isA<CompleteRefused>());
      expect(source.events, ['address']);
    });

    group('already registered', () {
      void registered() => replyJson({
        'success': false,
        'message': 'This social account is already registered.',
        'data': null,
      }, statusCode: 400);

      test('signs in again with the same token and answers as created, '
          'saving the session', () async {
        registered();
        reply('social_login_logged_in_200');

        final result = await complete();

        expect(result.getRight().toNullable(), isA<AccountCompleted>());
        final paths = api.adapter.requests.map((r) => r.path).toList();
        expect(paths, [ApiEndpoints.authCreate, ApiEndpoints.authSocialLogin]);
        expect(sentBody()['idToken'], _idToken);
        verify(() => local.saveSession(any())).called(1);
        verify(() => known.add(any(), KnownProvider.google)).called(1);
      });

      test('a link-needed answer becomes emailTaken', () async {
        registered();
        reply('social_login_link_required_200');

        final result = await complete();

        expect(result.getRight().toNullable(), isA<CompleteEmailTaken>());
      });

      test('a refused answer is refused', () async {
        registered();
        reply('social_login_invalid_token_400');

        final result = await complete();

        expect(result.getRight().toNullable(), isA<CompleteRefused>());
      });

      test('an answer that asks for an account is alreadyRegistered', () async {
        registered();
        reply('social_login_registration_required_200');

        final result = await complete();

        expect(
          result.getRight().toNullable(),
          isA<CompleteAlreadyRegistered>(),
        );
      });

      test('a failure of the second call is a failure', () async {
        registered();
        api.adapter.enqueue(const FakeResponse(statusCode: 500));

        final result = await complete();

        expect(result.getLeft().toNullable(), isA<ServerFailure>());
      });
    });

    test('a 200 that is not a sign-in is refused and logged without its '
        'body', () async {
      reply('social_login_registration_required_200');

      final result = await complete();

      expect(result.getRight().toNullable(), isA<CompleteRefused>());
      verifyNever(() => local.saveSession(any()));
      expect(logged, ['A create reply held no sign-in']);
      expectNothingSecretLogged();
    });

    test('field errors stay a validation failure', () async {
      replyJson({
        'type': 'https://tools.ietf.org/html/rfc9110#section-15.5.1',
        'title': 'One or more validation errors occurred.',
        'status': 400,
        'errors': {
          'PhoneNumber': ['The PhoneNumber field is not a valid phone number.'],
        },
      }, statusCode: 400);

      final result = await complete();

      final failure = result.getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
      expect(
        (failure! as ValidationFailure).messagesFor('phonenumber'),
        isNotEmpty,
      );
    });

    test('another 400 message stays a server failure', () async {
      replyJson({
        'success': false,
        'message': 'Something else',
        'data': null,
      }, statusCode: 400);

      final result = await complete();

      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test(
      'a 500, a lost connection and a timeout are the core failures',
      () async {
        api.adapter.enqueue(const FakeResponse(statusCode: 500));
        expect(
          (await complete()).getLeft().toNullable(),
          isA<ServerFailure>(),
        );
        api.adapter.enqueue(
          const FakeResponse(throwType: DioExceptionType.connectionError),
        );
        expect(
          (await complete()).getLeft().toNullable(),
          const Failure.network(),
        );
        api.adapter.enqueue(
          const FakeResponse(throwType: DioExceptionType.receiveTimeout),
        );
        expect(
          (await complete()).getLeft().toNullable(),
          const Failure.timeout(),
        );
      },
    );

    test('a session that cannot be saved is a cache failure; only types '
        'are logged', () async {
      when(() => local.saveSession(any())).thenThrow(const CacheException());
      reply('create_with_token_logged_in_200');

      final result = await complete();

      expect(result.getLeft().toNullable(), const Failure.cache());
      expect(logged, contains('Complete account failed: CacheException'));
      expectNothingSecretLogged();
      for (final line in logged) {
        expect(line, isNot(contains('layla')));
      }
    });
  });

  group('link', () {
    Map<String, Object?> linkBody() {
      final index = api.adapter.requests.indexWhere(
        (r) => r.path == ApiEndpoints.authSocialLink,
      );
      expect(index, isNot(-1), reason: 'no social-link was sent');
      return jsonDecode(utf8.decode(api.adapter.requestBodies[index]))
          as Map<String, Object?>;
    }

    Future<Either<Failure, LinkOutcome>> link({
      SocialProvider provider = SocialProvider.google,
      String? email,
    }) => repository.link(
      provider: provider,
      idToken: _idToken,
      password: ' pass word ',
      email: email,
    );

    test('linked: the session is saved with hasPassword true, the provider '
        'joins the record, and the address is marked after the 200', () async {
      reply('social_link_logged_in_200');

      final result = await link();

      final outcome = result.getRight().toNullable();
      expect(outcome, isA<LinkSignedIn>());
      final session = (outcome! as LinkSignedIn).session;
      expect(session.student.hasPassword, isTrue);
      verify(() => local.saveSession(session)).called(1);
      verify(() => known.add(session.userId, KnownProvider.google)).called(1);
      expect(order, ['save', 'record']);
      expect(source.events, ['address', 'mark']);
    });

    test('Apple is recorded as Apple', () async {
      reply('social_link_logged_in_200');

      await link(provider: SocialProvider.apple);

      verify(() => known.add(any(), KnownProvider.apple)).called(1);
    });

    test('linking again answers 200 LoggedIn and signs in like a first '
        'link (captured)', () async {
      reply('social_link_already_linked_200');

      final result = await link();

      expect(result.getRight().toNullable(), isA<LinkSignedIn>());
    });

    test('the body: the token, the password as typed and the address; no '
        'email unless given', () async {
      reply('social_link_logged_in_200');

      await link();

      expect(linkBody(), {
        'idToken': _idToken,
        'password': ' pass word ',
        'deviceToken': fakePushAddress,
      });
    });

    test('a typed email is sent trimmed and lower-cased', () async {
      reply('social_link_logged_in_200');

      await link(email: ' Layla@Example.COM ');

      expect(linkBody()['email'], 'layla@example.com');
    });

    test('no bearer is sent: nobody is signed in', () async {
      reply('social_link_logged_in_200');

      await link();

      final request = api.adapter.requests.single;
      expect(request.headers.containsKey('Authorization'), isFalse);
    });

    test('no address: the key is left out and nothing is marked', () async {
      source.address = null;
      reply('social_link_logged_in_200');

      await link();

      expect(linkBody().containsKey('deviceToken'), isFalse);
      expect(source.events, ['address']);
    });

    test('wrong password: wrongPassword, nothing saved, marked or '
        'recorded', () async {
      reply('social_link_wrong_password_400');

      final result = await link();

      expect(result.getRight().toNullable(), isA<LinkWrongPassword>());
      verifyNever(() => local.saveSession(any()));
      verifyNever(() => known.add(any(), any()));
      expect(source.events, ['address']);
    });

    test('an email no account has answers like a wrong password '
        '(captured)', () async {
      reply('social_link_other_email_400');

      final result = await link(email: 'nobody@example.com');

      expect(result.getRight().toNullable(), isA<LinkWrongPassword>());
    });

    test('token refused: refused (captured)', () async {
      reply('social_link_invalid_token_400');

      final result = await link();

      expect(result.getRight().toNullable(), isA<LinkRefused>());
      verifyNever(() => local.saveSession(any()));
    });

    // PROVISIONAL (spec 009 R2): the text is the backend guide's, with no
    // capture, since it needs a third account.
    test(
      'linked to another user: linkedElsewhere (PROVISIONAL text)',
      () async {
        replyJson({
          'success': false,
          'message': 'This social account is already linked to another user.',
          'data': null,
        }, statusCode: 400);

        final result = await link();

        expect(result.getRight().toNullable(), isA<LinkLinkedElsewhere>());
        verifyNever(() => local.saveSession(any()));
        verifyNever(() => known.add(any(), any()));
      },
    );

    test('field errors stay a validation failure, not a wrong password '
        '(captured)', () async {
      reply('social_link_validation_400');

      final result = await link();

      final failure = result.getLeft().toNullable();
      expect(failure, isA<ValidationFailure>());
      expect(
        (failure! as ValidationFailure).messagesFor('password'),
        isNotEmpty,
      );
    });

    test('another 400 message stays a server failure', () async {
      replyJson({
        'success': false,
        'message': 'Something else',
        'data': null,
      }, statusCode: 400);

      final result = await link();

      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test('a 200 that is not a sign-in is refused and logged without its '
        'body', () async {
      reply('social_login_registration_required_200');

      final result = await link();

      expect(result.getRight().toNullable(), isA<LinkRefused>());
      verifyNever(() => local.saveSession(any()));
      expect(logged, ['A link reply held no sign-in']);
      expectNothingSecretLogged();
    });

    test(
      'a 500, a lost connection and a timeout are the core failures',
      () async {
        api.adapter.enqueue(const FakeResponse(statusCode: 500));
        expect((await link()).getLeft().toNullable(), isA<ServerFailure>());
        api.adapter.enqueue(
          const FakeResponse(throwType: DioExceptionType.connectionError),
        );
        expect((await link()).getLeft().toNullable(), const Failure.network());
        api.adapter.enqueue(
          const FakeResponse(throwType: DioExceptionType.receiveTimeout),
        );
        expect((await link()).getLeft().toNullable(), const Failure.timeout());
      },
    );

    test('a session that cannot be saved is a cache failure; only types '
        'are logged', () async {
      when(() => local.saveSession(any())).thenThrow(const CacheException());
      reply('social_link_logged_in_200');

      final result = await link();

      expect(result.getLeft().toNullable(), const Failure.cache());
      expect(logged, contains('Link failed: CacheException'));
      expectNothingSecretLogged();
      for (final line in logged) {
        expect(line, isNot(contains('pass word')));
      }
    });
  });

  // PROVISIONAL (spec 009 R2, Connect with a session): the bearer variant is
  // not captured. These tests pin the mapping the app builds on the
  // captured `social-link` replies; they are checked on the device.
  group('connect', () {
    const fixtureUserId = '00000000-0000-0000-0000-000000000009';
    const ownToken = 'own.session.token';
    final ownSession = Session(
      token: ownToken,
      userId: fixtureUserId,
      expiresAt: DateTime.utc(2100),
      student: const Student(
        firstName: 'Test',
        lastName: 'Student',
        email: 'Student@Example.com',
        userId: fixtureUserId,
      ),
    );

    setUp(() => when(local.readSession).thenAnswer((_) async => ownSession));

    Map<String, Object?> connectBody() {
      final index = api.adapter.requests.indexWhere(
        (r) => r.path == ApiEndpoints.authSocialLink,
      );
      expect(index, isNot(-1), reason: 'no social-link was sent');
      return jsonDecode(utf8.decode(api.adapter.requestBodies[index]))
          as Map<String, Object?>;
    }

    Future<Either<Failure, LinkOutcome>> connect({
      SocialProvider provider = SocialProvider.google,
      String? providerEmail,
    }) => repository.connect(
      provider: provider,
      idToken: _idToken,
      password: ' pass word ',
      providerEmail: providerEmail,
    );

    test('connected: the session is replaced, the provider joins the record '
        'and no push address is sent or marked', () async {
      reply('social_link_logged_in_200');

      final result = await connect();

      final outcome = result.getRight().toNullable();
      expect(outcome, isA<LinkSignedIn>());
      final session = (outcome! as LinkSignedIn).session;
      verify(() => local.saveSession(session)).called(1);
      verify(() => known.add(fixtureUserId, KnownProvider.google)).called(1);
      expect(order, ['save', 'record']);
      expect(source.events, isEmpty);
      expect(connectBody().containsKey('deviceToken'), isFalse);
    });

    test("the session's token is the bearer", () async {
      reply('social_link_logged_in_200');

      await connect();

      expect(
        api.adapter.requests.single.headers['Authorization'],
        'Bearer $ownToken',
      );
    });

    test('Apple is recorded as Apple', () async {
      reply('social_link_logged_in_200');

      await connect(provider: SocialProvider.apple);

      verify(() => known.add(any(), KnownProvider.apple)).called(1);
    });

    test("the body: token and password as typed, and the account's own "
        'email lower-cased when the provider shared none', () async {
      reply('social_link_logged_in_200');

      await connect();

      expect(connectBody(), {
        'idToken': _idToken,
        'password': ' pass word ',
        'email': 'student@example.com',
      });
    });

    test("the account's email is sent when the provider's differs", () async {
      reply('social_link_logged_in_200');

      await connect(providerEmail: 'someone.else@gmail.com');

      expect(connectBody()['email'], 'student@example.com');
    });

    test("no email is sent when the provider's is the account's own, in any "
        'case (the captured shape)', () async {
      reply('social_link_logged_in_200');

      await connect(providerEmail: ' STUDENT@example.com ');

      expect(connectBody().containsKey('email'), isFalse);
    });

    test('a repeated link answers 200 LoggedIn and connects like a first '
        'one (captured for the other variant)', () async {
      reply('social_link_already_linked_200');

      final result = await connect();

      expect(result.getRight().toNullable(), isA<LinkSignedIn>());
    });

    test('wrong password: wrongPassword, nothing saved or recorded', () async {
      reply('social_link_wrong_password_400');

      final result = await connect();

      expect(result.getRight().toNullable(), isA<LinkWrongPassword>());
      verifyNever(() => local.saveSession(any()));
      verifyNever(() => known.add(any(), any()));
    });

    test('token refused: refused', () async {
      reply('social_link_invalid_token_400');

      expect(
        (await connect()).getRight().toNullable(),
        isA<LinkRefused>(),
      );
    });

    // PROVISIONAL (spec 009 R2): the wording is the backend guide's.
    test('linked to another user: linkedElsewhere, nothing changes', () async {
      replyJson({
        'success': false,
        'message': 'This social account is already linked to another user.',
        'data': null,
      }, statusCode: 400);

      final result = await connect();

      expect(result.getRight().toNullable(), isA<LinkLinkedElsewhere>());
      verifyNever(() => local.saveSession(any()));
      verifyNever(() => known.add(any(), any()));
    });

    // PROVISIONAL (spec 009 R2): a guess at how the server says "already
    // this account's".
    test('already linked to this account: alreadyLinked, and the record '
        'learns the provider', () async {
      replyJson({
        'success': false,
        'message': 'This social account is already linked.',
        'data': null,
      }, statusCode: 400);

      final result = await connect();

      expect(result.getRight().toNullable(), isA<LinkAlreadyLinked>());
      verifyNever(() => local.saveSession(any()));
      verify(() => known.add(fixtureUserId, KnownProvider.google)).called(1);
    });

    test('"already linked" does not mean alreadyLinked for the sign-in '
        'variant', () async {
      replyJson({
        'success': false,
        'message': 'This social account is already linked.',
        'data': null,
      }, statusCode: 400);

      final result = await repository.link(
        provider: SocialProvider.google,
        idToken: _idToken,
        password: 'x',
      );

      expect(result.getLeft().toNullable(), isA<ServerFailure>());
    });

    test('a reply for another user is never saved: linkedElsewhere '
        '(PROVISIONAL guard)', () async {
      when(local.readSession).thenAnswer(
        (_) async => Session(
          token: ownToken,
          userId: '00000000-0000-0000-0000-0000000000aa',
          expiresAt: DateTime.utc(2100),
          student: ownSession.student,
        ),
      );
      reply('social_link_logged_in_200');

      final result = await connect();

      expect(result.getRight().toNullable(), isA<LinkLinkedElsewhere>());
      verifyNever(() => local.saveSession(any()));
      verifyNever(() => known.add(any(), any()));
      expect(logged, ['A connect reply was for another account']);
    });

    test('a 200 that is not a sign-in is refused and logged without its '
        'body', () async {
      reply('social_login_registration_required_200');

      final result = await connect();

      expect(result.getRight().toNullable(), isA<LinkRefused>());
      verifyNever(() => local.saveSession(any()));
      expect(logged, ['A connect reply held no sign-in']);
      expectNothingSecretLogged();
    });

    test('field errors stay a validation failure', () async {
      reply('social_link_validation_400');

      expect(
        (await connect()).getLeft().toNullable(),
        isA<ValidationFailure>(),
      );
    });

    test('no stored session: unauthorized, nothing is sent', () async {
      when(local.readSession).thenAnswer((_) async => null);

      final result = await connect();

      expect(result.getLeft().toNullable(), const Failure.unauthorized());
      expect(api.adapter.requests, isEmpty);
    });

    test(
      'a session with an empty token: unauthorized, nothing is sent',
      () async {
        when(local.readSession).thenAnswer(
          (_) async => Session(
            token: '',
            userId: fixtureUserId,
            expiresAt: null,
            student: ownSession.student,
          ),
        );

        final result = await connect();

        expect(result.getLeft().toNullable(), const Failure.unauthorized());
        expect(api.adapter.requests, isEmpty);
      },
    );

    test(
      'a 500, a lost connection and a timeout are the core failures',
      () async {
        api.adapter.enqueue(const FakeResponse(statusCode: 500));
        expect((await connect()).getLeft().toNullable(), isA<ServerFailure>());
        api.adapter.enqueue(
          const FakeResponse(throwType: DioExceptionType.connectionError),
        );
        expect(
          (await connect()).getLeft().toNullable(),
          const Failure.network(),
        );
        api.adapter.enqueue(
          const FakeResponse(throwType: DioExceptionType.receiveTimeout),
        );
        expect(
          (await connect()).getLeft().toNullable(),
          const Failure.timeout(),
        );
      },
    );

    test('a session that cannot be saved is a cache failure; only types are '
        'logged', () async {
      when(() => local.saveSession(any())).thenThrow(const CacheException());
      reply('social_link_logged_in_200');

      final result = await connect();

      expect(result.getLeft().toNullable(), const Failure.cache());
      expect(logged, contains('Connect failed: CacheException'));
      expectNothingSecretLogged();
      for (final line in logged) {
        expect(line, isNot(contains('pass word')));
        expect(line, isNot(contains(ownToken)));
      }
    });

    test(
      'an unreadable session store is a failure, logged by type only',
      () async {
        when(local.readSession).thenThrow(const CacheException());

        final result = await connect();

        expect(result.getLeft().toNullable(), const Failure.cache());
        expect(api.adapter.requests, isEmpty);
      },
    );
  });
}
