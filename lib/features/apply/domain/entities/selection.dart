import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// The programme the student is applying for and the universities picked
/// for it (spec 006, data-model §2.2).
///
/// Invariants, checked in debug builds: 1 to [max] universities, each once,
/// each offering a programme with the subject's [key]. The key includes the
/// department, so every offering shares the subject's department, the one
/// `departmentId` of the send (research R16). No selection at all is a null
/// one, never an empty one.
class Selection extends Equatable {
  /// Creates a selection of [universities] for [subject].
  Selection({
    required this.subject,
    required this.startUniversityId,
    required List<Offering> universities,
  }) : universities = List.unmodifiable(universities),
       key = ProgrammeKey.of(subject),
       assert(
         universities.isNotEmpty && universities.length <= max,
         'A selection holds 1 to $max universities',
       ),
       assert(
         universities.map((o) => o.universityId).toSet().length ==
             universities.length,
         'Each university once',
       ),
       assert(
         universities.every(
           (o) => ProgrammeKey.of(o.programme) == ProgrammeKey.of(subject),
         ),
         "Every university offers the subject's programme",
       );

  /// The most universities one application goes to (FR-004).
  static const int max = 5;

  /// The record the student started from: its name, level and field.
  final Programme subject;

  /// [subject]'s key: what every picked university offers.
  final ProgrammeKey key;

  /// The university the student started from, tagged "Your pick". It
  /// stays the start even once unticked.
  final int startUniversityId;

  /// The picked universities, in the order picked.
  final List<Offering> universities;

  /// How many universities are picked.
  int get count => universities.length;

  /// Whether [max] universities are picked.
  bool get isFull => count >= max;

  /// Whether the university with [universityId] is picked.
  bool contains(int universityId) =>
      universities.any((o) => o.universityId == universityId);

  /// This selection with [universities] instead.
  Selection withUniversities(List<Offering> universities) => Selection(
    subject: subject,
    startUniversityId: startUniversityId,
    universities: universities,
  );

  @override
  List<Object?> get props => [subject, startUniversityId, universities];
}
