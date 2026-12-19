import 'dart:async';

import 'package:apply_uni_app/features/catalogue/data/catalogue_memory_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CatalogueMemoryCache cache;

  setUp(() => cache = CatalogueMemoryCache());

  test('two callers during one load share it', () async {
    var loads = 0;
    final gate = Completer<int>();
    Future<int> load() {
      loads++;
      return gate.future;
    }

    final first = cache.getOrLoad('universities', load);
    final second = cache.getOrLoad('universities', load);
    gate.complete(7);

    expect(await first, 7);
    expect(await second, 7);
    expect(loads, 1);
  });

  test('a stored value is served without loading again', () async {
    var loads = 0;
    Future<int> load() async => ++loads;

    expect(await cache.getOrLoad('k', load), 1);
    expect(await cache.getOrLoad('k', load), 1);
    expect(loads, 1);
  });

  test('a failure is not kept: the next call loads again', () async {
    var loads = 0;
    Future<int> load() async {
      loads++;
      if (loads == 1) throw StateError('offline');
      return loads;
    }

    await expectLater(cache.getOrLoad('k', load), throwsStateError);
    expect(await cache.getOrLoad('k', load), 2);
    expect(loads, 2);
  });

  test('a load that throws synchronously fails the future', () async {
    await expectLater(
      cache.getOrLoad<int>('k', () => throw StateError('bug')),
      throwsStateError,
    );
    expect(await cache.getOrLoad('k', () async => 1), 1);
  });

  test('refresh loads again and replaces the entry', () async {
    var loads = 0;
    Future<int> load() async => ++loads;

    await cache.getOrLoad('k', load);
    expect(await cache.getOrLoad('k', load, refresh: true), 2);
    expect(await cache.getOrLoad('k', load), 2);
  });

  test(
    'an old load failing after a refresh keeps the refreshed entry',
    () async {
      final old = Completer<int>();
      final oldResult = cache.getOrLoad('k', () => old.future);
      expect(await cache.getOrLoad('k', () async => 5, refresh: true), 5);

      old.completeError(StateError('late failure'));
      await expectLater(oldResult, throwsStateError);

      expect(await cache.getOrLoad('k', () async => 9), 5);
    },
  );

  test('different keys are separate', () async {
    expect(await cache.getOrLoad(('field', 1), () async => 'a'), 'a');
    expect(await cache.getOrLoad(('field', 2), () async => 'b'), 'b');
    expect(await cache.getOrLoad(('field', 1), () async => 'c'), 'a');
  });
}
