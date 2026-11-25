import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/documents/data/datasources/documents_remote_data_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../auth/auth_api_harness.dart';
import '../../documents_fixtures.dart';

void main() {
  late AuthApiHarness api;
  late DocumentsRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    // A signed-in student: every call carries the session's token.
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    remote = DocumentsRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  group('getMine', () {
    test('mine_empty_200: GET Documents/mine with the token; two empty '
        'slots', () async {
      api.adapter.enqueue(documentsResponse('mine_empty_200'));

      final mine = await remote.getMine();

      expect(mine.complete, isFalse);
      expect(mine.documents, hasLength(2));
      expect(mine.toEntity().missing, DocumentType.values.toSet());
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.documentsMine);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('mine_passport_only_200: the passport slot is filled', () async {
      api.adapter.enqueue(documentsResponse('mine_passport_only_200'));
      final mine = await remote.getMine();
      expect(mine.toEntity().passport?.fileName, 'passport-specimen.jpg');
      expect(mine.toEntity().attachment, isNull);
    });

    test('mine_complete_200: complete with both slots', () async {
      api.adapter.enqueue(documentsResponse('mine_complete_200'));
      final mine = await remote.getMine();
      expect(mine.complete, isTrue);
      expect(mine.toEntity().missing, isEmpty);
    });

    test('mine_unknown_kind_200: notes.txt parses', () async {
      api.adapter.enqueue(documentsResponse('mine_unknown_kind_200'));
      final mine = await remote.getMine();
      expect(mine.toEntity().attachment?.fileName, 'notes.txt');
    });

    test('mine_no_token_401 → UnauthorizedException, and the session '
        'ends', () async {
      api.adapter.enqueue(documentsResponse('mine_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(
        remote.getMine(),
        throwsA(isA<UnauthorizedException>()),
      );
      await expired;
    });

    test('mine_prod_404 (PROVISIONAL) → ServerException(404)', () async {
      api.adapter.enqueue(documentsResponse('mine_prod_404'));
      await expectLater(
        remote.getMine(),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 404),
        ),
      );
    });

    test('a connection error → NetworkException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.connectionError),
      );
      await expectLater(remote.getMine(), throwsA(isA<NetworkException>()));
    });

    test('a receive timeout → TimeoutException', () async {
      api.adapter.enqueue(
        const FakeResponse(throwType: DioExceptionType.receiveTimeout),
      );
      await expectLater(remote.getMine(), throwsA(isA<TimeoutException>()));
    });

    test('a body that is not the documents object → ParseException', () async {
      api.adapter.enqueue(
        FakeResponse.json({'success': true, 'message': '', 'data': 'nope'}),
      );
      await expectLater(remote.getMine(), throwsA(isA<ParseException>()));
    });
  });
}
