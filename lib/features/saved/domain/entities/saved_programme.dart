import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// A programme the student saved, with what the Saved list shows (spec 006,
/// data-model §3.1).
///
/// The list needs no catalogue call: the server's `program` summary holds
/// the name, university, logo, fee, level and field.
class SavedProgramme extends Equatable {
  /// Creates a [SavedProgramme].
  const SavedProgramme({
    required this.programmeId,
    required this.savedAt,
    required this.name,
    required this.universityId,
    required this.universityName,
    this.entryId,
    this.universityLogoUrl,
    this.fee,
    this.levelId,
    this.levelName,
    this.departmentId,
    this.departmentName,
  });

  /// The row for a programme the student just saved, before the server has
  /// answered: [entryId] is null and [savedAt] is [now] (the clock of the
  /// caller, so tests can pin it).
  ///
  /// The catalogue's programme carries no university logo, so
  /// [universityLogoUrl] stays null until the next load brings the server's
  /// summary.
  factory SavedProgramme.fromProgramme(Programme programme, {DateTime? now}) =>
      SavedProgramme(
        programmeId: programme.id,
        savedAt: now ?? DateTime.now(),
        name: programme.name,
        universityId: programme.university.id,
        universityName: programme.university.name,
        fee: programme.fee,
        levelId: programme.level.id,
        levelName: programme.level.name,
        departmentId: programme.departmentId,
        departmentName: programme.departmentName,
      );

  /// The server's id of this saved entry (`id`). Null for an optimistic row
  /// until the server's reply to the add gives it.
  final int? entryId;

  /// The programme's catalogue id (`programId`): what hearts match on.
  final int programmeId;

  /// When it was saved (`createdDate`).
  final DateTime savedAt;

  /// The programme's name, trimmed.
  final String name;

  /// The university's catalogue id.
  final int universityId;

  /// The university's name, as sent.
  final String universityName;

  /// The university's logo, resolved by the shared image rule; null when
  /// missing.
  final Uri? universityLogoUrl;

  /// The yearly fee as sent (`feePerYear`), or null.
  final String? fee;

  /// The study level's id (`degreeId`).
  final int? levelId;

  /// The study level's name (`degreeName`).
  final String? levelName;

  /// The department's id.
  final int? departmentId;

  /// The department's name.
  final String? departmentName;

  /// This row once the server has answered: [entryId] and [savedAt] are the
  /// server's.
  SavedProgramme confirmed({required int entryId, required DateTime savedAt}) =>
      SavedProgramme(
        entryId: entryId,
        programmeId: programmeId,
        savedAt: savedAt,
        name: name,
        universityId: universityId,
        universityName: universityName,
        universityLogoUrl: universityLogoUrl,
        fee: fee,
        levelId: levelId,
        levelName: levelName,
        departmentId: departmentId,
        departmentName: departmentName,
      );

  @override
  List<Object?> get props => [
    entryId,
    programmeId,
    savedAt,
    name,
    universityId,
    universityName,
    universityLogoUrl,
    fee,
    levelId,
    levelName,
    departmentId,
    departmentName,
  ];
}
