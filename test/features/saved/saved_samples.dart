import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';

/// Small hand-made saved values for tests (spec 006).
abstract final class SavedSamples {
  /// A saved programme with entry id [entryId] (null: optimistic).
  static SavedProgramme row(
    int programmeId, {
    int? entryId,
    String name = 'Diploma in Accounting',
    DateTime? savedAt,
  }) => SavedProgramme(
    entryId: entryId ?? programmeId + 1000,
    programmeId: programmeId,
    savedAt: savedAt ?? DateTime.utc(2026, 11, 10, 12),
    name: name,
    universityId: 1,
    universityName: 'APU',
  );

  /// An optimistic row: no entry id yet.
  static SavedProgramme optimistic(int programmeId) => SavedProgramme(
    programmeId: programmeId,
    savedAt: DateTime.utc(2026, 11, 11),
    name: 'Diploma in Accounting',
    universityId: 1,
    universityName: 'APU',
  );
}
