import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:equatable/equatable.dart';

/// What makes two catalogue records "the same programme" (spec 006,
/// FR-002; data-model §1.1): the same level and the same name, with case
/// and spacing ignored.
///
/// Each record belongs to one university, so this is how apply finds the
/// other universities that offer what the student chose.
class ProgrammeKey extends Equatable {
  /// The key of a programme named [name] at level [levelId].
  ProgrammeKey(String name, this.levelId) : normalisedName = normalise(name);

  /// The key of [programme].
  ProgrammeKey.of(Programme programme)
    : this(programme.name, programme.level.id);

  /// The name trimmed, its inner whitespace runs collapsed to one space,
  /// lower-cased (no locale: the catalogue's names are compared as data).
  final String normalisedName;

  /// The level's catalogue id.
  final int levelId;

  static final RegExp _spaces = RegExp(r'\s+');

  /// [name] as the key compares it.
  static String normalise(String name) =>
      name.trim().replaceAll(_spaces, ' ').toLowerCase();

  @override
  List<Object?> get props => [normalisedName, levelId];
}
