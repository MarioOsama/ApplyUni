import 'dart:convert';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/repositories/session_writer.dart';
import 'package:apply_uni_app/features/auth/data/repositories/sign_in_push_address.dart';
import 'package:apply_uni_app/features/auth/data/repositories/social_auth_repository_impl.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/discard_social_sign_in_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/start_connect_provider_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fake_push_address_source.dart';
import '../../helpers/fake_social_auth_service.dart';
import '../../helpers/fake_ticker.dart';
import '../../helpers/mocks.dart';
import '../auth/auth_api_harness.dart';
import '../auth/auth_bloc_setup.dart';
import '../auth/data/repositories/known_methods_mock.dart';

// The privacy audit of spec 009's Connect (US9, FR-062, research R19) on the
// real stack: cubit, use cases, repository, data source and the logging
// interceptor, over a scripted server. Each sentinel is distinctive and has
// the shape of nothing the redactor masks by pattern, so finding one in a line
// can only mean it leaked.
const String _token = 'Zq-idtoken-sentinel-Kw';
const String _session = 'Zq-session-sentinel-Kw';
const String _password = 'Zq-Pass-sentinel-Kw';
const String _mail = 'zq.sentinel.provider@example.com';
const String _own = 'zq.sentinel.student@example.com';
const String _message = 'Zq-message-sentinel-Kw';
const String _push = 'cSntnlAddr:APA91bQz-sentinel_x7k';

const List<String> _sentinels = [
  _token,
  _session,
  _password,
  _mail,
  _own,
  _message,
  _push,
];

class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);

  String get text => lines.join('\n');
}

void _expectNoSentinel(String text, {required String reason}) {
  for (final sentinel in _sentinels) {
    expect(text, isNot(contains(sentinel)), reason: '$reason: $sentinel');
  }
}

FakeResponse _loggedIn() => FakeResponse.json({
  'success': true,
  'message': _message,
  'data': {
    'status': 'LoggedIn',
    'provider': 'apple.com',
    'login': {
      'token': _session,
      'expiration': '2100-01-02T00:00:00Z',
      'user': {
        'id': '00000000-0000-0000-0000-000000000009',
        'role': 'Client',
        'firstName': 'Zq',
        'lastName': 'Student',
        'email': _own,
        'phoneNumber': '+201000000000',
      },
      'hasPassword': true,
    },
    'email': null,
    'firstName': null,
    'lastName': null,
  },
});

void main() {
  late _Recorder recorder;
  late AppLogger logger;
  late AuthApiHarness api;
  late MockAuthLocalDataSource local;
  late MockKnownSignInMethodsRepository known;
  late MockGetConnectivityStatusUseCase connectivity;
  late MockAuthPreferencesRepository preferences;
  late MockGetSignInMethodsUseCase methods;
  late MockGetChangePasswordAttemptsUseCase attempts;
  late FakeSocialAuthService service;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(KnownProvider.apple);
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(
      const Session(
        token: _session,
        userId: '00000000-0000-0000-0000-000000000009',
        expiresAt: null,
        student: Student(
          firstName: 'Zq',
          lastName: 'Student',
          email: _own,
          userId: '00000000-0000-0000-0000-000000000009',
        ),
      ),
    );
  });

  setUp(() {
    recorder = _Recorder();
    logger = AppLogger(redactor: const Redactor(), output: recorder);
    api = AuthApiHarness(logger: logger);
    local = MockAuthLocalDataSource();
    known = MockKnownSignInMethodsRepository();
    connectivity = MockGetConnectivityStatusUseCase();
    preferences = quietAuthPreferences();
    methods = MockGetSignInMethodsUseCase();
    attempts = MockGetChangePasswordAttemptsUseCase();
    service = FakeSocialAuthService();
    when(
      () => connectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => methods(any()),
    ).thenAnswer((_) async => const Right(SignInMethods()));
    when(
      () => attempts(any()),
    ).thenAnswer((_) async => const Right(ChangePasswordAttempts.none));
    when(local.readSession).thenAnswer(
      (_) async => const Session(
        token: _session,
        userId: '00000000-0000-0000-0000-000000000009',
        expiresAt: null,
        student: Student(
          firstName: 'Zq',
          lastName: 'Student',
          email: _own,
          userId: '00000000-0000-0000-0000-000000000009',
        ),
      ),
    );
    when(() => local.saveSession(any())).thenAnswer((_) async {});
    when(
      () => known.add(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => preferences.recordChangeFailure(any()),
    ).thenAnswer((_) async => ChangePasswordAttempts.none);
    when(preferences.clearChangeAttempts).thenAnswer((_) async {});
  });

  tearDown(() => api.dispose());

  ConnectedAccountsCubit makeCubit() {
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
    return ConnectedAccountsCubit(
      getMethods: methods,
      startConnect: StartConnectProviderUseCase(service),
      connectProvider: ConnectProviderUseCase(
        repository,
        preferences,
        service,
        now: () => DateTime.utc(2026, 12, 10),
      ),
      discard: DiscardSocialSignInUseCase(SocialSignInSession(), service),
      getAttempts: attempts,
      getConnectivity: connectivity,
      ticker: FakeTicker(),
      now: () => DateTime.utc(2026, 12, 10),
    );
  }

  /// Opens the provider, types [_password] and submits, returning the text of
  /// every state the cubit went through.
  Future<(ConnectedAccountsCubit, String)> connected() async {
    service.queue(
      const SocialSignedIn(
        provider: SocialProvider.apple,
        idToken: _token,
        hints: ProviderHints(email: _mail),
      ),
    );
    final cubit = makeCubit();
    addTearDown(cubit.close);
    await cubit.load();
    final seen = <String>['${cubit.state}'];
    final subscription = cubit.stream.listen((s) => seen.add('$s'));
    await cubit.connect(SocialProvider.apple);
    cubit.passwordChanged(_password);
    await cubit.submit();
    await subscription.cancel();
    return (cubit, seen.join('\n'));
  }

  test('connected: the social-link body is sent, and the states and the log '
      'hold no token, password, email or message', () async {
    api.adapter.enqueue(_loggedIn());

    final (cubit, states) = await connected();

    expect(cubit.state.justConnected, SocialProvider.apple);
    final sent = utf8.decode(api.adapter.requestBodies.single);
    expect(sent, contains(_token), reason: 'the request carried the token');
    expect(sent, contains(_password));
    expect(
      api.adapter.requests.single.headers['Authorization'],
      'Bearer $_session',
    );
    _expectNoSentinel(states, reason: 'states');
    _expectNoSentinel(recorder.text, reason: 'log');
    expect(recorder.text, contains(ApiEndpoints.authSocialLink));
    expect(recorder.text, contains('body: <hidden>'));
  });

  for (final (label, response) in [
    (
      'a wrong password',
      FakeResponse.json({
        'success': false,
        'message': _message,
      }, statusCode: 400),
    ),
    ('a server failure', const FakeResponse(statusCode: 500, body: _message)),
  ]) {
    test('$label: the server message and the values stay out of the states '
        'and the log', () async {
      api.adapter.enqueue(response);

      final (_, states) = await connected();

      _expectNoSentinel(states, reason: 'states');
      _expectNoSentinel(recorder.text, reason: 'log');
    });
  }

  test('a lost connection shows no value either', () async {
    api.adapter.enqueue(
      const FakeResponse(throwType: DioExceptionType.connectionError),
    );

    final (_, states) = await connected();

    _expectNoSentinel(states, reason: 'states');
    _expectNoSentinel(recorder.text, reason: 'log');
  });

  test('the params and the state print without the password or token', () {
    const params = ConnectProviderParams(
      grant: ConnectGrant(
        provider: SocialProvider.apple,
        idToken: _token,
        providerEmail: _mail,
      ),
      password: _password,
    );
    _expectNoSentinel('$params', reason: 'params');
    _expectNoSentinel('${params.grant}', reason: 'grant');
    _expectNoSentinel(
      '${const ConnectedAccountsState(emails: {SocialProvider.apple: _mail})}',
      reason: 'state',
    );
  });
}
