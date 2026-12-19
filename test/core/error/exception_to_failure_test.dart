import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mapExceptionToFailure', () {
    test('NetworkException -> NetworkFailure', () {
      expect(
        mapExceptionToFailure(const NetworkException()),
        const NetworkFailure(),
      );
    });

    test('TimeoutException -> TimeoutFailure', () {
      expect(
        mapExceptionToFailure(const TimeoutException()),
        const TimeoutFailure(),
      );
    });

    test('UnauthorizedException -> UnauthorizedFailure', () {
      expect(
        mapExceptionToFailure(const UnauthorizedException()),
        const UnauthorizedFailure(),
      );
    });

    test('ServerException -> ServerFailure keeping status and message', () {
      expect(
        mapExceptionToFailure(const ServerException(503, 'Down')),
        const ServerFailure(statusCode: 503, message: 'Down'),
      );
      expect(
        mapExceptionToFailure(const ServerException(400, null)),
        const ServerFailure(statusCode: 400),
      );
    });

    test('ValidationException -> ValidationFailure keeping fields', () {
      const fieldErrors = {
        'SheetId': ['required'],
      };

      expect(
        mapExceptionToFailure(
          const ValidationException(fieldErrors, 'trace-1'),
        ),
        const ValidationFailure(fieldErrors: fieldErrors, traceId: 'trace-1'),
      );
    });

    test('CacheException -> CacheFailure', () {
      expect(
        mapExceptionToFailure(const CacheException()),
        const CacheFailure(),
      );
    });

    test('ParseException -> UnknownFailure', () {
      expect(
        mapExceptionToFailure(const ParseException()),
        const UnknownFailure(),
      );
    });

    test('UnknownException -> UnknownFailure', () {
      expect(
        mapExceptionToFailure(const UnknownException()),
        const UnknownFailure(),
      );
    });

    test('RequestCancelledException throws ArgumentError', () {
      expect(
        () => mapExceptionToFailure(const RequestCancelledException()),
        throwsArgumentError,
      );
    });
  });

  group('AppException.toString', () {
    test('never includes server message or field-error values', () {
      const server = ServerException(500, 'secret@example.com');
      const validation = ValidationException(
        {
          'Email': ['secret@example.com is taken'],
        },
        'trace-1',
      );

      expect(server.toString(), isNot(contains('secret')));
      expect(validation.toString(), isNot(contains('secret')));
    });
  });
}
