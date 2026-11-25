import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:flutter_test/flutter_test.dart';

const _university = AppliedUniversity(
  universityId: 1,
  programmeId: 29,
  programmeName: 'Secret Programme Name',
  universityName: 'Secret University',
  logoUrl: 'https://example.com/secret-logo.webp',
);

final _summary = ApplicationSummary(
  id: 25,
  departmentId: 1,
  sentOn: DateTime(2026, 11, 25),
  programmeName: 'Secret Programme Name',
  firstProgrammeId: 29,
  universities: const [_university],
);

void main() {
  group('equality', () {
    test('AppliedUniversity compares by value', () {
      expect(
        _university,
        const AppliedUniversity(
          universityId: 1,
          programmeId: 29,
          programmeName: 'Secret Programme Name',
          universityName: 'Secret University',
          logoUrl: 'https://example.com/secret-logo.webp',
        ),
      );
      expect(
        _university,
        isNot(const AppliedUniversity(universityId: 2, programmeId: 29)),
      );
    });

    test('ApplicationSummary compares by value, universities included', () {
      final same = ApplicationSummary(
        id: 25,
        departmentId: 1,
        sentOn: DateTime(2026, 11, 25),
        programmeName: 'Secret Programme Name',
        firstProgrammeId: 29,
        universities: const [_university],
      );
      expect(_summary, same);
      expect(
        _summary,
        isNot(
          ApplicationSummary(
            id: 25,
            departmentId: 1,
            sentOn: DateTime(2026, 11, 26),
            universities: const [_university],
          ),
        ),
      );
    });

    test('ApplicationLabels compares by value and knows when it is empty', () {
      const level = Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه');
      expect(
        const ApplicationLabels(fieldName: 'Accounting', level: level),
        const ApplicationLabels(fieldName: 'Accounting', level: level),
      );
      expect(ApplicationLabels.none.isEmpty, isTrue);
      expect(const ApplicationLabels(fieldName: 'A').isEmpty, isFalse);
      expect(const ApplicationLabels(level: level).isEmpty, isFalse);
    });
  });

  group('lookup entities', () {
    test('ApplicationDetails compares by summary', () {
      expect(
        ApplicationDetails(summary: _summary),
        ApplicationDetails(summary: _summary),
      );
      expect(
        ApplicationDetails(summary: _summary),
        isNot(
          ApplicationDetails(
            summary: ApplicationSummary(
              id: 26,
              departmentId: 1,
              sentOn: DateTime(2026, 11, 25),
              universities: const [],
            ),
          ),
        ),
      );
    });

    test('ApplicationFound compares by details; not found by type', () {
      final details = ApplicationDetails(summary: _summary);
      expect(ApplicationFound(details), ApplicationFound(details));
      expect(ApplicationFound(details), isNot(const ApplicationNotFound()));
      expect(const ApplicationNotFound(), const ApplicationNotFound());
    });

    test('UniversityRowInfo compares by value', () {
      const row = UniversityRowInfo(
        name: 'Secret University',
        fee: r'5800$',
        opensDetails: true,
      );
      expect(
        row,
        const UniversityRowInfo(
          name: 'Secret University',
          fee: r'5800$',
          opensDetails: true,
        ),
      );
      expect(
        row,
        isNot(
          const UniversityRowInfo(
            name: 'Secret University',
            opensDetails: true,
          ),
        ),
      );
      expect(
        row,
        isNot(
          const UniversityRowInfo(
            name: 'Secret University',
            fee: r'5800$',
            opensDetails: false,
          ),
        ),
      );
    });
  });

  group('toString hides the application details (FR-030)', () {
    test('AppliedUniversity: ids only', () {
      final text = _university.toString();
      expect(text, contains('universityId: 1'));
      expect(text, isNot(contains('Secret')));
      expect(text, isNot(contains('logo')));
    });

    test('ApplicationSummary: ids and a count, no names', () {
      final text = _summary.toString();
      expect(text, contains('id: 25'));
      expect(text, contains('universities: 1'));
      expect(text, isNot(contains('Secret')));
    });

    test('ApplicationLabels: whether a field is known, and the level id', () {
      const labels = ApplicationLabels(
        fieldName: 'Secret Field',
        level: Level(id: 6, nameEn: 'Secret Level'),
      );
      final text = labels.toString();
      expect(text, contains('levelId: 6'));
      expect(text, isNot(contains('Secret')));
    });

    test('ApplicationDetails: the summary, so ids and a count', () {
      final text = ApplicationDetails(summary: _summary).toString();
      expect(text, contains('id: 25'));
      expect(text, isNot(contains('Secret')));
    });

    test('ApplicationFound and ApplicationNotFound: the id only', () {
      final text = ApplicationFound(
        ApplicationDetails(summary: _summary),
      ).toString();
      expect(text, contains('id: 25'));
      expect(text, isNot(contains('Secret')));
      expect(const ApplicationNotFound().toString(), 'ApplicationNotFound()');
    });

    test('UniversityRowInfo: no name and no fee', () {
      const row = UniversityRowInfo(
        name: 'Secret University',
        fee: r'9999$',
        opensDetails: true,
      );
      final text = row.toString();
      expect(text, isNot(contains('Secret')));
      expect(text, isNot(contains('9999')));
      expect(text, contains('opensDetails: true'));
    });
  });
}
