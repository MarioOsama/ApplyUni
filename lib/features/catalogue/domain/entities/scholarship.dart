import 'package:equatable/equatable.dart';

/// A programme's scholarship (spec 005, data-model §1, FR-020).
///
/// The screens show [text] when there is one, else "{percentage}%
/// scholarship". The fee figure never changes.
class Scholarship extends Equatable {
  /// Creates a [Scholarship]; at least one value is set.
  const Scholarship({this.text, this.percentage})
    : assert(text != null || percentage != null, 'one value is required');

  /// `scholarshipFeePerYear` trimmed; null when blank.
  final String? text;

  /// `scholarshipPercentage` when it is a number or a numeric string. Never
  /// seen filled, so its type isn't confirmed (plan, unconfirmed fields).
  final num? percentage;

  @override
  List<Object?> get props => [text, percentage];
}
