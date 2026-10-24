import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';

/// Watches the device's connectivity for the offline banner (research R6).
///
/// The stream starts with the current status, read right away. After that a
/// change is emitted only once it has lasted the debounce duration (1 s by
/// default), so a brief drop such as a Wi-Fi to mobile hand-off shows
/// nothing. Repeated values are suppressed.
///
/// Errors from the platform stream are passed through without ending the
/// stream; consumers decide whether they matter.
class WatchConnectivityUseCase
    implements StreamUseCase<ConnectivityStatus, NoParams> {
  /// Creates the use case over [service]. [debounce] is how long a change
  /// must last before it is emitted.
  WatchConnectivityUseCase(
    ConnectivityService service, {
    Duration debounce = const Duration(seconds: 1),
  }) : _service = service,
       _debounce = debounce;

  final ConnectivityService _service;
  final Duration _debounce;

  /// Returns a new single-subscription stream on every call.
  ///
  /// Nothing is shared between calls: the use case is a lazy singleton and
  /// each page creates its own cubit, so a cached stream would fail with
  /// "already listened to" on the second page.
  @override
  Stream<ConnectivityStatus> call(NoParams params) {
    final controller = StreamController<ConnectivityStatus>();
    StreamSubscription<ConnectivityStatus>? changes;
    var changeEmitted = false;

    controller
      ..onListen = () {
        // Subscribed before the initial read completes, so a change made
        // meanwhile isn't missed.
        changes = _service.onStatusChanged
            // connectivity_plus repeats an unchanged status (on a hand-off,
            // or when a reconnected network validates 0.5-2 s later). A
            // repeat isn't a change, so it must not restart the debounce
            // window, or the banner could hide later than FR-026's 2 s.
            .distinct()
            .transform(_DebounceTransformer<ConnectivityStatus>(_debounce))
            .listen(
              (status) {
                changeEmitted = true;
                controller.add(status);
              },
              onError: controller.addError,
              onDone: () => unawaited(controller.close()),
            );
        unawaited(
          _readCurrentStatus().then((status) {
            // A debounced change is newer than this read, so a late initial
            // value must not overwrite it.
            if (status != null && !changeEmitted && !controller.isClosed) {
              controller.add(status);
            }
          }),
        );
      }
      // Not closed on cancel: a cancelled single-subscription controller
      // can't be listened to again, and its close() future only completes
      // after onCancel returns, so awaiting it here would never finish.
      ..onCancel = () => changes?.cancel();

    // `distinct` wraps the initial value and the changes together, so an
    // online -> offline -> online flap doesn't re-emit online.
    return controller.stream.distinct();
  }

  // connectivity_plus can throw a PlatformException here. The banner is
  // best-effort and the cubit starts online, so a failed read is skipped
  // instead of erroring the stream; the next change still comes through.
  Future<ConnectivityStatus?> _readCurrentStatus() async {
    try {
      return await _service.currentStatus();
    } on Object {
      return null;
    }
  }
}

/// Emits a value only once [duration] has passed with no newer value.
///
/// Hand-written because the approved packages include neither `rxdart` nor
/// `stream_transform`. Errors pass through at once and don't reset the
/// timer. When the source ends, a pending value is dropped: it never lasted
/// the full [duration].
class _DebounceTransformer<T> extends StreamTransformerBase<T, T> {
  const _DebounceTransformer(this.duration);

  final Duration duration;

  @override
  Stream<T> bind(Stream<T> stream) {
    final controller = StreamController<T>();
    StreamSubscription<T>? subscription;
    Timer? timer;

    controller
      ..onListen = () {
        subscription = stream.listen(
          (value) {
            timer?.cancel();
            timer = Timer(duration, () => controller.add(value));
          },
          onError: controller.addError,
          onDone: () {
            timer?.cancel();
            unawaited(controller.close());
          },
        );
      }
      // Cancelling must also stop the timer, or a pending value would fire
      // after the listener has gone (and leak the timer in widget tests).
      ..onCancel = () {
        timer?.cancel();
        return subscription?.cancel();
      };

    return controller.stream;
  }
}
