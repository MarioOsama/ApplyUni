import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  /// Each failure with the ARB getter it must map to (contracts/api-layer.md).
  final cases = <String, (Failure, String Function(AppLocalizations))>{
    'NetworkFailure': (const Failure.network(), (l) => l.errorNetwork),
    'TimeoutFailure': (const Failure.timeout(), (l) => l.errorTimeout),
    'UnauthorizedFailure': (
      const Failure.unauthorized(),
      (l) => l.errorUnauthorized,
    ),
    'ServerFailure 400': (
      const Failure.server(statusCode: 400),
      (l) => l.errorRequestRejected,
    ),
    'ServerFailure 404': (
      const Failure.server(statusCode: 404),
      (l) => l.errorRequestRejected,
    ),
    'ServerFailure 499': (
      const Failure.server(statusCode: 499),
      (l) => l.errorRequestRejected,
    ),
    'ServerFailure 500': (
      const Failure.server(statusCode: 500),
      (l) => l.errorServer,
    ),
    'ServerFailure 503': (
      const Failure.server(statusCode: 503),
      (l) => l.errorServer,
    ),
    'ValidationFailure': (
      const Failure.validation(
        fieldErrors: {
          'Email': ['The Email field is required.'],
        },
      ),
      (l) => l.errorValidation,
    ),
    'CacheFailure': (const Failure.cache(), (l) => l.errorStorage),
    'UnknownFailure': (const Failure.unknown(), (l) => l.errorUnknown),
  };

  group('failureMessage', () {
    for (final MapEntry(key: name, value: (failure, expected))
        in cases.entries) {
      test('maps $name to its key in English', () {
        expect(failureMessage(failure, en), expected(en));
      });

      test('maps $name to its key in Arabic', () {
        expect(failureMessage(failure, ar), expected(ar));
      });
    }

    test('uses the English copy from the contract', () {
      expect(
        failureMessage(const Failure.network(), en),
        'No internet connection. Check your connection and try again.',
      );
      expect(
        failureMessage(const Failure.server(statusCode: 500), en),
        'Something went wrong on our side. Please try again later.',
      );
      expect(
        failureMessage(const Failure.server(statusCode: 400), en),
        "We couldn't complete your request. Please try again.",
      );
    });

    test('never returns the raw server message', () {
      const secret = 'secret raw text';
      for (final status in [400, 404, 499, 500, 503]) {
        final failure = Failure.server(statusCode: status, message: secret);
        for (final l10n in [en, ar]) {
          final text = failureMessage(failure, l10n);
          expect(text, isNot(contains(secret)));
          expect(text, isNot(secret));
        }
      }
    });

    test('never returns the raw validation messages', () {
      const failure = Failure.validation(
        fieldErrors: {
          'Email': ['secret raw text'],
        },
        traceId: 'secret trace id',
      );

      for (final l10n in [en, ar]) {
        final text = failureMessage(failure, l10n);
        expect(text, isNot(contains('secret')));
      }
    });
  });

  group('error strings', () {
    final getters = <String, String Function(AppLocalizations)>{
      'errorNetwork': (l) => l.errorNetwork,
      'errorTimeout': (l) => l.errorTimeout,
      'errorUnauthorized': (l) => l.errorUnauthorized,
      'errorRequestRejected': (l) => l.errorRequestRejected,
      'errorServer': (l) => l.errorServer,
      'errorValidation': (l) => l.errorValidation,
      'errorStorage': (l) => l.errorStorage,
      'errorUnknown': (l) => l.errorUnknown,
    };

    for (final MapEntry(key: key, value: getter) in getters.entries) {
      test('$key is translated into Arabic', () {
        expect(getter(en), isNotEmpty);
        expect(getter(ar).trim(), isNotEmpty);
        expect(getter(ar), isNot(getter(en)));
      });
    }

    test('every key has a distinct English message', () {
      final messages = getters.values.map((g) => g(en)).toSet();
      expect(messages, hasLength(getters.length));
    });
  });
}
