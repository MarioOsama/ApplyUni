import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_key.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_samples.dart';

void main() {
  test('holds the subject, its key, the start and the picks', () {
    final selection = ApplySamples.selection([1, 2, 3]);
    expect(selection.key, ProgrammeKey('diploma in accounting', 6, 1));
    expect(selection.startUniversityId, 1);
    expect(selection.count, 3);
    expect(selection.contains(2), isTrue);
    expect(selection.contains(9), isFalse);
    expect(selection.isFull, isFalse);
    expect(ApplySamples.selection([1, 2, 3, 4, 5]).isFull, isTrue);
    expect(Selection.max, 5);
  });

  test('its list is read-only', () {
    final selection = ApplySamples.selection();
    expect(
      () => selection.universities.add(ApplySamples.offering(2)),
      throwsUnsupportedError,
    );
  });

  test('withUniversities keeps the subject and the start', () {
    final next = ApplySamples.selection().withUniversities([
      ApplySamples.offering(4),
    ]);
    expect(next.subject, ApplySamples.programme());
    expect(next.startUniversityId, 1);
    expect(next.universities.single.universityId, 4);
  });

  group('invariants (debug)', () {
    test('1 to 5 universities', () {
      expect(() => ApplySamples.selection([]), throwsAssertionError);
      expect(
        () => ApplySamples.selection([1, 2, 3, 4, 5, 6]),
        throwsAssertionError,
      );
    });

    test('each university once', () {
      expect(() => ApplySamples.selection([2, 2]), throwsAssertionError);
    });

    test("every university offers the subject's programme", () {
      expect(
        () => Selection(
          subject: ApplySamples.programme(),
          startUniversityId: 1,
          universities: [
            ApplySamples.offering(
              2,
              programme: ApplySamples.programme(
                universityId: 2,
                name: 'Diploma in Accountancy',
              ),
            ),
          ],
        ),
        throwsAssertionError,
      );
      // Case and spacing don't matter (FR-002).
      expect(
        Selection(
          subject: ApplySamples.programme(),
          startUniversityId: 1,
          universities: [
            ApplySamples.offering(
              2,
              programme: ApplySamples.programme(
                universityId: 2,
                name: 'Diploma  In Accounting',
              ),
            ),
          ],
        ).count,
        1,
      );
    });
  });

  group('Offering.of', () {
    test('a listed university gives its name, logo and country', () {
      final offering = Offering.of(
        ApplySamples.programme(),
        University(
          id: 1,
          name: 'APU',
          country: 'Malaysia',
          location: 'Kuala Lumpur',
          logoUrl: Uri.parse('https://x.test/apu.png'),
        ),
      );
      expect(offering.universityId, 1);
      expect(offering.universityName, 'APU');
      expect(offering.location, 'Malaysia');
      expect(offering.logoUrl, Uri.parse('https://x.test/apu.png'));
      expect(offering.isListed, isTrue);
    });

    test("an unlisted one keeps the programme's university name only", () {
      final offering = Offering.of(
        ApplySamples.programme(universityId: 37, universityName: 'Uni 37'),
        null,
      );
      expect(offering.universityId, 37);
      expect(offering.universityName, 'Uni 37');
      expect(offering.location, isNull);
      expect(offering.logoUrl, isNull);
      expect(offering.isListed, isFalse);
    });
  });
}
