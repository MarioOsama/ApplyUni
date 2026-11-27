import 'package:apply_uni_app/app/dev/apply/apply_preview_samples.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';

/// The hand-made applications the Applications screens show (spec 007,
/// T066), over [ApplyPreviewSamples]' catalogue so the field, the level, the
/// fees and the university names resolve as the real catalogue would.
///
/// Every name is made up. No university has a logo address: an image would
/// be a request, and the screens send none.
abstract final class ApplicationsPreviewSamples {
  /// An application for Computer Science at three listed universities, one
  /// with a long name and one with an Arabic name.
  static const int computerScienceId = 101;

  /// An application for Software Engineering at two universities.
  static const int softwareEngineeringId = 102;

  /// An application the catalogue knows nothing about: no field, no level,
  /// no fee, and a university it doesn't list (MA.2 without labels).
  static const int unknownId = 103;

  /// An application whose programme name is very long, at one university.
  static const int longNameId = 104;

  /// An id no application has (MA.7).
  static const int missingId = 99999999;

  static AppliedUniversity _at(
    int universityId,
    int programmeId,
    String programmeName,
  ) => AppliedUniversity(
    universityId: universityId,
    programmeId: programmeId,
    programmeName: programmeName,
    universityName: universityId == ApplyPreviewSamples.unlistedId
        ? ApplyPreviewSamples.unlistedName
        : ApplyPreviewSamples.universityById(universityId)?.name,
  );

  /// The student's applications, newest first.
  static final List<ApplicationSummary> applications = [
    ApplicationSummary(
      id: computerScienceId,
      departmentId: 20,
      sentOn: DateTime(2026, 11, 24),
      programmeName: ApplyPreviewSamples.computerScience,
      firstProgrammeId: 201,
      universities: [
        for (final id in const [1, 2, 4])
          _at(id, 200 + id, ApplyPreviewSamples.computerScience),
      ],
    ),
    ApplicationSummary(
      id: softwareEngineeringId,
      departmentId: 20,
      sentOn: DateTime(2026, 11, 12),
      programmeName: ApplyPreviewSamples.softwareEngineering,
      firstProgrammeId: 304,
      universities: [
        for (final id in const [4, 2])
          _at(id, 300 + id, ApplyPreviewSamples.softwareEngineering),
      ],
    ),
    ApplicationSummary(
      id: unknownId,
      departmentId: 999,
      sentOn: DateTime(2026, 10, 30),
      programmeName: 'Programme the catalogue no longer lists',
      firstProgrammeId: 9001,
      universities: [
        _at(
          ApplyPreviewSamples.unlistedId,
          9001,
          'Programme the catalogue no longer lists',
        ),
      ],
    ),
    ApplicationSummary(
      id: longNameId,
      departmentId: 20,
      sentOn: DateTime(2026, 9, 3),
      programmeName:
          'Bachelor of Computer Science (Hons) in Artificial Intelligence, '
          'Data Analytics and Cloud Computing, with an Industrial Placement',
      firstProgrammeId: 205,
      universities: [_at(5, 205, 'Bachelor of Computer Science (Hons)')],
    ),
  ];

  /// The application with [id], or null.
  static ApplicationSummary? byId(int id) {
    for (final application in applications) {
      if (application.id == id) return application;
    }
    return null;
  }
}
