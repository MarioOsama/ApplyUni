import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:equatable/equatable.dart';

/// What was just sent, for the Sent screen (AP.13; spec 006 FR-015). The
/// selection is cleared on success, so the screen is given this instead.
class SentApplication extends Equatable {
  /// Creates a [SentApplication].
  SentApplication({
    required this.programmeName,
    required List<Offering> universities,
  }) : universities = List.unmodifiable(universities);

  /// The programme's name, as the catalogue spells it.
  final String programmeName;

  /// The universities it went to, in the order picked.
  final List<Offering> universities;

  @override
  List<Object?> get props => [programmeName, universities];
}
