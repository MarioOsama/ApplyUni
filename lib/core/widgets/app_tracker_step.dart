import 'package:flutter/foundation.dart';

/// One step of an `AppTrackerTimeline`: its label and, once reached, the
/// date it happened.
///
/// A plain value, so features map their own status models onto it and the
/// timeline stays free of domain types (contract rule 1).
@immutable
class AppTrackerStep {
  /// Creates a step with a caller-localized [label] and an optional,
  /// already formatted [date].
  const AppTrackerStep({required this.label, this.date});

  /// The step's name, such as "Applied to university".
  final String label;

  /// When the step was reached, formatted by the caller for the active
  /// locale. Upcoming steps never show it, as in the design.
  final String? date;

  @override
  bool operator ==(Object other) =>
      other is AppTrackerStep && other.label == label && other.date == date;

  @override
  int get hashCode => Object.hash(label, date);
}
