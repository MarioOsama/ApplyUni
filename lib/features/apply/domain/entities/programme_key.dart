import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// What makes two catalogue records "the same programme" (spec 006,
/// FR-002; data-model §1.1; research R16): the same level, the same
/// department and the same name, with case and spacing ignored.
///
/// Each record belongs to one university, so this is how apply finds the
/// other universities that offer what the student chose.
///
/// The department is part of the key because the server checks every item
/// of one send against the single `departmentId` the app sends, and
/// refuses a programme that belongs to another one ("program does not
/// belong to department N"). So the same name under another department
/// is a different programme for apply (Maro, 2026-11-21: "same department
/// only"). PROVISIONAL: it holds until the backend accepts one department
/// per item.
///
/// The "already applied" and lost-reply checks do not use the department:
/// they match past applications by [normalisedName] alone (R16).
class ProgrammeKey extends Equatable {
  /// The key of a programme named [name] at level [levelId] in the
  /// department [departmentId].
  ProgrammeKey(String name, this.levelId, this.departmentId)
    : normalisedName = normalise(name);

  /// The key of [programme].
  ProgrammeKey.of(Programme programme)
    : this(programme.name, programme.level.id, programme.departmentId);

  /// The name trimmed, its inner whitespace runs collapsed to one space,
  /// lower-cased (no locale: the catalogue's names are compared as data).
  final String normalisedName;

  /// The level's catalogue id.
  final int levelId;

  /// The department's catalogue id.
  final int departmentId;

  static final RegExp _spaces = RegExp(r'\s+');

  /// [name] as the key compares it.
  static String normalise(String name) =>
      name.trim().replaceAll(_spaces, ' ').toLowerCase();

  @override
  List<Object?> get props => [normalisedName, levelId, departmentId];
}
