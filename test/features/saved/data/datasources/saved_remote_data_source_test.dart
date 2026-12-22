import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/features/saved/data/datasources/saved_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// The real API stack over a scripted adapter (no real network, rule 9).
import '../../../../helpers/fake_http_client_adapter.dart';
import '../../../auth/auth_api_harness.dart';
import '../../saved_fixtures.dart';

void main() {
  late AuthApiHarness api;
  late SavedRemoteDataSource remote;

  setUp(() {
    api = AuthApiHarness();
    // A signed-in student: every call carries the session's token.
    when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
    remote = SavedRemoteDataSource(api.client);
  });

  tearDown(() => api.dispose());

  group('list', () {
    test('wishlist_list_three_200: GET Wishlist with the token; three items '
        'in the server order', () async {
      api.adapter.enqueue(savedResponse('wishlist_list_three_200'));

      final items = await remote.list();

      expect(items.map((i) => i.programId), [367, 29, 272]);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'GET');
      expect(sent.path, ApiEndpoints.wishlist);
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('wishlist_list_empty_200: an empty list', () async {
      api.adapter.enqueue(savedResponse('wishlist_list_empty_200'));
      expect(await remote.list(), isEmpty);
    });

    test('the PROVISIONAL null-programme item parses (the repository drops '
        'it)', () async {
      api.adapter.enqueue(
        savedResponse('wishlist_item_null_program_PROVISIONAL'),
      );
      final items = await remote.list();
      expect(items.any((i) => i.program == null), isTrue);
    });

    test('prod_wishlist_list_empty_200 and prod_wishlist_list_two_200 (prod, '
        '2026-12-22)', () async {
      api.adapter
        ..enqueue(savedResponse('prod_wishlist_list_empty_200'))
        ..enqueue(savedResponse('prod_wishlist_list_two_200'));
      expect(await remote.list(), isEmpty);
      final items = await remote.list();
      expect(items.map((i) => i.programId), [2755, 54]);
      expect(items.every((i) => i.program != null), isTrue);
    });

    test('wishlist_no_token_401 → UnauthorizedException, and the session '
        'ends', () async {
      api.adapter.enqueue(savedResponse('wishlist_no_token_401'));
      final expired = expectLater(api.sessionExpired.stream, emits(anything));
      await expectLater(remote.list(), throwsA(isA<UnauthorizedException>()));
      await expired;
    });
  });

  group('add', () {
    test('wishlist_add_200: POST Wishlist/272 with no body; the entry '
        'parses', () async {
      api.adapter.enqueue(savedResponse('wishlist_add_200'));

      final entry = await remote.add(272);

      expect(entry?.id, 1);
      expect(entry?.programId, 272);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, ApiEndpoints.wishlistProgram(272));
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test(
      'prod_wishlist_add_200 (prod, 2026-12-22): POST Wishlist/54',
      () async {
        api.adapter.enqueue(savedResponse('prod_wishlist_add_200'));
        final entry = await remote.add(54);
        expect(entry?.id, 1);
        expect(entry?.programId, 54);
        expect(
          api.adapter.requests.single.path,
          ApiEndpoints.wishlistProgram(54),
        );
      },
    );

    test('wishlist_add_again_200: the same entry', () async {
      api.adapter.enqueue(savedResponse('wishlist_add_again_200'));
      final entry = await remote.add(272);
      expect(entry?.id, 1);
    });

    test(
      'wishlist_add_unknown_program_400 "Program not found." → null',
      () async {
        api.adapter.enqueue(savedResponse('wishlist_add_unknown_program_400'));
        expect(await remote.add(999999), isNull);
      },
    );

    test('another 400 stays a ServerException', () {
      // The remove reply's 400 is not the one add reads as "gone".
      api.adapter.enqueue(savedResponse('wishlist_remove_not_saved_400'));
      return expectLater(
        remote.add(1),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 400),
        ),
      );
    });

    test('401 → UnauthorizedException', () {
      api.adapter.enqueue(savedResponse('wishlist_no_token_401'));
      return expectLater(remote.add(1), throwsA(isA<UnauthorizedException>()));
    });
  });

  group('remove', () {
    test('wishlist_remove_200: DELETE Wishlist/367 with the token', () async {
      api.adapter.enqueue(savedResponse('wishlist_remove_200'));

      await remote.remove(367);

      final sent = api.adapter.requests.single;
      expect(sent.method, 'DELETE');
      expect(sent.path, ApiEndpoints.wishlistProgram(367));
      expect(sent.headers['Authorization'], 'Bearer token');
    });

    test('prod_wishlist_remove_200 (prod, 2026-12-22): DELETE Wishlist/586, '
        'data true', () async {
      api.adapter.enqueue(savedResponse('prod_wishlist_remove_200'));
      await remote.remove(586);
      final sent = api.adapter.requests.single;
      expect(sent.method, 'DELETE');
      expect(sent.path, ApiEndpoints.wishlistProgram(586));
    });

    test('wishlist_remove_not_saved_400 "Program is not in the wishlist." '
        'counts as removed', () async {
      api.adapter.enqueue(savedResponse('wishlist_remove_not_saved_400'));
      await remote.remove(367);
    });

    test('the message is read ignoring case and spaces', () async {
      api.adapter.enqueue(
        FakeResponse.json(const {
          'success': false,
          'message': '  PROGRAM is not in the WISHLIST. ',
          'data': null,
        }, statusCode: 400),
      );
      await remote.remove(367);
    });

    test('another 400 stays a ServerException', () {
      api.adapter.enqueue(savedResponse('wishlist_add_unknown_program_400'));
      return expectLater(
        remote.remove(1),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 400),
        ),
      );
    });

    test('401 → UnauthorizedException', () {
      api.adapter.enqueue(savedResponse('wishlist_no_token_401'));
      return expectLater(
        remote.remove(1),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });
}
