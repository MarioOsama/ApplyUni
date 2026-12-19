import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';

/// The hand-made catalogue the Apply screens show (spec 006, T079): seven
/// universities offering one programme (one with a long name, one with an
/// Arabic name, one that isn't in the universities list), and two other
/// programmes for AP.2's switch.
///
/// No value has a logo or photo URL: an image would be a request, and the
/// screens send none.
abstract final class ApplyPreviewSamples {
  /// The programme most entries apply for.
  static const String computerScience = 'Bachelor of Computer Science (Hons)';

  /// A programme three of the universities offer (AP.2: some kept).
  static const String softwareEngineering =
      'Bachelor of Software Engineering (Hons)';

  /// A programme only one university offers (AP.2: none kept).
  static const String diplomaIt = 'Diploma in Information Technology';

  /// The Bachelor level, as in the catalogue.
  static const LevelRef _bachelor = LevelRef(id: 5, name: 'Bachelor');

  /// The Diploma level.
  static const LevelRef _diploma = LevelRef(id: 6, name: 'Diploma');

  /// The user id of the sample student; the draft and Review agree on it.
  static const String userId = 'preview-student';

  /// A university id the list no longer has: the one the stub drops for
  /// FR-034.
  static const int droppedUniversityId = 3;

  /// The id of the programme every selection is for: Computer Science at
  /// the first university.
  static const int selectedProgrammeId = 201;

  /// The listed universities.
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
      description: 'A technology university in Kuala Lumpur.',
    ),
    University(
      id: 2,
      name: 'جامعة مالايا (UM)',
      category: 'Public university',
      country: 'Malaysia',
      location: 'Kuala Lumpur',
      programmeCount: 2,
      studentCount: 27000,
    ),
    University(id: 3, name: 'UCSI', country: 'Malaysia'),
    University(id: 4, name: "Taylor's University", country: 'Malaysia'),
    University(id: 5, name: 'Sunway University', country: 'Malaysia'),
    University(id: 6, name: 'Monash University Malaysia', country: 'Malaysia'),
  ];

  /// The id of the university the list doesn't have, and its name.
  static const int unlistedId = 7;

  /// The unlisted university's name.
  static const String unlistedName = 'Unlisted Institute of Technology';

  static UniversityRef _ref(int id) => UniversityRef(
    id: id,
    name: id == unlistedId
        ? unlistedName
        : universities.firstWhere((u) => u.id == id).name,
  );

  // Fees as the server sends them: "7000$", "6000 $" and a bare "5800" all
  // occur, and the app adds its own "/ year".
  static String _fee(int seed) => const [r'7000$', r'6000 $', '5800'][seed % 3];

  /// Computer Science at university [universityId]: id `200 + id`, with a
  /// fee at the odd ones only, so "the record with a fee" is exercised.
  static Programme computerScienceAt(int universityId) => Programme(
    id: 200 + universityId,
    name: computerScience,
    university: _ref(universityId),
    level: _bachelor,
    departmentId: 20,
    departmentName: 'COMPUTING & INFORMATION TECHNOLOGY',
    duration: const DurationYears(3),
    studyMode: 'Full time',
    fee: universityId.isOdd ? _fee(universityId) : null,
  );

  /// Software Engineering at [universityId]: id `300 + id`.
  static Programme softwareEngineeringAt(int universityId) => Programme(
    id: 300 + universityId,
    name: softwareEngineering,
    university: _ref(universityId),
    level: _bachelor,
    departmentId: 20,
    departmentName: 'COMPUTING & INFORMATION TECHNOLOGY',
    duration: const DurationYears(4),
    fee: _fee(universityId + 1),
  );

  /// The IT diploma at [universityId]: id `400 + id`.
  static Programme diplomaItAt(int universityId) => Programme(
    id: 400 + universityId,
    name: diplomaIt,
    university: _ref(universityId),
    level: _diploma,
    departmentId: 20,
    departmentName: 'COMPUTING & INFORMATION TECHNOLOGY',
    duration: const DurationYears(2),
  );

  /// Which universities offer each programme: the catalogue's records.
  static final List<Programme> programmes = [
    for (var id = 1; id <= unlistedId; id++) computerScienceAt(id),
    for (final id in const [1, 2, 4]) softwareEngineeringAt(id),
    diplomaItAt(5),
  ];

  /// The programme with [id], or null.
  static Programme? programmeById(int id) {
    for (final programme in programmes) {
      if (programme.id == id) return programme;
    }
    return null;
  }

  /// The listed university with [id], or null.
  static University? universityById(int id) {
    for (final university in universities) {
      if (university.id == id) return university;
    }
    return null;
  }

  /// [programme] as a row of Pick universities.
  static Offering offeringOf(Programme programme) =>
      Offering.of(programme, universityById(programme.university.id));

  /// The selection of the first [count] universities for Computer
  /// Science, started at the first one.
  static Selection selectionOf(int count) => Selection(
    subject: computerScienceAt(1),
    startUniversityId: 1,
    universities: [
      for (var id = 1; id <= count; id++) offeringOf(computerScienceAt(id)),
    ],
  );

  /// The student the entries are signed in as: an Egyptian number, as the
  /// app's own sign-up would store it.
  static const Student student = Student(
    firstName: 'Sample',
    lastName: 'Student',
    email: 'student@example.com',
    phoneNumber: '+201012345678',
    userId: userId,
  );

  /// A student with a Serbian phone: a country the sample server list
  /// doesn't hold (AP.8's country message).
  static const Student serbianStudent = Student(
    firstName: 'Sample',
    lastName: 'Student',
    email: 'student@example.com',
    phoneNumber: '+381601234567',
    userId: userId,
  );

  /// The country Review's seeded draft was picked as: not the phone's
  /// (Egypt), so the row shows the student's own pick.
  static const String homeCountryIso = 'SA';

  /// The server's list of countries as the previews serve it: the codes of
  /// countries the app has names for, with Serbia missing (as on the dev
  /// server, research R17). The server's own names are only a fallback.
  static const List<ApplyCountry> serverCountries = [
    ApplyCountry(code: 'AE', serverName: 'UNITED ARAB EMIRATES'),
    ApplyCountry(code: 'BH', serverName: 'BAHRAIN'),
    ApplyCountry(code: 'CA', serverName: 'CANADA'),
    ApplyCountry(code: 'DE', serverName: 'GERMANY'),
    ApplyCountry(code: 'EG', serverName: 'EGYPT'),
    ApplyCountry(code: 'GB', serverName: 'UNITED KINGDOM'),
    ApplyCountry(code: 'ID', serverName: 'INDONESIA'),
    ApplyCountry(code: 'IN', serverName: 'INDIA'),
    ApplyCountry(code: 'IQ', serverName: 'IRAQ'),
    ApplyCountry(code: 'JO', serverName: 'JORDAN'),
    ApplyCountry(code: 'KW', serverName: 'KUWAIT'),
    ApplyCountry(code: 'LB', serverName: 'LEBANON'),
    ApplyCountry(code: 'LY', serverName: 'LIBYA'),
    ApplyCountry(code: 'MA', serverName: 'MOROCCO'),
    ApplyCountry(code: 'MY', serverName: 'MALAYSIA'),
    ApplyCountry(code: 'OM', serverName: 'OMAN'),
    ApplyCountry(code: 'PK', serverName: 'PAKISTAN'),
    ApplyCountry(code: 'PS', serverName: 'PALESTINE'),
    ApplyCountry(code: 'QA', serverName: 'QATAR'),
    ApplyCountry(code: 'SA', serverName: 'SAUDI ARABIA'),
    ApplyCountry(code: 'SD', serverName: 'SUDAN'),
    ApplyCountry(code: 'TN', serverName: 'TUNISIA'),
    ApplyCountry(code: 'TR', serverName: 'TURKEY'),
    ApplyCountry(code: 'US', serverName: 'UNITED STATES'),
    ApplyCountry(code: 'YE', serverName: 'YEMEN'),
  ];

  /// A student with a name and no phone (AP.8's phone message).
  static const Student nameOnlyStudent = Student(
    firstName: 'Sample',
    lastName: 'Student',
    email: 'student@example.com',
    userId: userId,
  );

  /// A student whose phone is too short to be a number (AP.8).
  static const Student shortPhoneStudent = Student(
    firstName: '',
    lastName: '',
    email: 'student@example.com',
    phoneNumber: '123',
    userId: userId,
  );
}
