import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_unread_count_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/unread_badge_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchUnreadCount extends Mock implements WatchUnreadCountUseCase {}

void main() {
  late _MockWatchUnreadCount watch;
  late StreamController<int?> counts;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    watch = _MockWatchUnreadCount();
    counts = StreamController<int?>();
    when(() => watch.current).thenReturn(null);
    when(() => watch(any())).thenAnswer((_) => counts.stream);
  });

  // Not awaited: a controller nobody listens to never finishes closing.
  tearDown(() => unawaited(counts.close()));

  test('starts with the count the store holds now, before any event', () {
    when(() => watch.current).thenReturn(4);

    final cubit = UnreadBadgeCubit(watch);
    addTearDown(cubit.close);

    expect(cubit.state, const UnreadBadgeState(count: 4));
  });

  test('starts with no count when nothing is loaded', () {
    final cubit = UnreadBadgeCubit(watch);
    addTearDown(cubit.close);

    expect(cubit.state.count, isNull);
  });

  blocTest<UnreadBadgeCubit, UnreadBadgeState>(
    'follows the count: up, down, and null when the store is cleared',
    build: () => UnreadBadgeCubit(watch),
    act: (_) async {
      counts
        ..add(3)
        ..add(2)
        ..add(12)
        ..add(null);
      await pumpEventQueue();
    },
    expect: () => const [
      UnreadBadgeState(count: 3),
      UnreadBadgeState(count: 2),
      UnreadBadgeState(count: 12),
      UnreadBadgeState(),
    ],
  );

  test('cancels its subscription when closed', () async {
    final cubit = UnreadBadgeCubit(watch);

    await cubit.close();

    expect(counts.hasListener, isFalse);
  });
}
