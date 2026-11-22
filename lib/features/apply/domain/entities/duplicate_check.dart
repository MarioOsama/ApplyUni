import 'package:equatable/equatable.dart';

/// What the duplicate check found for a selection (spec 006, FR-017;
/// data-model §2.6; research R8, R16).
class DuplicateCheck extends Equatable {
  /// Creates a [DuplicateCheck].
  const DuplicateCheck({
    required this.alreadyApplied,
    required this.checked,
    required this.seenRecordIds,
  });

  /// The check that couldn't run (the list didn't load, or it took too
  /// long): nothing is marked and there is no baseline.
  static const DuplicateCheck unchecked = DuplicateCheck(
    alreadyApplied: {},
    checked: false,
    seenRecordIds: {},
  );

  /// The universities the student already applied to for this programme
  /// (the caller intersects them with the current selection).
  final Set<int> alreadyApplied;

  /// Whether the list loaded in time; false means "no warnings", not "no
  /// duplicates".
  final bool checked;

  /// The ids of every record the check loaded: the baseline for the
  /// lost-reply check, where a record in it never counts as "the send
  /// arrived" (FR-018).
  final Set<int> seenRecordIds;

  @override
  List<Object?> get props => [alreadyApplied, checked, seenRecordIds];
}
