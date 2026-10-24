import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the device's connectivity for the offline banner.
///
/// Route-scoped: each page that shows the banner creates its own cubit,
/// which starts watching on creation and stops when the page goes away.
class ConnectivityCubit extends Cubit<ConnectivityState> {
  /// Creates the cubit online and starts watching through
  /// [watchConnectivity].
  ConnectivityCubit({required WatchConnectivityUseCase watchConnectivity})
    : super(const ConnectivityState()) {
    _subscription = watchConnectivity(const NoParams()).listen(
      (status) => emit(ConnectivityState(status: status)),
      // A platform error says nothing about whether the device is offline,
      // so the last known state is kept; the banner is best-effort.
      onError: (Object _) {},
    );
  }

  late final StreamSubscription<ConnectivityStatus> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
