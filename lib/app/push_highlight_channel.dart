import 'dart:async';

/// Carries a push tap to a notifications list that is already open (spec 008
/// R12).
///
/// The list's route is not opened again for such a tap: the page stays and
/// its cubit runs the highlight flow once more. The tap router sends the
/// request, the cubit (made by DI with [requests]) listens. A broadcast
/// stream, so a list that is not open simply misses it; the tap router only
/// sends while the list is on top.
class PushHighlightChannel {
  final StreamController<int?> _requests = StreamController<int?>.broadcast();

  /// The notification to outline, or null to reload with nothing outlined.
  Stream<int?> get requests => _requests.stream;

  /// Asks the open list to run the highlight flow for [highlight].
  void request(int? highlight) => _requests.add(highlight);

  /// Closes the channel.
  Future<void> dispose() => _requests.close();
}
