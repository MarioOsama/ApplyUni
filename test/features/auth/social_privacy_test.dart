import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/core/auth/firebase_social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/remove_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_link_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/data/repositories/session_writer.dart';
import 'package:apply_uni_app/features/auth/data/repositories/sign_in_push_address.dart';
import 'package:apply_uni_app/features/auth/data/repositories/social_auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/complete_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/get_pending_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/link_social_account_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_social_link_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:apply_uni_app/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:apply_uni_app/features/contact/data/models/contact_request_model.dart';
import 'package:apply_uni_app/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/usecases/send_contact_message_usecase.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_cubit.dart';
import 'package:apply_uni_app/features/contact/presentation/bloc/contact_draft_store.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connect_password_input.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_profile.dart';
import '../../helpers/fake_push_address_source.dart';
import '../../helpers/fake_social_auth_service.dart';
import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';
import '../contact/contact_test_setup.dart';
import 'auth_api_harness.dart';
import 'auth_bloc_setup.dart';
import 'auth_samples.dart';
import 'data/repositories/known_methods_mock.dart';
import 'delete_account_test_setup.dart';

// The privacy audit of spec 009 (FR-037, research R19), in the style of spec
// 008's. Each sentinel is distinctive and has the shape of nothing the
// redactor masks by pattern (no run of 8 digits, no JWT), so finding one in
// a line can only mean it leaked, and a pass is not the redactor catching it
// by luck. Each story adds its cases here.
const String _token = 'Zq-idtoken-sentinel-Kw';
const String _session = 'Zq-session-sentinel-Kw';
const String _password = 'Zq-Pass-sentinel-Kw';
const String _firstName = 'Zq-first-sentinel-Kw';
const String _lastName = 'Zq-last-sentinel-Kw';
const String _mail = 'zq.sentinel.student@example.com';
const String _phone = '+Zq-phone-sentinel-Kw';
const String _message = 'Zq-message-sentinel-Kw';
const String _push = 'cSntnlAddr:APA91bQz-sentinel_x7k';
const String _code = 'Zq-apple-code-sentinel-Kw';

const List<String> _sentinels = [
  _token,
  _session,
  _password,
  _firstName,
  _lastName,
  _mail,
  _phone,
  _message,
  _push,
  _code,
];

class _MockCleaner extends Mock implements UserDataCleaner {}

class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);

  String get text => lines.join('\n');
}

void expectNoSentinel(String text, {String? reason}) {
  for (final sentinel in _sentinels) {
    expect(text, isNot(contains(sentinel)), reason: reason ?? sentinel);
  }
}

/// A `LoggedIn` reply whose every personal value is a sentinel.
Map<String, Object?> _loggedInData() => {
  'status': 'LoggedIn',
  'provider': 'google.com',
  'login': {
    'token': _session,
    'expiration': '2100-01-02T00:00:00Z',
    'user': {
      'id': '00000000-0000-0000-0000-000000000009',
      'role': 'Client',
      'firstName': _firstName,
      'lastName': _lastName,
      'email': _mail,
      'phoneNumber': _phone,
    },
    'hasPassword': false,
  },
  'email': null,
  'firstName': null,
  'lastName': null,
};

/// A reply that asks for an account or a link: the hints are the sentinels.
Map<String, Object?> _hintsData(String status) => {
  'status': status,
  'provider': 'google.com',
  'login': null,
  'email': _mail,
  'firstName': _firstName,
  'lastName': _lastName,
};

FakeResponse _envelope(Object? data, {String message = _message}) =>
    FakeResponse.json({'success': true, 'message': message, 'data': data});

/// A Google plugin that always hands out a token, or fails as [fail] says.
class _FixedGoogle implements GoogleSignInAdapter {
  _FixedGoogle({this.fail});

  /// Throws, when set.
  final void Function()? fail;

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> authenticate() async {
    fail?.call();
    return 'google-token';
  }

  @override
  Future<void> signOut() async {}
}

/// A Firebase plugin whose Google sign-in fails as [fail] says.
class _ThrowingFirebase implements FirebaseAuthAdapter {
  _ThrowingFirebase({this.fail});

  /// Throws, when set.
  final void Function()? fail;

  @override
  Future<FirebaseSignInResult> signInWithGoogle(String googleIdToken) async {
    fail?.call();
    return const FirebaseSignInResult(idToken: _token);
  }

  @override
  Future<FirebaseSignInResult> signInWithApple() async =>
      const FirebaseSignInResult(idToken: _token);

  @override
  Future<void> revokeApple(String authorizationCode) async {}

  @override
  Future<void> deleteCurrentUser() async {}

  @override
  Future<void> signOut() async {}
}

void main() {
  group('toString shows no token, password, name, email, phone or message', () {
    final loggedIn = SocialLoginResponseModel.fromJson(_loggedInData());

    final shown = <String, Object>{
      'SocialLoginRequestModel': const SocialLoginRequestModel(
        idToken: _token,
        deviceToken: _push,
      ),
      'SocialLinkRequestModel': const SocialLinkRequestModel(
        idToken: _token,
        password: _password,
        email: _mail,
        deviceToken: _push,
      ),
      'RemoveAccountRequestModel.password':
          const RemoveAccountRequestModel.password(_password),
      'RemoveAccountRequestModel.idToken':
          const RemoveAccountRequestModel.idToken(_token),
      'CreateAccountRequestModel (token)':
          CreateAccountRequestModel.withIdToken(
            email: _mail,
            firstName: _firstName,
            lastName: _lastName,
            phoneNumber: _phone,
            idToken: _token,
            deviceToken: _push,
          ),
      'CreateAccountRequestModel (password)': const CreateAccountRequestModel(
        email: _mail,
        userName: _mail,
        firstName: _firstName,
        lastName: _lastName,
        phoneNumber: _phone,
        password: _password,
      ),
      'SocialLoginResponseModel (LoggedIn)': loggedIn,
      'SocialLoginResponseModel (hints)': SocialLoginResponseModel.fromJson(
        _hintsData('RegistrationRequired'),
      ),
      'nested LoginResponseModel': loggedIn.login!,
      'nested LoginUserModel': loggedIn.login!.user,
      'Student (hasPassword false)': const Student(
        firstName: _firstName,
        lastName: _lastName,
        email: _mail,
        phoneNumber: _phone,
        userId: '00000000-0000-0000-0000-000000000009',
        hasPassword: false,
      ),
      'ProviderHints': const ProviderHints(
        firstName: _firstName,
        lastName: _lastName,
        email: _mail,
      ),
      'SocialSignedIn': const SocialSignedIn(
        provider: SocialProvider.google,
        idToken: _token,
        hints: ProviderHints(
          firstName: _firstName,
          lastName: _lastName,
          email: _mail,
        ),
        appleAuthorizationCode: _code,
      ),
      'SocialFailed': const SocialFailed(SocialFailureReason.network),
      'PendingNeedsLink': const PendingNeedsLink(_mail),
      'PendingSocialSignIn': const PendingSocialSignIn(
        provider: SocialProvider.apple,
        idToken: _token,
        outcome: PendingNeedsLink(_mail),
        hints: ProviderHints(
          firstName: _firstName,
          lastName: _lastName,
          email: _mail,
        ),
        returnTo: '/applications?name=$_firstName',
        appleAuthorizationCode: _code,
      ),
    };

    for (final MapEntry(:key, :value) in shown.entries) {
      test(key, () {
        expectNoSentinel(value.toString());
        // String interpolation reaches the same text.
        expectNoSentinel('$value');
      });
    }

    test('the response model still says which status it holds', () {
      expect(loggedIn.toString(), contains('loggedIn'));
    });
  });

  group('the logging interceptor, on the real data source', () {
    late _Recorder recorder;
    late AuthApiHarness api;
    late AuthRemoteDataSource remote;

    setUp(() {
      recorder = _Recorder();
      api = AuthApiHarness(
        logger: AppLogger(redactor: const Redactor(), output: recorder),
      );
      remote = AuthRemoteDataSource(api.client);
    });

    tearDown(() => api.dispose());

    // The request really carried the sentinels (so the audit is not
    // vacuous), and the log line says `<hidden>` for its body.
    void expectBodyHidden(String path, List<String> carried) {
      final sent = utf8.decode(api.adapter.requestBodies.single);
      for (final value in carried) {
        expect(sent, contains(value), reason: 'the request carried $value');
      }
      expectNoSentinel(recorder.text);
      expect(recorder.text, contains(path));
      expect(recorder.text, contains('body: <hidden>'));
    }

    test('social-login: the token and the push address stay out', () async {
      api.adapter.enqueue(_envelope(_loggedInData()));

      final reply = await remote.socialLogin(
        const SocialLoginRequestModel(idToken: _token, deviceToken: _push),
      );

      expect(reply.login, isNotNull, reason: 'the reply was really read');
      expectBodyHidden(ApiEndpoints.authSocialLogin, [_token, _push]);
    });

    test('social-login: a reply that asks for a link keeps the hints out of '
        'the log', () async {
      api.adapter.enqueue(_envelope(_hintsData('LinkRequired')));

      final reply = await remote.socialLogin(
        const SocialLoginRequestModel(idToken: _token),
      );

      expect(reply.email, _mail, reason: 'the reply was really read');
      expectBodyHidden(ApiEndpoints.authSocialLogin, [_token]);
    });

    test('social-link: the token, the password and the typed email stay '
        'out, bearer or not', () async {
      api.adapter.enqueue(_envelope(_loggedInData()));

      await remote.socialLink(
        const SocialLinkRequestModel(
          idToken: _token,
          password: _password,
          email: _mail,
          deviceToken: _push,
        ),
        bearer: _session,
      );

      expectBodyHidden(ApiEndpoints.authSocialLink, [
        _token,
        _password,
        _mail,
        _push,
      ]);
    });

    test('create with a token: the names, email, phone and token stay '
        'out', () async {
      api.adapter.enqueue(_envelope(_loggedInData()));

      await remote.createWithToken(
        CreateAccountRequestModel.withIdToken(
          email: _mail,
          firstName: _firstName,
          lastName: _lastName,
          phoneNumber: _phone,
          idToken: _token,
          deviceToken: _push,
        ),
      );

      expectBodyHidden(ApiEndpoints.authCreate, [
        _token,
        _mail,
        _firstName,
        _lastName,
        _phone,
        _push,
      ]);
    });

    test('create with a password: the password stays out too', () async {
      api.adapter.enqueue(
        _envelope({'id': 'x', 'userName': _mail, 'email': _mail}),
      );

      await remote.create(
        const CreateAccountRequestModel(
          email: _mail,
          userName: _mail,
          firstName: _firstName,
          lastName: _lastName,
          phoneNumber: _phone,
          password: _password,
        ),
      );

      expectBodyHidden(ApiEndpoints.authCreate, [_password, _mail, _phone]);
    });

    for (final (label, request, carried) in const [
      (
        'password',
        RemoveAccountRequestModel.password(_password),
        [_password],
      ),
      ('token', RemoveAccountRequestModel.idToken(_token), [_token]),
    ]) {
      test('remove-account with a $label: the proof and the session token '
          'stay out', () async {
        api.adapter.enqueue(_envelope(true));

        await remote.removeAccount(request, _session);

        expectBodyHidden(ApiEndpoints.authRemoveAccount, carried);
      });
    }

    test(
      'a refusal logs the status, never the server text or the body',
      () async {
        api.adapter.enqueue(
          FakeResponse.json({
            'success': false,
            'message': _message,
            'data': null,
          }, statusCode: 400),
        );

        await expectLater(
          remote.socialLink(
            const SocialLinkRequestModel(idToken: _token, password: _password),
          ),
          throwsA(anything),
        );

        expectNoSentinel(recorder.text);
        expect(recorder.text, contains(ApiEndpoints.authSocialLink));
      },
    );
  });

  group('the server `message` is masked even when a reply is logged', () {
    test('Redactor masks the exact key and nothing near it', () {
      const redactor = Redactor();

      final text = '${redactor.redact({'message': _message})}';

      expect(text, isNot(contains(_message)));
    });
  });

  group('US1, a provider sign-in on the real stack', () {
    late _Recorder recorder;
    late AppLogger logger;
    late AuthApiHarness api;
    late MockAuthLocalDataSource local;
    late MockKnownSignInMethodsRepository known;
    late MockGetConnectivityStatusUseCase connectivity;
    late SocialSignInSession pending;

    setUpAll(() {
      registerFallbackValue(const NoParams());
      registerFallbackValue(sampleSession);
    });

    setUp(() {
      recorder = _Recorder();
      logger = AppLogger(redactor: const Redactor(), output: recorder);
      api = AuthApiHarness(logger: logger);
      local = MockAuthLocalDataSource();
      known = MockKnownSignInMethodsRepository();
      connectivity = MockGetConnectivityStatusUseCase();
      pending = SocialSignInSession();
      registerFallbackValue(KnownProvider.google);
      when(
        () => connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      when(() => local.saveSession(any())).thenAnswer((_) async {});
      when(() => known.add(any(), any())).thenAnswer(
        (_) async => const Right(unit),
      );
    });

    tearDown(() => api.dispose());

    /// The cubit a screen reads, over the real use case, repository and
    /// remote, with [service] as the provider.
    SocialSignInCubit cubitOver(SocialAuthService service) {
      final repository = SocialAuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        sessionWriter: SessionWriter(
          local: local,
          sessionExpiredNotifier: api.sessionExpired,
          logger: logger,
        ),
        pushAddress: SignInPushAddress(
          source: FakePushAddressSource()..address = _push,
          logger: logger,
        ),
        knownMethods: known,
        logger: logger,
      );
      return SocialSignInCubit(
        signIn: SocialSignInUseCase(
          service,
          repository,
          quietAuthPreferences(),
          pending,
        ),
        getConnectivity: connectivity,
      );
    }

    FakeSocialAuthService providerWithSentinels() =>
        FakeSocialAuthService()..queueSignedIn(
          idToken: _token,
          hints: const ProviderHints(
            firstName: _firstName,
            lastName: _lastName,
            email: _mail,
          ),
          appleAuthorizationCode: _code,
        );

    /// Runs one sign-in and returns the text of every state it went through.
    Future<String> statesOf(SocialSignInCubit cubit) async {
      final seen = <String>[];
      final subscription = cubit.stream.listen((s) => seen.add('$s'));
      await cubit.signIn(
        SocialProvider.google,
        returnTo: '/applications?name=$_firstName',
      );
      await subscription.cancel();
      return seen.join('\n');
    }

    test('signed in: the social-login body, the states and the log hold no '
        'token, name, email, phone or message', () async {
      api.adapter.enqueue(_envelope(_loggedInData()));
      final cubit = cubitOver(providerWithSentinels());
      addTearDown(cubit.close);

      final states = await statesOf(cubit);

      expect(cubit.state, isA<SocialSignInDone>(), reason: 'it signed in');
      final sent = utf8.decode(api.adapter.requestBodies.single);
      expect(sent, contains(_token), reason: 'the request carried the token');
      expect(sent, contains(_push));
      expectNoSentinel(states, reason: 'states');
      expectNoSentinel(recorder.text, reason: 'log');
      expect(recorder.text, contains(ApiEndpoints.authSocialLogin));
      expect(recorder.text, contains('body: <hidden>'));
      verify(() => local.saveSession(any())).called(1);
    });

    for (final status in ['RegistrationRequired', 'LinkRequired']) {
      test('$status: the pending sign-in, the states and the log hold no '
          'token, name or email', () async {
        api.adapter.enqueue(_envelope(_hintsData(status)));
        final cubit = cubitOver(providerWithSentinels());
        addTearDown(cubit.close);

        final states = await statesOf(cubit);

        expect(cubit.state, isA<SocialSignInPending>());
        final held = pending.peek();
        expect(held, isNotNull, reason: 'the sign-in waits for the student');
        expectNoSentinel('$held', reason: 'pending sign-in');
        expectNoSentinel('$pending', reason: 'holder');
        expectNoSentinel(states, reason: 'states');
        expectNoSentinel(recorder.text, reason: 'log');
        expect(recorder.text, contains('body: <hidden>'));
      });
    }

    test('refused: the server message and the token stay out of the states '
        'and the log', () async {
      api.adapter.enqueue(
        FakeResponse.json({
          'success': false,
          'message': _message,
          'data': null,
        }, statusCode: 400),
      );
      final cubit = cubitOver(providerWithSentinels());
      addTearDown(cubit.close);

      final states = await statesOf(cubit);

      expect(cubit.state, isA<SocialSignInErrored>());
      expectNoSentinel(states, reason: 'states');
      expectNoSentinel(recorder.text, reason: 'log');
    });

    test('a Firebase failure is logged as its code only, and the screen '
        'sees no text from it', () async {
      final firebase = _ThrowingFirebase(
        fail: () => throw const SocialProviderException(
          SocialErrorSource.firebase,
          'account-exists-with-different-credential',
        ),
      );
      final cubit = cubitOver(
        FirebaseSocialAuthService(
          logger: logger,
          google: _FixedGoogle(),
          firebase: firebase,
        ),
      );
      addTearDown(cubit.close);

      final states = await statesOf(cubit);

      expect(
        cubit.state,
        isA<SocialSignInErrored>().having(
          (e) => e.reason,
          'reason',
          SocialSignInError.otherAccountExists,
        ),
      );
      expect(
        recorder.text,
        contains('account-exists-with-different-credential'),
      );
      expect(api.adapter.requestBodies, isEmpty, reason: 'nothing was sent');
      expectNoSentinel(states, reason: 'states');
      expectNoSentinel(recorder.text, reason: 'log');
    });

    test('an unexpected provider error is logged by its type, never its '
        'message', () async {
      final cubit = cubitOver(
        FirebaseSocialAuthService(
          logger: logger,
          google: _FixedGoogle(
            fail: () =>
                throw StateError('$_mail $_token $_firstName $_message'),
          ),
          firebase: _ThrowingFirebase(),
        ),
      );
      addTearDown(cubit.close);

      final states = await statesOf(cubit);

      expect(cubit.state, isA<SocialSignInErrored>());
      expect(recorder.text, contains('StateError'));
      expectNoSentinel(states, reason: 'states');
      expectNoSentinel(recorder.text, reason: 'log');
    });

    test('every state of the cubit prints without the session or the '
        'token', () {
      final session = LoginResponseModel.fromJson(
        Map<String, dynamic>.from(_loggedInData()['login']! as Map),
      );
      for (final state in <SocialSignInState>[
        const SocialSignInState.idle(),
        const SocialSignInState.inProgress(SocialProvider.apple),
        const SocialSignInState.disabled(),
        const SocialSignInState.pending(SocialPendingStep.linkAccount),
        const SocialSignInState.error(
          SocialSignInError.otherAccountExists,
          provider: SocialProvider.google,
          otherMethod: SocialProvider.apple,
        ),
      ]) {
        expectNoSentinel('$state', reason: '$state');
      }
      expectNoSentinel(session.toString());
    });
  });

  group('US2, Complete your account on the real stack', () {
    // The phone a student types: a number can't hold a letter sentinel, so
    // this one is checked on its own.
    const typedPhone = '1001234567';

    late _Recorder recorder;
    late AppLogger logger;
    late AuthApiHarness api;
    late MockAuthLocalDataSource local;
    late MockKnownSignInMethodsRepository known;
    late MockGetConnectivityStatusUseCase connectivity;
    late MockLoadCountriesUseCase countries;
    late SocialSignInSession pending;
    late FakeSocialAuthService service;

    setUpAll(() {
      registerFallbackValue(const NoParams());
      registerFallbackValue(sampleSession);
      registerFallbackValue(KnownProvider.google);
    });

    setUp(() {
      recorder = _Recorder();
      logger = AppLogger(redactor: const Redactor(), output: recorder);
      api = AuthApiHarness(logger: logger);
      local = MockAuthLocalDataSource();
      known = MockKnownSignInMethodsRepository();
      connectivity = MockGetConnectivityStatusUseCase();
      countries = MockLoadCountriesUseCase();
      pending = SocialSignInSession()
        ..set(
          const PendingSocialSignIn(
            provider: SocialProvider.google,
            idToken: _token,
            outcome: PendingNeedsAccount(),
            hints: ProviderHints(
              firstName: _firstName,
              lastName: _lastName,
              email: _mail,
            ),
            returnTo: '/applications?name=$_firstName',
          ),
        );
      service = FakeSocialAuthService();
      when(
        () => connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      when(
        () => countries(any()),
      ).thenAnswer((_) async => const Left(Failure.unknown()));
      when(() => local.saveSession(any())).thenAnswer((_) async {});
      when(
        () => known.add(any(), any()),
      ).thenAnswer((_) async => const Right(unit));
    });

    tearDown(() => api.dispose());

    /// The cubit the page reads, over the real use cases, repository and
    /// remote.
    CompleteAccountCubit makeCubit() {
      final repository = SocialAuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        sessionWriter: SessionWriter(
          local: local,
          sessionExpiredNotifier: api.sessionExpired,
          logger: logger,
        ),
        pushAddress: SignInPushAddress(
          source: FakePushAddressSource()..address = _push,
          logger: logger,
        ),
        knownMethods: known,
        logger: logger,
      );
      final preferences = quietAuthPreferences();
      return CompleteAccountCubit(
        getPending: GetPendingSocialSignInUseCase(pending),
        completeAccount: CompleteSocialAccountUseCase(
          repository,
          preferences,
          pending,
          service,
        ),
        signIn: SocialSignInUseCase(service, repository, preferences, pending),
        discard: DiscardSocialSignInUseCase(pending, service),
        startLink: StartSocialLinkUseCase(pending),
        getConnectivity: connectivity,
        loadCountries: countries,
      );
    }

    /// Fills the form as a student does and submits, returning the text of
    /// every state it went through.
    Future<(CompleteAccountCubit, String)> submitted() async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await cubit.init();
      final seen = <String>['${cubit.state}'];
      final subscription = cubit.stream.listen((s) => seen.add('$s'));
      cubit
        ..firstNameChanged(_firstName)
        ..lastNameChanged(_lastName)
        ..phoneChanged(typedPhone);
      await cubit.submit();
      await subscription.cancel();
      return (cubit, seen.join('\n'));
    }

    void expectClean(String text, String reason) {
      expectNoSentinel(text, reason: reason);
      expect(text, isNot(contains(typedPhone)), reason: '$reason: phone');
    }

    test('created: the create-with-token body, the states and the log hold '
        'no token, name, email, phone or message', () async {
      api.adapter.enqueue(_envelope(_loggedInData()));

      final (cubit, states) = await submitted();

      expect(cubit.state.exit, CompleteAccountExit.created);
      final sent = utf8.decode(api.adapter.requestBodies.single);
      expect(sent, contains(_token), reason: 'the request carried the token');
      expect(sent, contains(_firstName));
      expect(sent, isNot(contains('password')), reason: 'no password');
      expectClean(states, 'states');
      expectClean(recorder.text, 'log');
      expect(recorder.text, contains(ApiEndpoints.authCreate));
      expect(recorder.text, contains('body: <hidden>'));
      expect(pending.peek(), isNull, reason: 'the token is dropped');
      verify(() => local.saveSession(any())).called(1);
    });

    for (final (label, message) in [
      ('phone taken', 'User with this phone number already exists. $_message'),
      ('email taken', 'User with this email already exists. $_message'),
      ('refused', 'Social sign-in failed. $_message'),
    ]) {
      test('$label: the server message and the values stay out of the '
          'states, the pending sign-in and the log', () async {
        api.adapter.enqueue(
          FakeResponse.json({
            'success': false,
            'message': message,
            'data': null,
          }, statusCode: 400),
        );

        final (cubit, states) = await submitted();

        expect(cubit.state.exit, isNot(CompleteAccountExit.created));
        expectClean(states, 'states');
        expectClean(recorder.text, 'log');
        expectClean('${pending.peek()}', 'pending sign-in');
        expectClean('$pending', 'holder');
        expectClean('${cubit.state}', 'final state');
        verifyNever(() => local.saveSession(any()));
      });
    }

    test('a general failure shows no server text and logs no values', () async {
      api.adapter.enqueue(
        FakeResponse.json({
          'success': false,
          'message': _message,
          'data': null,
        }, statusCode: 500),
      );

      final (cubit, states) = await submitted();

      expect(cubit.state.generalError, CompleteAccountError.server);
      expectClean(states, 'states');
      expectClean(recorder.text, 'log');
    });

    test('the params, the use case and the cubit print without the form', () {
      const params = CompleteSocialAccountParams(
        firstName: _firstName,
        lastName: _lastName,
        phoneE164: '+20$typedPhone',
        email: _mail,
      );
      expectClean('$params', 'params');

      final c = makeCubit();
      addTearDown(c.close);
      expectClean('$c', 'cubit');
      expectClean('${c.state}', 'state');
    });
  });

  group('US3, Link account on the real stack', () {
    late _Recorder recorder;
    late AppLogger logger;
    late AuthApiHarness api;
    late MockAuthLocalDataSource local;
    late MockKnownSignInMethodsRepository known;
    late MockGetConnectivityStatusUseCase connectivity;
    late MockAuthPreferencesRepository preferences;
    late MockGetSignInAttemptsUseCase attempts;
    late SocialSignInSession pending;
    late FakeSocialAuthService service;
    late FakeTicker ticker;

    setUpAll(() {
      registerFallbackValue(const NoParams());
      registerFallbackValue(sampleSession);
      registerFallbackValue(KnownProvider.google);
      registerFallbackValue(DateTime(2026));
    });

    setUp(() {
      recorder = _Recorder();
      logger = AppLogger(redactor: const Redactor(), output: recorder);
      api = AuthApiHarness(logger: logger);
      local = MockAuthLocalDataSource();
      known = MockKnownSignInMethodsRepository();
      connectivity = MockGetConnectivityStatusUseCase();
      attempts = MockGetSignInAttemptsUseCase();
      ticker = FakeTicker();
      preferences = quietAuthPreferences();
      when(
        () => preferences.recordFailure(any()),
      ).thenAnswer((_) async => SignInAttempts.none);
      when(preferences.clearAttempts).thenAnswer((_) async {});
      when(
        () => attempts(any()),
      ).thenAnswer((_) async => const Right(SignInAttempts.none));
      pending = SocialSignInSession()
        ..set(
          const PendingSocialSignIn(
            provider: SocialProvider.google,
            idToken: _token,
            outcome: PendingNeedsLink(_mail),
            hints: ProviderHints(
              firstName: _firstName,
              lastName: _lastName,
              email: _mail,
            ),
            returnTo: '/applications?name=$_firstName',
          ),
        );
      service = FakeSocialAuthService();
      when(
        () => connectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
      when(() => local.saveSession(any())).thenAnswer((_) async {});
      when(
        () => known.add(any(), any()),
      ).thenAnswer((_) async => const Right(unit));
    });

    tearDown(() => api.dispose());

    /// The cubit the page reads, over the real use cases, repository and
    /// remote. [existing] is Link your existing account's.
    LinkFormCubit makeCubit({bool existing = false}) {
      final repository = SocialAuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        sessionWriter: SessionWriter(
          local: local,
          sessionExpiredNotifier: api.sessionExpired,
          logger: logger,
        ),
        pushAddress: SignInPushAddress(
          source: FakePushAddressSource()..address = _push,
          logger: logger,
        ),
        knownMethods: known,
        logger: logger,
      );
      final link = LinkSocialAccountUseCase(
        repository,
        preferences,
        pending,
        service,
        now: () => DateTime.utc(2026, 12, 10),
      );
      final signIn = SocialSignInUseCase(
        service,
        repository,
        preferences,
        pending,
      );
      final discard = DiscardSocialSignInUseCase(pending, service);
      final getPending = GetPendingSocialSignInUseCase(pending);
      final getAttempts = attempts;
      return existing
          ? LinkExistingCubit(
              getPending: getPending,
              link: link,
              signIn: signIn,
              discard: discard,
              getAttempts: getAttempts,
              getConnectivity: connectivity,
              ticker: ticker,
              now: () => DateTime.utc(2026, 12, 10),
            )
          : LinkAccountCubit(
              getPending: getPending,
              link: link,
              signIn: signIn,
              discard: discard,
              getAttempts: getAttempts,
              getConnectivity: connectivity,
              ticker: ticker,
              now: () => DateTime.utc(2026, 12, 10),
            );
    }

    /// Types the password (and the email on A.23) and submits, returning
    /// the text of every state it went through.
    Future<(LinkFormCubit, String)> submitted({bool existing = false}) async {
      final cubit = makeCubit(existing: existing);
      addTearDown(cubit.close);
      await cubit.init();
      final seen = <String>['${cubit.state}'];
      final subscription = cubit.stream.listen((s) => seen.add('$s'));
      if (existing) cubit.emailChanged(_mail);
      cubit.passwordChanged(_password);
      await cubit.submit();
      await subscription.cancel();
      return (cubit, seen.join('\n'));
    }

    test('linked: the social-link body, the states and the log hold no '
        'token, password, name, email, phone or message', () async {
      api.adapter.enqueue(_envelope(_loggedInData()));

      final (cubit, states) = await submitted();

      expect(cubit.state.exit, LinkExit.signedIn);
      final sent = utf8.decode(api.adapter.requestBodies.single);
      expect(sent, contains(_token), reason: 'the request carried the token');
      expect(sent, contains(_password));
      expectNoSentinel(states, reason: 'states');
      expectNoSentinel(recorder.text, reason: 'log');
      expect(recorder.text, contains(ApiEndpoints.authSocialLink));
      expect(recorder.text, contains('body: <hidden>'));
      expect(pending.peek(), isNull, reason: 'the token is dropped');
      verify(() => local.saveSession(any())).called(1);
    });

    test('Link your existing account sends the typed email and keeps it '
        'out of the states and the log', () async {
      api.adapter.enqueue(_envelope(_loggedInData()));

      final (cubit, states) = await submitted(existing: true);

      expect(cubit.state.exit, LinkExit.signedIn);
      expect(
        utf8.decode(api.adapter.requestBodies.single),
        contains(_mail.toLowerCase()),
      );
      expectNoSentinel(states, reason: 'states');
      expectNoSentinel(recorder.text, reason: 'log');
    });

    for (final (label, message) in [
      ('wrong password', 'Invalid Email or Password $_message'),
      (
        'linked to another account',
        'This social account is already linked to another user. $_message',
      ),
      ('refused', 'Social sign-in failed. $_message'),
      ('another message', _message),
    ]) {
      test('$label: the server message and the values stay out of the '
          'states, the pending sign-in and the log', () async {
        api.adapter.enqueue(
          FakeResponse.json({
            'success': false,
            'message': message,
            'data': null,
          }, statusCode: 400),
        );

        final (cubit, states) = await submitted();

        expect(cubit.state.exit, isNot(LinkExit.signedIn));
        expectNoSentinel(states, reason: 'states');
        expectNoSentinel(recorder.text, reason: 'log');
        expectNoSentinel('${pending.peek()}', reason: 'pending sign-in');
        expectNoSentinel('$pending', reason: 'holder');
        expectNoSentinel('${cubit.state}', reason: 'final state');
        verifyNever(() => local.saveSession(any()));
      });
    }

    test('a general failure shows no server text and logs no values', () async {
      api.adapter.enqueue(
        FakeResponse.json({
          'success': false,
          'message': _message,
          'data': null,
        }, statusCode: 500),
      );

      final (cubit, states) = await submitted();

      expect(cubit.state.error, LinkError.general);
      expectNoSentinel(states, reason: 'states');
      expectNoSentinel(recorder.text, reason: 'log');
    });

    test('the params, the use case and the cubits print without the '
        'form', () {
      const params = LinkSocialAccountParams(password: _password, email: _mail);
      expectNoSentinel('$params', reason: 'params');

      for (final c in [makeCubit(), makeCubit(existing: true)]) {
        addTearDown(c.close);
        expectNoSentinel('$c', reason: 'cubit');
        expectNoSentinel('${c.state}', reason: 'state');
      }
    });
  });

  group('US4, Delete account on the real stack', () {
    late _Recorder recorder;
    late AppLogger logger;
    late AuthApiHarness api;
    late MockAuthLocalDataSource local;
    late MockKnownSignInMethodsRepository known;
    late FakeSocialAuthService service;
    late AuthRepositoryImpl repository;

    setUp(() {
      recorder = _Recorder();
      logger = AppLogger(redactor: const Redactor(), output: recorder);
      api = AuthApiHarness(logger: logger);
      local = MockAuthLocalDataSource();
      known = MockKnownSignInMethodsRepository();
      service = FakeSocialAuthService();
      final cleaner = _MockCleaner();
      when(local.readSession).thenAnswer((_) async => sampleSession);
      when(local.clearEverything).thenAnswer((_) async {});
      when(cleaner.signedOut).thenAnswer((_) async {});
      when(() => known.forgetAll(any())).thenAnswer((_) async => right(unit));
      repository = AuthRepositoryImpl(
        remote: AuthRemoteDataSource(api.client),
        local: local,
        sessionExpiredNotifier: api.sessionExpired,
        logger: logger,
        now: () => DateTime.utc(2026, 12, 10),
        userDataCleaner: cleaner,
        socialAuthService: service,
        knownMethods: known,
      );
    });

    setUpAll(() => registerFallbackValue(KnownProvider.google));

    tearDown(() => api.dispose());

    for (final (label, proof) in const <(String, DeleteAccountProof)>[
      ('a password', DeleteWithPassword(_password)),
      (
        "a provider token and Apple's code",
        DeleteWithProvider(
          provider: SocialProvider.apple,
          idToken: _token,
          appleCode: _code,
        ),
      ),
      (
        "a password and Apple's code",
        DeleteWithPasswordAndApple(password: _password, appleCode: _code),
      ),
    ]) {
      test(
        '$label: a deletion, a refusal and a failure log no value',
        () async {
          api.adapter
            ..enqueue(_envelope(true))
            ..enqueue(
              FakeResponse.json({
                'success': false,
                'message': _message,
                'data': null,
              }, statusCode: 400),
            )
            ..enqueue(
              FakeResponse.json({
                'success': false,
                'message': _message,
                'data': null,
              }, statusCode: 500),
            );

          final results = [
            await repository.deleteAccount(proof),
            await repository.deleteAccount(proof),
            await repository.deleteAccount(proof),
          ];

          expect(results.every((r) => r.isRight() || r.isLeft()), isTrue);
          expectNoSentinel(recorder.text, reason: 'log');
          expectNoSentinel('$proof', reason: 'proof');
          expect(recorder.text, contains(ApiEndpoints.authRemoveAccount));
        },
      );
    }

    test('the use case params, the cubit and its state print no value', () {
      const params = DeleteAccountParams.passwordAndApple(_password);
      expectNoSentinel('$params', reason: 'params');

      final cubit = FakeDeleteAccount().cubit()..passwordChanged(_password);
      addTearDown(cubit.close);
      expectNoSentinel('$cubit', reason: 'cubit');
      expectNoSentinel('${cubit.state}', reason: 'state');
    });
  });

  group('US7, Contact us on the real stack', () {
    late _Recorder recorder;
    late AppLogger logger;
    late AuthApiHarness api;
    late FakeContact fake;

    setUp(() {
      recorder = _Recorder();
      logger = AppLogger(redactor: const Redactor(), output: recorder);
      api = AuthApiHarness(logger: logger);
      fake = FakeContact();
    });

    tearDown(() => api.dispose());

    ContactCubit cubit() => ContactCubit(
      getStudent: fake.getStudent,
      sendMessage: SendContactMessageUseCase(
        ContactRepositoryImpl(
          remote: ContactRemoteDataSource(api.client),
          storage: api.secureStorage,
          logger: logger,
        ),
      ),
      loadCountries: fake.countries,
      getConnectivity: fake.connectivity,
      draftStore: fake.draftStore,
    );

    for (final (label, reply) in <(String, FakeResponse)>[
      ('accepted', _envelope(true)),
      (
        'refused with the server message',
        FakeResponse.json({
          'success': false,
          'message': _message,
          'data': null,
        }, statusCode: 400),
      ),
      ('a failure', FakeResponse.json({'message': _message}, statusCode: 500)),
    ]) {
      test('$label: the body, the states and the log hold no value', () async {
        when(api.secureStorage.readToken).thenAnswer((_) async => 'jwt');
        api.adapter.enqueue(reply);
        final form = cubit();
        addTearDown(form.close);
        final states = <String>[];
        final sub = form.stream.listen((s) => states.add('$s'));
        addTearDown(sub.cancel);

        await form.init();
        form
          ..nameChanged(_firstName)
          ..phoneChanged('1001234567')
          ..messageChanged(_message);
        await form.submit();

        expectNoSentinel(recorder.text, reason: 'log');
        expectNoSentinel(states.join('\n'), reason: 'states');
        expectNoSentinel('${form.state}', reason: 'state');
        expectNoSentinel('$form', reason: 'cubit');
        expect(recorder.text, isNot(contains('1001234567')), reason: 'phone');
        expect(recorder.text, contains(ApiEndpoints.contactUs));
      });
    }

    test('a guest refused with 401 logs and shows no value either', () async {
      api.adapter.enqueue(const FakeResponse(statusCode: 401));
      final form = cubit();
      addTearDown(form.close);

      await form.init();
      form
        ..nameChanged(_firstName)
        ..phoneChanged('1001234567')
        ..messageChanged(_message);
      await form.submit();

      expect(form.state.needsAccount, isTrue);
      expectNoSentinel(recorder.text, reason: 'log');
      expectNoSentinel('${form.state}', reason: 'state');
    });

    test('the kept text, the request and the entity print no value', () {
      const draft = ContactDraft(
        name: _firstName,
        countryIso: 'EG',
        phoneDigits: '1001234567',
        message: _message,
      );
      const message = ContactMessage(
        name: _firstName,
        phoneE164: '+201001234567',
        message: _message,
      );
      const request = ContactRequestModel(
        name: _firstName,
        phone: _phone,
        message: _message,
      );
      expectNoSentinel('$draft', reason: 'draft');
      expectNoSentinel('$message', reason: 'entity');
      expectNoSentinel('$request', reason: 'request');
      expect('$message', isNot(contains('1001234567')));
      expect('$draft', isNot(contains('1001234567')));
      expect(
        const ContactSent(
          firstName: _firstName,
          phone: '+20 10 01234567',
        ).toString(),
        isNot(contains(_firstName)),
      );
    });
  });

  test('LoginResponseModel toString stays hidden after hasPassword', () {
    final model = LoginResponseModel.fromJson(
      Map<String, dynamic>.from(_loggedInData()['login']! as Map),
    );

    expectNoSentinel(model.toString());
  });

  group('US5, US9, US12 and the whole app: states, entities and the code', () {
    test('the Profile state and cubit print no name, email or phone', () async {
      const student = Student(
        firstName: _firstName,
        lastName: _lastName,
        email: _mail,
        phoneNumber: _phone,
        userId: '00000000-0000-0000-0000-000000000009',
      );
      const ready = ProfileState.ready(
        student: student,
        methods: SignInMethods(),
      );
      expectNoSentinel('$ready', reason: 'ready');
      final cubit = fakeProfileCubit(student: student);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state, isA<ProfileReady>());
      expectNoSentinel('$cubit', reason: 'cubit');
      expectNoSentinel('${cubit.state}', reason: 'state');
    });

    test('Connect: the grant, the params and the sheet state print no '
        'token, email or password', () {
      const grant = ConnectGrant(
        provider: SocialProvider.google,
        idToken: _token,
        providerEmail: _mail,
      );
      expectNoSentinel('$grant', reason: 'grant');
      expectNoSentinel(
        '${const ConnectProviderParams(grant: grant, password: _password)}',
        reason: 'params',
      );
      const state = ConnectedAccountsState(
        methods: SignInMethods(google: true),
        emails: {SocialProvider.google: _mail},
        provider: SocialProvider.google,
        password: ConnectPasswordInput.dirty(_password),
      );
      expectNoSentinel('$state', reason: 'state');
    });

    test('the deletion proofs print no password, token or Apple code', () {
      expectNoSentinel(
        '${const DeleteWithPassword(_password)}',
        reason: 'password',
      );
      const provider = DeleteWithProvider(
        provider: SocialProvider.apple,
        idToken: _token,
        appleCode: _code,
      );
      const both = DeleteWithPasswordAndApple(
        password: _password,
        appleCode: _code,
      );
      expectNoSentinel('$provider', reason: 'provider');
      expectNoSentinel('$both', reason: 'password and Apple');
    });

    test(
      'Contact: the cubit and its states print no value',
      () async {
        final fake = FakeContact(
          student: contactStudent.withPhone(_phone),
        );
        final cubit = fake.cubit();
        addTearDown(cubit.close);
        await cubit.init();
        cubit
          ..nameChanged(_firstName)
          ..messageChanged(_message);
        expectNoSentinel('$cubit', reason: 'cubit');
        expectNoSentinel('${cubit.state}', reason: 'state');
        expect(
          const ContactSent(firstName: _firstName, phone: _phone).toString(),
          isNot(contains(_phone)),
        );
      },
    );

    test('a status push or notification target names an application id, '
        'nothing personal', () {
      const intent = PushTapIntent(
        notificationId: 4,
        contentType: 3,
        value: '31',
      );
      expect('$intent', isNot(contains(_mail)));
      expect(intent.target.toString(), isNot(contains(_mail)));
    });

    test('lib holds no print or debugPrint call, and only the dev tool logs '
        'a Firebase ID token', () {
      final call = RegExp(r'(^|[^A-Za-z0-9_.$])(print|debugPrint)\s*\(');
      final offenders = <String>[];
      final tokenLoggers = <String>[];
      for (final file in Directory('lib').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final code = lines[i].split('//').first;
          if (call.hasMatch(code)) offenders.add('${file.path}:${i + 1}');
        }
        if (file.readAsStringSync().contains('DEV_FIREBASE_ID_TOKEN')) {
          tokenLoggers.add(file.path);
        }
      }

      expect(offenders, isEmpty);
      expect(
        tokenLoggers,
        everyElement(startsWith('lib/app/dev/')),
        reason: 'R20: the ID token is logged only by the dev-only action',
      );
    });
  });
}
