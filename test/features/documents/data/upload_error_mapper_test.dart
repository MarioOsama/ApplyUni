import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/features/documents/data/upload_error_mapper.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockAppLogger logger;

  setUp(() => logger = MockAppLogger());

  UploadAttempt attemptOf(Object error) => uploadAttemptOf(error, logger);

  void expectFailed(Object error, UploadFailure failure) {
    final attempt = attemptOf(error);
    expect(attempt, isA<UploadAttemptFailed>());
    expect((attempt as UploadAttemptFailed).failure, failure);
  }

  test('400 "File is too large (max 15 MB)." → tooLarge', () {
    expectFailed(
      const ServerException(400, 'File is too large (max 15 MB).'),
      UploadFailure.tooLarge,
    );
    verifyZeroInteractions(logger);
  });

  test('the match ignores case', () {
    expectFailed(
      const ServerException(400, 'FILE IS TOO LARGE'),
      UploadFailure.tooLarge,
    );
  });

  test('400 "Type must be ..." → server, logged once as an app bug without '
      'the message', () {
    expectFailed(
      const ServerException(400, "Type must be 'Attachment' or 'Passport'."),
      UploadFailure.server,
    );

    final logged = verify(() => logger.error(captureAny())).captured;
    expect(logged, hasLength(1));
    expect(logged.single, isNot(contains('Attachment')));
    expect(logged.single, isNot(contains("'")));
  });

  test('the log names the type, nothing else', () {
    uploadAttemptOf(
      const ServerException(400, 'Type must be x'),
      logger,
      type: DocumentType.passport,
    );
    final logged = verify(() => logger.error(captureAny())).captured.single;
    expect(logged, contains('passport'));
  });

  test('another 400 → a plain refusal, not logged: the store reads the '
      'reason from the list', () {
    expect(
      attemptOf(const ServerException(400, 'Nope')),
      isA<UploadAttemptRefused>(),
    );
    verifyZeroInteractions(logger);
  });

  test('the limit 400 is a plain refusal too: its text is never read', () {
    expect(
      attemptOf(
        const ServerException(
          400,
          'You can keep up to 10 attachments (10 already uploaded). Delete '
          'some first.',
        ),
      ),
      isA<UploadAttemptRefused>(),
    );
    verifyZeroInteractions(logger);
  });

  test('a 400 with no message → a plain refusal', () {
    expect(
      attemptOf(const ServerException(400, null)),
      isA<UploadAttemptRefused>(),
    );
  });

  test('500 → server, even with a "too large" message', () {
    expectFailed(
      const ServerException(500, 'too large'),
      UploadFailure.server,
    );
  });

  test('404 → server (prod has no documents service)', () {
    expectFailed(const ServerException(404, null), UploadFailure.server);
  });

  test('401 → sessionExpired', () {
    expectFailed(const UnauthorizedException(), UploadFailure.sessionExpired);
  });

  test('TimeoutException → timeout', () {
    expectFailed(const TimeoutException(), UploadFailure.timeout);
  });

  test('NetworkException → network', () {
    expectFailed(const NetworkException(), UploadFailure.network);
  });

  test('RequestCancelledException → cancelled, not a failure', () {
    expect(
      attemptOf(const RequestCancelledException()),
      isA<UploadAttemptCancelled>(),
    );
  });

  test('ParseException, UnknownException and ValidationException → server', () {
    expectFailed(const ParseException(), UploadFailure.server);
    expectFailed(const UnknownException(), UploadFailure.server);
    expectFailed(const ValidationException({}, null), UploadFailure.server);
  });

  test('anything that is not an AppException → server', () {
    expectFailed(StateError('boom'), UploadFailure.server);
    expectFailed(Object(), UploadFailure.server);
  });
}
