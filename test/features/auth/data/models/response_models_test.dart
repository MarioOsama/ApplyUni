import 'dart:convert';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_response_parser.dart';
import 'package:apply_uni_app/features/auth/data/datasources/jwt_claims.dart';
import 'package:apply_uni_app/features/auth/data/models/acknowledged_model.dart';
import 'package:apply_uni_app/features/auth/data/models/create_account_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_response_model.dart';
import 'package:apply_uni_app/features/auth/data/models/login_user_model.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// Parses a fixture body the way the API client does: through 001's
/// envelope parser, with `data` unwrapped.
T parseFixture<T>(String name, T Function(Map<String, dynamic> json) fromJson) {
  final response = Response<Object?>(
    requestOptions: RequestOptions(),
    statusCode: authFixture(name)['status']! as int,
    data: jsonEncode(authFixtureBody(name)),
  );
  return const ApiResponseParser().parseSuccess(
    response,
    (json) => fromJson(json! as Map<String, dynamic>),
    unwrap: true,
  );
}

Map<String, dynamic> loginData() =>
    ((authFixtureBody('login_success_200')! as Map<String, dynamic>)['data']!
            as Map<String, dynamic>)
        .cast<String, dynamic>();

void main() {
  group('LoginResponseModel (login_success_200)', () {
    late LoginResponseModel model;

    setUp(
      () => model = parseFixture(
        'login_success_200',
        LoginResponseModel.fromJson,
      ),
    );

    test('parses every field of the capture', () {
      expect(model.token, fixtureToken);
      expect(model.expiration, sampleExpiresAt);
      expect(model.user.id, sampleUserId);
      expect(model.user.role, 'Client');
      expect(model.user.phoneNumber, '01000000000');
      expect(model.user.referralCode, isNull);
    });

    test('toEntity: the session with the reply expiry', () {
      final session = model.toEntity();
      expect(session.token, fixtureToken);
      expect(session.userId, sampleUserId);
      expect(session.expiresAt, sampleExpiresAt);
      expect(session.expiresAt!.isUtc, isTrue);
      expect(session.student, sampleStudent);
    });

    test('an expiration with an offset is the same instant in UTC', () {
      final json = loginData()
        ..['expiration'] = '2026-11-02T18:49:08.3733944+02:00';
      final session = LoginResponseModel.fromJson(json).toEntity();
      expect(
        session.expiresAt,
        DateTime.utc(2026, 11, 2, 16, 49, 8, 373, 394),
      );
    });

    test("no expiration → the token's exp claim (research R4)", () {
      final json = loginData()..remove('expiration');
      expect(
        LoginResponseModel.fromJson(json).toEntity().expiresAt,
        sampleExpiresAt,
      );
    });

    test('no expiration and an unreadable token → unknown expiry', () {
      final json = loginData()
        ..remove('expiration')
        ..['token'] = 'not-a-jwt';
      expect(LoginResponseModel.fromJson(json).toEntity().expiresAt, isNull);
    });

    test('a missing token → ParseException through the parser', () {
      final body = {
        'success': true,
        'message': '',
        'data': loginData()..remove('token'),
      };
      expect(
        () => const ApiResponseParser().parseSuccess(
          Response<Object?>(
            requestOptions: RequestOptions(),
            statusCode: 200,
            data: jsonEncode(body),
          ),
          (json) => LoginResponseModel.fromJson(json! as Map<String, dynamic>),
          unwrap: true,
        ),
        throwsA(isA<ParseException>()),
      );
    });

    test('toString prints neither the token nor the user (FR-037)', () {
      final text = '$model ${model.user}';
      expect(text, isNot(contains(fixtureToken)));
      expect(text, isNot(contains('example.com')));
      expect(text, isNot(contains('Test')));
      expect(text, isNot(contains('01000000000')));
    });
  });

  test('LoginUserModel.toEntity trims names, trims and lower-cases email, '
      'keeps the phone and the user id (spec 006)', () {
    const user = LoginUserModel(
      id: sampleUserId,
      role: 'Client',
      firstName: '  Test ',
      lastName: ' Student  ',
      email: ' Student@Example.COM ',
      phoneNumber: ' +201012345678 ',
    );
    expect(
      user.toEntity(),
      const Student(
        firstName: 'Test',
        lastName: 'Student',
        email: 'student@example.com',
        phoneNumber: '+201012345678',
        userId: sampleUserId,
      ),
    );
  });

  test('LoginUserModel.toEntity reads a missing or blank phone as none', () {
    const user = LoginUserModel(
      id: sampleUserId,
      role: 'Client',
      firstName: 'Test',
      lastName: 'Student',
      email: 'student@example.com',
    );
    expect(user.toEntity().phoneNumber, isNull);
    expect(user.copyWith(phoneNumber: '  ').toEntity().phoneNumber, isNull);
  });

  group('LoginResponseModel (login_device_token_200, spec 008)', () {
    test('parses like login_success_200 and maps to the same session', () {
      final model = parseFixture(
        'login_device_token_200',
        LoginResponseModel.fromJson,
      );
      final reference = parseFixture(
        'login_success_200',
        LoginResponseModel.fromJson,
      );
      expect(model.token, fixtureToken);
      expect(model.expiration, sampleExpiresAt);
      expect(model.user.id, sampleUserId);
      expect(model.user.role, 'Client');
      expect(model.user.phoneNumber, '01000000000');
      expect(model.user.referralCode, isNull);
      expect(model.toEntity(), reference.toEntity());
      expect(model.toEntity().student, sampleStudent);
    });
  });

  group('LoginResponseModel (login_has_password_200, spec 009)', () {
    test('parses hasPassword beside token, expiration and user', () {
      final model = parseFixture(
        'login_has_password_200',
        LoginResponseModel.fromJson,
      );

      expect(model.hasPassword, isTrue);
      expect(model.token, isNotEmpty);
      expect(model.expiration, isNotNull);
      expect(model.user.id, '00000000-0000-0000-0000-000000000009');
      expect(model.toEntity().student.hasPassword, isTrue);
    });

    test('hasPassword false reaches the student', () {
      final json = {...loginData(), 'hasPassword': false};

      final session = LoginResponseModel.fromJson(json).toEntity();

      expect(session.student.hasPassword, isFalse);
    });

    test('a reply with no hasPassword (before spec 009) reads true', () {
      final model = LoginResponseModel.fromJson(loginData());

      expect(model.hasPassword, isTrue);
      expect(model.toEntity().student.hasPassword, isTrue);
    });
  });

  group('CreateAccountResponseModel (create_success_200)', () {
    test('parses every field of the capture', () {
      final model = parseFixture(
        'create_success_200',
        CreateAccountResponseModel.fromJson,
      );
      expect(model.id, sampleUserId);
      expect(model.userName, 'student+003@example.com');
      expect(model.email, 'student+003@example.com');
      expect(model.toString(), isNot(contains('example.com')));
    });
  });

  group('LoginResponseModel (prod_login_success_200, prod 2026-12-22)', () {
    test('parses token, expiration, user and hasPassword like dev', () {
      final model = parseFixture(
        'prod_login_success_200',
        LoginResponseModel.fromJson,
      );

      expect(model.token, isNotEmpty);
      expect(model.expiration, isNotNull);
      expect(model.hasPassword, isTrue);
      expect(model.user.id, '00000000-0000-0000-0000-000000000000');
      expect(model.user.role, 'Client');
      expect(model.user.firstName, 'Test');
      expect(model.user.lastName, 'Student');
      expect(model.user.phoneNumber, '+201000000000');
      expect(model.user.email, 'student@example.com');
      expect(model.user.referralCode, isNull);
      expect(model.toEntity().student.hasPassword, isTrue);
    });

    test('the expiration is a +02:00 time seven days after sign-in and the '
        'token claims agree with it', () {
      final model = parseFixture(
        'prod_login_success_200',
        LoginResponseModel.fromJson,
      );
      final entity = model.toEntity();
      // The claim has whole seconds, `expiration` has fractions.
      expect(readExpiry(model.token), DateTime.utc(2026, 12, 29, 10, 44, 31));
      expect(
        entity.expiresAt,
        DateTime.utc(2026, 12, 29, 10, 44, 31, 229, 596),
      );
    });
  });

  group('CreateAccountResponseModel (prod_create_success_200, prod '
      '2026-12-22)', () {
    test('parses id, userName and email like dev', () {
      final model = parseFixture(
        'prod_create_success_200',
        CreateAccountResponseModel.fromJson,
      );
      expect(model.id, '00000000-0000-0000-0000-000000000000');
      expect(model.userName, 'student@example.com');
      expect(model.email, 'student@example.com');
    });
  });

  group('AcknowledgedModel (spec 004 data-model §4)', () {
    // Every success reply of the four recovery endpoints.
    final successes = [
      for (final name in recoveryFixtureNames)
        if (authFixture(name)['status'] == 200) name,
    ];

    test('there are five success fixtures', () {
      expect(successes, hasLength(5));
    });

    for (final name in successes) {
      test('accepts the data of $name', () {
        expect(
          parseAnyFixture(name, AcknowledgedModel.fromData),
          isA<AcknowledgedModel>(),
        );
      });
    }

    for (final data in <Object?>[false, null, <String, Object?>{}, 'true', 1]) {
      test('rejects ${jsonEncode(data)} with a ParseException', () {
        expect(
          () => AcknowledgedModel.fromData(data),
          throwsA(isA<ParseException>()),
        );
      });
    }

    test('a changed reply fails through the parser too', () {
      final response = Response<Object?>(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: jsonEncode(const {'success': true, 'message': '', 'data': false}),
      );

      expect(
        () => const ApiResponseParser().parseSuccess(
          response,
          AcknowledgedModel.fromData,
          unwrap: true,
        ),
        throwsA(isA<ParseException>()),
      );
    });
  });
}

/// Parses a fixture body as [parseFixture] does, for a `data` that isn't a
/// JSON object.
T parseAnyFixture<T>(String name, T Function(Object? data) parse) {
  final response = Response<Object?>(
    requestOptions: RequestOptions(),
    statusCode: authFixture(name)['status']! as int,
    data: jsonEncode(authFixtureBody(name)),
  );
  return const ApiResponseParser().parseSuccess(response, parse, unwrap: true);
}
