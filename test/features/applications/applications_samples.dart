import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';

import '../catalogue/catalogue_samples.dart';

/// Samples for the applications screens' tests (spec 007).
abstract final class ApplicationsSamples {
  /// A programme name long enough to wrap (tasks.md, PTS 1).
  static const String longProgramme =
      'Bachelor of Mechanical Engineering with Honours';

  /// A field name long enough to wrap.
  static const String longField =
      'Engineering, manufacturing, construction and technology';

  /// The Diploma level, with its Arabic name.
  static const Level diploma = Level(
    id: 6,
    nameEn: 'Diploma',
    nameAr: 'دبلومه',
  );

  /// "Accounting, banking & finance · Diploma".
  static const ApplicationLabels accounting = ApplicationLabels(
    fieldName: 'Accounting, banking & finance',
    level: diploma,
  );

  /// [count] universities, the first named [firstName].
  static List<AppliedUniversity> universities(
    int count, {
    String? firstName,
  }) => [
    for (var i = 0; i < count; i++)
      AppliedUniversity(
        universityId: 100 + i,
        programmeId: 900 + i,
        programmeName: 'Diploma in Accounting',
        universityName: i == 0 && firstName != null ? firstName : 'APU $i',
      ),
  ];

  /// An application sent on 12 October 2026 to [universityCount]
  /// universities.
  static ApplicationSummary application({
    int id = 1,
    int universityCount = 3,
    String? programmeName = 'Diploma in Accounting',
    DateTime? sentOn,
    String? firstUniversity,
  }) => ApplicationSummary(
    id: id,
    departmentId: 7,
    sentOn: sentOn ?? DateTime(2026, 10, 12),
    programmeName: programmeName,
    firstProgrammeId: universityCount == 0 ? null : 900,
    universities: universities(universityCount, firstName: firstUniversity),
  );

  /// The longest university name in the catalogue fixture.
  static const String longUniversity = CatalogueSamples.longestUniversityName;
}
