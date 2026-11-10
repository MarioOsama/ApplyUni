import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_page.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';

/// Small hand-made catalogue values for domain and presentation tests.
/// Parsing tests use the captured fixtures instead.
abstract final class CatalogueSamples {
  /// A university with every optional value set.
  static University university({int id = 1, String name = 'جامعة APU'}) =>
      University(
        id: id,
        name: name,
        country: 'Malaysia',
        location: 'Kuala Lumpur',
        programmeCount: 30,
        studentCount: 13000,
        feeFrom: '7000',
      );

  /// Diploma (id 6), as `/degrees` sends it.
  static const Level diploma = Level(
    id: 6,
    nameEn: 'Diploma',
    nameAr: 'دبلومه',
  );

  /// Bachelor (id 5).
  static const Level bachelor = Level(
    id: 5,
    nameEn: 'Bachelor',
    nameAr: 'بكالوريوس',
  );

  /// The accounting field, three department ids.
  static const Field accounting = Field(
    id: 1,
    key: 'accounting, banking, finance',
    displayName: 'Accounting, banking, finance',
    departmentIds: [1, 173, 190],
  );

  /// A programme of [universityId] at [levelId].
  static Programme programme({
    int id = 23,
    int universityId = 1,
    String universityName = 'جامعة APU',
    int levelId = 6,
  }) => Programme(
    id: id,
    name: 'Diploma in Accounting',
    university: UniversityRef(id: universityId, name: universityName),
    level: LevelRef(id: levelId, name: 'Diploma'),
    departmentId: 1,
    departmentName: 'ACCOUNTING, BANKING, FINANCE',
    fee: '5800',
  );

  /// A page holding [items].
  static ProgrammePage page(
    List<Programme> items, {
    int page = 1,
    int lastPage = 1,
    int? total,
  }) => ProgrammePage(
    items: items,
    page: page,
    lastPage: lastPage,
    total: total ?? items.length,
  );

  /// The longest university name in `universities_all_200.json`, for the
  /// text-scale checks (tasks.md, PTS 1).
  static const String longestUniversityName =
      'Universiti Poly-Tech Malaysia (UPTM)';

  /// A university with only an id and a name: every optional value null
  /// (FR-003).
  static University bareUniversity({int id = 35, String name = 'IMU'}) =>
      University(id: id, name: name);

  /// An Explore overview with [universities] (two by default), Diploma and
  /// Bachelor, and [fields] (the accounting field by default).
  static ExploreOverview overview({
    List<University>? universities,
    List<Field>? fields,
  }) => ExploreOverview(
    universities:
        universities ?? [university(), university(id: 2, name: 'UCSI')],
    levels: const [diploma, bachelor],
    fields: fields ?? const [accounting],
    totalProgrammes: 2565,
    programmesPerLevel: const {6: 400, 5: 900},
  );
}
