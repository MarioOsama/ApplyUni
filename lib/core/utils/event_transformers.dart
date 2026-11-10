/// Event transformers for blocs, written by hand because `bloc_concurrency`
/// and `rxdart` aren't approved packages (spec 005, research R9 and R11).
library;

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Handles one event at a time, in arrival order.
///
/// Bloc's default runs handlers concurrently, so a repeat would pass a
/// handler's state check while the first one still waits (003
/// data-model §7). It is `bloc_concurrency`'s `sequential()`.
EventTransformer<E> sequential<E>() =>
    (events, mapper) => events.asyncExpand(mapper);

/// Handles only the last event of a burst, once [duration] has passed with
/// no newer event, and drops the result of a handler a newer event replaces.
///
/// Used by search: each result comes from the newest text, so a slow older
/// result can never overwrite a newer one (spec 005 FR-006).
EventTransformer<E> debounce<E>(Duration duration) =>
    (events, mapper) => _switchMap(_debounced(events, duration), mapper);

/// Drops an event that arrives while the previous one is still handled.
///
/// Used for "load the next page": a second request while one is on the
/// wire would ask for the same page twice (spec 005 research R9).
EventTransformer<E> droppable<E>() => (events, mapper) {
  late StreamController<E> controller;
  StreamSubscription<E>? outer;
  StreamSubscription<E>? inner;
  var outerDone = false;
  controller = StreamController<E>(
    sync: true,
    onListen: () {
      outer = events.listen(
        (event) {
          if (inner != null) return;
          inner = mapper(event).listen(
            controller.add,
            onError: controller.addError,
            onDone: () {
              inner = null;
              if (outerDone) unawaited(controller.close());
            },
          );
        },
        onError: controller.addError,
        onDone: () {
          outerDone = true;
          if (inner == null) unawaited(controller.close());
        },
      );
    },
    onCancel: () async {
      await inner?.cancel();
      await outer?.cancel();
    },
  );
  return controller.stream;
};

// Emits an event only once [duration] passes with no newer one. A pending
// event is dropped when the source closes (the bloc is closing).
Stream<E> _debounced<E>(Stream<E> source, Duration duration) {
  late StreamController<E> controller;
  StreamSubscription<E>? subscription;
  Timer? timer;
  controller = StreamController<E>(
    sync: true,
    onListen: () {
      subscription = source.listen(
        (event) {
          timer?.cancel();
          timer = Timer(duration, () => controller.add(event));
        },
        onError: controller.addError,
        onDone: () {
          timer?.cancel();
          unawaited(controller.close());
        },
      );
    },
    onCancel: () async {
      timer?.cancel();
      await subscription?.cancel();
    },
  );
  return controller.stream;
}

// Maps each event to a stream and cancels the previous one's subscription.
// Cancelling a handler's stream cancels its emitter, so its later emits are
// ignored (that is how bloc's own restartable transformer works).
Stream<T> _switchMap<S, T>(Stream<S> source, Stream<T> Function(S) mapper) {
  late StreamController<T> controller;
  StreamSubscription<S>? outer;
  StreamSubscription<T>? inner;
  var outerDone = false;
  controller = StreamController<T>(
    sync: true,
    onListen: () {
      outer = source.listen(
        (event) {
          final previous = inner;
          if (previous != null) unawaited(previous.cancel());
          late final StreamSubscription<T> current;
          current = mapper(event).listen(
            controller.add,
            onError: controller.addError,
            onDone: () {
              if (!identical(inner, current)) return;
              inner = null;
              if (outerDone) unawaited(controller.close());
            },
          );
          inner = current;
        },
        onError: controller.addError,
        onDone: () {
          outerDone = true;
          if (inner == null) unawaited(controller.close());
        },
      );
    },
    onCancel: () async {
      await inner?.cancel();
      await outer?.cancel();
    },
  );
  return controller.stream;
}
