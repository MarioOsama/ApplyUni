import 'package:equatable/equatable.dart';

/// How long a programme lasts, as the domain reads the catalogue's text
/// (spec 005, data-model §1; Maro, 2026-11-07). The screens pick the
/// words.
sealed class ProgrammeDuration extends Equatable {
  const ProgrammeDuration();
}

/// A bare number of years above 0 and at most 10, such as 3 or 1.5. Shown
/// with the `durationYears` plural.
final class DurationYears extends ProgrammeDuration {
  /// Creates a [DurationYears].
  const DurationYears(this.years);

  /// The number of years.
  final num years;

  @override
  List<Object?> get props => [years];
}

/// Any other text, trimmed, such as "Full time: 1 year | Part time: 2
/// years". Shown as sent, left to right.
final class DurationText extends ProgrammeDuration {
  /// Creates a [DurationText].
  const DurationText(this.text);

  /// The text as sent, trimmed.
  final String text;

  @override
  List<Object?> get props => [text];
}
