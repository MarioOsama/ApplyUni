import 'package:apply_uni_app/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ValidationFailure.messagesFor', () {
    const failure = ValidationFailure(
      fieldErrors: {
        'SheetId': ['The SheetId field is required.'],
        'File': ['The File field is required.'],
      },
    );

    test('matches keys case-insensitively', () {
      expect(failure.messagesFor('sheetId'), [
        'The SheetId field is required.',
      ]);
      expect(failure.messagesFor('SHEETID'), [
        'The SheetId field is required.',
      ]);
      expect(failure.messagesFor('file'), ['The File field is required.']);
    });

    test('returns an empty list for an unknown key', () {
      expect(failure.messagesFor('name'), isEmpty);
    });
  });

  group('ValidationFailure.hasFieldErrorsOnly', () {
    const known = {'File', 'Name', 'SheetId'};

    test('is true when every key is a known field', () {
      const failure = ValidationFailure(
        fieldErrors: {
          'File': ['required'],
          'Name': ['required'],
          'SheetId': ['required'],
        },
      );

      expect(failure.hasFieldErrorsOnly(known), isTrue);
    });

    test('is false for "" and model keys', () {
      const failure = ValidationFailure(
        fieldErrors: {
          '': ['A non-empty request body is required.'],
          'model': ['The model field is required.'],
        },
      );

      expect(failure.hasFieldErrorsOnly(known), isFalse);
    });

    test('is false for an id key', () {
      const failure = ValidationFailure(
        fieldErrors: {
          'id': ['The value is not valid.'],
        },
      );

      expect(failure.hasFieldErrorsOnly(known), isFalse);
    });

    test('is false when known and unknown keys are mixed', () {
      const failure = ValidationFailure(
        fieldErrors: {
          'File': ['required'],
          'id': ['invalid'],
        },
      );

      expect(failure.hasFieldErrorsOnly(known), isFalse);
    });
  });

  group('Failure', () {
    test('variants have value equality', () {
      expect(
        const ServerFailure(statusCode: 500, message: 'x'),
        const ServerFailure(statusCode: 500, message: 'x'),
      );
      expect(const NetworkFailure(), const Failure.network());
    });
  });
}
