import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'connectivity_state.freezed.dart';

/// The device's connectivity, held by `ConnectivityCubit`.
@freezed
abstract class ConnectivityState with _$ConnectivityState {
  /// Creates a [ConnectivityState]; [status] defaults to online, so no
  /// banner shows before the first reading arrives.
  const factory ConnectivityState({
    @Default(ConnectivityStatus.online) ConnectivityStatus status,
  }) = _ConnectivityState;
}
