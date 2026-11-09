import 'package:apply_uni_app/core/utils/event_transformers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

// Real time with short durations: `fake_async` isn't a direct dependency
// and isn't re-exported by flutter_test (no package changes in 005).
const _window = Duration(milliseconds: 30);

class _Event {
  const _Event(this.value, [this.work = Duration.zero]);
  final int value;
  final Duration work;
}

/// A bloc whose handler waits [_Event.work] and then emits the value, so the
/// tests can see which handlers ran and whose result was kept.
class _TestBloc extends Bloc<_Event, List<int>> {
  _TestBloc(EventTransformer<_Event> transformer) : super(const []) {
    on<_Event>((event, emit) async {
      handled.add(event.value);
      await Future<void>.delayed(event.work);
      emit([...state, event.value]);
    }, transformer: transformer);
  }

  final List<int> handled = [];
}

Future<void> _wait(Duration duration) => Future<void>.delayed(duration);

void main() {
  group('sequential', () {
    test('handles one event at a time, in order', () async {
      final bloc = _TestBloc(sequential())
        ..add(const _Event(1, Duration(milliseconds: 20)))
        ..add(const _Event(2));
      await pumpEventQueue();
      expect(bloc.handled, [1]);
      await _wait(const Duration(milliseconds: 40));
      expect(bloc.state, [1, 2]);
      await bloc.close();
    });
  });

  group('debounce', () {
    test('handles only the last event of a burst', () async {
      final bloc = _TestBloc(debounce(_window))
        ..add(const _Event(1))
        ..add(const _Event(2))
        ..add(const _Event(3));
      await _wait(_window ~/ 2);
      expect(bloc.handled, isEmpty);
      await _wait(_window * 2);
      expect(bloc.handled, [3]);
      expect(bloc.state, [3]);
      await bloc.close();
    });

    test('waits for a quiet window after each event', () async {
      final bloc = _TestBloc(debounce(_window))..add(const _Event(1));
      await _wait(_window ~/ 2);
      bloc.add(const _Event(2));
      await _wait(_window ~/ 2);
      expect(bloc.handled, isEmpty);
      await _wait(_window * 2);
      expect(bloc.handled, [2]);
      await bloc.close();
    });

    test('a newer event drops a slower older handler result', () async {
      final bloc = _TestBloc(debounce(_window))
        ..add(const _Event(1, Duration(milliseconds: 120)));
      await _wait(_window * 2);
      expect(bloc.handled, [1]);
      bloc.add(const _Event(2));
      await _wait(const Duration(milliseconds: 200));
      expect(bloc.handled, [1, 2]);
      expect(bloc.state, [2]);
      await bloc.close();
    });

    test('closing drops a pending event', () async {
      final bloc = _TestBloc(debounce(_window))..add(const _Event(1));
      await bloc.close();
      await _wait(_window * 2);
      expect(bloc.handled, isEmpty);
    });
  });

  group('droppable', () {
    test('drops events that arrive while one is handled', () async {
      final bloc = _TestBloc(droppable())
        ..add(const _Event(1, Duration(milliseconds: 40)))
        ..add(const _Event(2))
        ..add(const _Event(3));
      await _wait(const Duration(milliseconds: 80));
      expect(bloc.handled, [1]);
      expect(bloc.state, [1]);
      bloc.add(const _Event(4));
      await _wait(const Duration(milliseconds: 20));
      expect(bloc.state, [1, 4]);
      await bloc.close();
    });
  });
}
