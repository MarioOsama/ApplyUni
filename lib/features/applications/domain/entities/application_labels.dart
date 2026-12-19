import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:equatable/equatable.dart';

/// What the catalogue adds to a card: its field and its level (spec 007,
/// research R4).
///
/// Both are optional: a card leaves out the part that is null.
class ApplicationLabels extends Equatable {
  /// Creates [ApplicationLabels].
  const ApplicationLabels({this.fieldName, this.level});

  /// No label found: what a failed or empty lookup gives.
  static const ApplicationLabels none = ApplicationLabels();

  /// The catalogue field's display name; null when no field has the
  /// application's department.
  final String? fieldName;

  /// The programme's level with both names, so the card picks by locale;
  /// null when the programme or the level is unknown.
  final Level? level;

  /// Whether neither label is known.
  bool get isEmpty => fieldName == null && level == null;

  @override
  List<Object?> get props => [fieldName, level];

  // Counts and ids only, like the entities these labels sit beside.
  @override
  String toString() =>
      'ApplicationLabels(hasField: ${fieldName != null}, '
      'levelId: ${level?.id})';
}
