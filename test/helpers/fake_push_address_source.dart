import 'dart:async';

import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';

/// The address [FakePushAddressSource] hands out by default.
const String fakePushAddress = 'push-address-secret';

/// A [PushAddressSource] for auth's sign-in tests (spec 008 T037): it records
/// what it was asked, in order, and can be slow, fail or never answer.
class FakePushAddressSource implements PushAddressSource {
  /// What [addressForSignIn] returns; null means none.
  String? address = fakePushAddress;

  /// What [addressForSignIn] waits before answering, ignoring its deadline.
  Duration? delay;

  /// Thrown by [addressForSignIn] when set.
  Exception? error;

  /// Thrown by [markAddressInUse] when set.
  Exception? markError;

  /// Whether [addressForSignIn] never answers.
  bool hang = false;

  /// What happened, in order: `address`, `mark`, `current`, `release`.
  final List<String> events = [];

  /// The deadline of every [addressForSignIn] call.
  final List<Duration> timeouts = [];

  @override
  Future<String?> addressForSignIn({required Duration timeout}) async {
    events.add('address');
    timeouts.add(timeout);
    if (hang) await Completer<void>().future;
    final wait = delay;
    if (wait != null) await Future<void>.delayed(wait);
    final failure = error;
    if (failure != null) throw failure;
    return address;
  }

  @override
  Future<void> markAddressInUse() async {
    events.add('mark');
    final failure = markError;
    if (failure != null) throw failure;
  }

  @override
  String? currentAddress() {
    events.add('current');
    return address;
  }

  @override
  Future<void> releaseAddress() async {
    events.add('release');
  }
}
