import 'package:equatable/equatable.dart';

/// A programme the student ticked in the Saved list's pick mode (F.2).
class ComparisonPick extends Equatable {
  /// Creates a [ComparisonPick].
  const ComparisonPick(this.programmeId, this.name);

  /// The programme's catalogue id.
  final int programmeId;

  /// Its name as the Saved row shows it, for the "left the catalogue"
  /// notice when the lookup finds it gone.
  final String name;

  @override
  List<Object?> get props => [programmeId, name];
}
