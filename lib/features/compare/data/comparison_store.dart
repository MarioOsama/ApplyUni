import 'dart:async';

import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';

/// Holds the comparison in memory for the life of the app (spec 006,
/// research R4), and tells listeners about each change.
///
/// The programmes are public catalogue data, so this is deliberately not a
/// `UserDataScope`: sign-out and session expiry leave the comparison as it
/// is, and a guest can build one before signing in.
class ComparisonStore {
  final StreamController<Comparison> _changes =
      StreamController<Comparison>.broadcast(sync: true);

  Comparison _comparison = Comparison.empty;

  /// The comparison now.
  Comparison get current => _comparison;

  /// Every later change. Sync, so a cubit that reads [current] and then
  /// listens misses nothing.
  Stream<Comparison> get changes => _changes.stream;

  /// Makes [comparison] the current one; an equal one says nothing.
  void set(Comparison comparison) {
    if (comparison == _comparison) return;
    _comparison = comparison;
    _changes.add(comparison);
  }
}
