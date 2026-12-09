import 'dart:convert';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/remove_account_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_link_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_request_model.dart';
import 'package:apply_uni_app/features/auth/data/models/social_login_response_model.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/social_sign_in_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

import '../../helpers/fake_http_client_adapter.dart';
import 'auth_api_harness.dart';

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

  test('LoginResponseModel toString stays hidden after hasPassword', () {
    final model = LoginResponseModel.fromJson(
      Map<String, dynamic>.from(_loggedInData()['login']! as Map),
    );

    expectNoSentinel(model.toString());
  });
}
