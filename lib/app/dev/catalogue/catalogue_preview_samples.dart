import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field_results.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';

/// The hand-made catalogue the Catalogue screens show (spec 005, T074):
/// a few universities (one with a long name, one with only a name), three
/// levels, two fields, and programmes, one with every part P.10 draws and
/// one whose university isn't in the list.
///
/// No value has a photo or logo URL: an image would be a request, and the
/// screens send none. The dev server shows the real images.
abstract final class CataloguePreviewSamples {
  /// Diploma, Bachelor and Master, in study order.
  static const List<Level> levels = [
    Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلوم'),
    Level(id: 5, nameEn: 'Bachelor', nameAr: 'بكالوريوس'),
    Level(id: 7, nameEn: 'Master', nameAr: 'ماجستير'),
  ];

  /// Master: only one engineering programme, so Computing (U.3) and APU
  /// (P.3) have none at it.
  static const int emptyLevelId = 7;

  /// One of Computing's department ids: U.2's location names a field by
  /// any of them.
  static const int computingDepartmentId = 20;

  /// Engineering and Computing, then six with no programmes, so Explore
  /// shows its first 6 and "See all 8" (FR-041).
  static const List<Field> fields = [
    Field(
      id: 1,
      key: 'engineering',
      displayName: 'Engineering',
      departmentIds: [10, 11],
    ),
    Field(
      id: 2,
      key: 'computing & information technology',
      displayName: 'Computing & information technology',
      departmentIds: [20],
    ),
    Field(
      id: 3,
      key: 'accounting, banking, finance',
      displayName: 'Accounting, banking, finance',
      departmentIds: [30],
    ),
    Field(
      id: 4,
      key: 'agriculture',
      displayName: 'Agriculture',
      departmentIds: [40],
    ),
    Field(
      id: 5,
      key: 'architecture & built environment',
      displayName: 'Architecture & built environment',
      departmentIds: [50],
    ),
    Field(
      id: 6,
      key: 'art, design, multimedia',
      displayName: 'Art, design, multimedia',
      departmentIds: [60],
    ),
    Field(
      id: 7,
      key: 'artificial intelligence',
      displayName: 'Artificial Intelligence',
      departmentIds: [70],
    ),
    Field(
      id: 8,
      key: 'biomedical',
      displayName: 'Biomedical',
      departmentIds: [80],
    ),
  ];

  /// Every university in the list.
  static const List<University> universities = [
    University(
      id: 1,
      name: 'Asia Pacific University of Technology & Innovation (APU)',
      category: 'Private university',
      country: 'Malaysia',
      location: 'Kuala Lumpur',
      programmeCount: 4,
      studentCount: 13000,
      feeFrom: '22000',
      description:
          'A technology university in Kuala Lumpur, known for computing, '
          'engineering and business programmes taught in English, with '
          'students from more than 130 countries. Its campus in Technology '
          'Park Malaysia has labs for cyber security, data science and '
          'game development, and most programmes include an internship.',
    ),
    University(
      id: 2,
      name: 'جامعة مالايا (UM)',
      category: 'Public university',
      country: 'Malaysia',
      location: 'Kuala Lumpur',
      programmeCount: 2,
      studentCount: 27000,
      feeFrom: '18000',
    ),
    University(id: 3, name: 'UCSI'),
  ];

  /// The id of a university that isn't in the list (U.10).
  static const int missingUniversityId = 999;

  /// The id of a programme that doesn't exist (P.1's not found).
  static const int missingProgrammeId = 9999;

  /// A programme with every part P.10 draws.
  static const Programme fullProgramme = Programme(
    id: 101,
    name:
        'Bachelor of Software Engineering (Honours) with a specialism in '
        'Cloud Engineering',
    university: UniversityRef(
      id: 1,
      name: 'Asia Pacific University of Technology & Innovation (APU)',
    ),
    level: LevelRef(id: 5, name: 'Bachelor'),
    departmentId: 20,
    departmentName: 'COMPUTING & INFORMATION TECHNOLOGY',
    duration: DurationYears(3.5),
    studyMode: 'Full time',
    intakes: 'January, April, July, September',
    fee: 'RM 22,000 per year',
    scholarship: Scholarship(
      text: 'Merit scholarship for strong school results',
      percentage: 50,
    ),
    description:
        'Design, build and run software on the cloud. The first year '
        'covers programming, mathematics and systems; the second, software '
        'design and databases; the last, cloud platforms, a team project '
        'with an industry partner, and a final-year project.',
  );

  /// A programme with only the parts every programme has.
  static const Programme plainProgramme = Programme(
    id: 102,
    name: 'Diploma in Mechanical Engineering',
    university: UniversityRef(id: 2, name: 'جامعة مالايا (UM)'),
    level: LevelRef(id: 6, name: 'Diploma'),
    departmentId: 10,
    departmentName: 'ENGINEERING',
    duration: DurationText('2 years 4 months'),
  );

  /// A programme whose university isn't in the list.
  static const Programme unlistedProgramme = Programme(
    id: 103,
    name: 'Bachelor of Civil Engineering',
    university: UniversityRef(id: 88, name: 'Unlisted Institute of Technology'),
    level: LevelRef(id: 5, name: 'Bachelor'),
    departmentId: 11,
    departmentName: 'ENGINEERING',
    fee: 'RM 15,500 per year',
  );

  /// Every programme, the unlisted one included.
  static const List<Programme> programmes = [
    fullProgramme,
    plainProgramme,
    unlistedProgramme,
    Programme(
      id: 104,
      name: 'Bachelor of Computer Science (Honours)',
      university: UniversityRef(
        id: 1,
        name: 'Asia Pacific University of Technology & Innovation (APU)',
      ),
      level: LevelRef(id: 5, name: 'Bachelor'),
      departmentId: 20,
      departmentName: 'COMPUTING & INFORMATION TECHNOLOGY',
      duration: DurationYears(3),
      fee: 'RM 21,000 per year',
    ),
    Programme(
      id: 105,
      name: 'Diploma in Information Technology',
      university: UniversityRef(
        id: 1,
        name: 'Asia Pacific University of Technology & Innovation (APU)',
      ),
      level: LevelRef(id: 6, name: 'Diploma'),
      departmentId: 20,
      departmentName: 'COMPUTING & INFORMATION TECHNOLOGY',
      duration: DurationYears(2),
    ),
    Programme(
      id: 106,
      name: 'Master of Engineering Management',
      university: UniversityRef(id: 2, name: 'جامعة مالايا (UM)'),
      level: LevelRef(id: 7, name: 'Master'),
      departmentId: 10,
      departmentName: 'ENGINEERING',
      duration: DurationYears(1.5),
    ),
  ];

  /// Explore's overview over these values.
  static const ExploreOverview overview = ExploreOverview(
    universities: universities,
    levels: levels,
    fields: fields,
    totalProgrammes: 6,
    programmesPerLevel: {6: 2, 5: 3, 7: 1},
  );

  /// Explore with no universities and no fields.
  static const ExploreOverview emptyOverview = ExploreOverview(
    universities: [],
    levels: [],
    fields: [],
    totalProgrammes: 0,
    programmesPerLevel: {},
  );

  /// The programmes of [fieldId] at [levelId], grouped by university, the
  /// unlisted one with no university card.
  static FieldResults fieldResults(int fieldId, int? levelId) {
    final field = fields.firstWhere((f) => f.id == fieldId);
    final groups = <int, List<Programme>>{};
    for (final programme in programmes) {
      if (!field.departmentIds.contains(programme.departmentId)) continue;
      if (levelId != null && programme.level.id != levelId) continue;
      groups.putIfAbsent(programme.university.id, () => []).add(programme);
    }
    return FieldResults(
      field: field,
      levelId: levelId,
      groups: [
        for (final MapEntry(key: id, value: list) in groups.entries)
          UniversityProgrammes(
            university: list.first.university,
            listed: universityById(id),
            programmes: list,
          ),
      ],
    );
  }

  /// The listed university with [id], or null.
  static University? universityById(int id) {
    for (final university in universities) {
      if (university.id == id) return university;
    }
    return null;
  }
}
