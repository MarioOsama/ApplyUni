import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// What switching the selection to another programme would do, for the
/// "Switch programme?" sheet (AP.2; spec 006, data-model §2.2).
class SwitchPreview extends Equatable {
  /// Creates a [SwitchPreview].
  const SwitchPreview({
    required this.newSubject,
    required this.kept,
    required this.removed,
    this.added,
  });

  /// The programme the student wants to apply for instead.
  final Programme newSubject;

  /// The picked universities that offer [newSubject] too, with their own
  /// record of it.
  final List<Offering> kept;

  /// The picked universities that don't offer [newSubject].
  final List<Offering> removed;

  /// The university [newSubject] was opened at, added when there is room
  /// and it isn't already kept.
  final Offering? added;

  @override
  List<Object?> get props => [newSubject, kept, removed, added];
}
