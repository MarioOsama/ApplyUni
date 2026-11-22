import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/models/submit_application_response_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_fixtures.dart';

/// The body the app sent in the 2026-11-21 capture the server accepted
/// (`apply_success_200`, research R16).
const Map<String, Object?> _capturedBody = {
  'fullName': 'Devcheck Tester',
  'phone': '+201012345678',
  'departmentId': 1,
  'items': [
    {'programId': 29, 'universityId': 1},
    {'programId': 272, 'universityId': 7},
  ],
};

Map<String, dynamic> _data(String name) =>
    (applyFixtureBody(name)! as Map<String, Object?>)['data']!
        as Map<String, dynamic>;

void main() {
  group('ApplyRequestModel (data-model §2.4)', () {
    final params = ApplyParams(
      fullName: '  Devcheck Tester ',
      phoneE164: '+201012345678',
      departmentId: 1,
      items: const [
        ApplyItem(programmeId: 29, universityId: 1),
        ApplyItem(programmeId: 272, universityId: 7),
      ],
    );

    test('equals the captured body: the same keys, the server types', () {
      expect(ApplyRequestModel.fromParams(params).toJson(), _capturedBody);
    });

    test('has no countryCode key at all, not even a null (research R16)', () {
      final json = ApplyRequestModel.fromParams(params).toJson();
      expect(json.containsKey('countryCode'), isFalse);
      expect(json.keys.toSet(), _capturedBody.keys.toSet());
    });

    test('one item per university, in the order picked, each with its own '
        'programme', () {
      final json = ApplyRequestModel.fromParams(
        ApplyParams(
          fullName: 'A',
          phoneE164: '+201012345678',
          departmentId: 6,
          items: const [
            ApplyItem(programmeId: 45, universityId: 6),
            ApplyItem(programmeId: 29, universityId: 1),
            ApplyItem(programmeId: 272, universityId: 7),
          ],
        ),
      ).toJson();
      expect(json['departmentId'], 6);
      expect(json['items'], [
        {'programId': 45, 'universityId': 6},
        {'programId': 29, 'universityId': 1},
        {'programId': 272, 'universityId': 7},
      ]);
    });

    test('toString names nothing personal (FR-033)', () {
      final text = ApplyRequestModel.fromParams(params).toString();
      expect(text, isNot(contains('Devcheck')));
      expect(text, isNot(contains('1012345678')));
      expect('$params', isNot(contains('Devcheck')));
      expect('$params', isNot(contains('1012345678')));
    });
  });

  group('SubmitApplicationResponseModel (data-model §2.5)', () {
    test('apply_success_200: the id and both universities, in order', () {
      final model = SubmitApplicationResponseModel.fromJson(
        _data('apply_success_200'),
      );
      expect(model.applicationId, 6);
      expect(model.universityIds, [1, 7]);
      expect(model.items.first.programId, 29);
      expect(model.items.first.programName, 'Diploma in Accounting');
      expect(model.items.last.universityId, 7);
    });

    test('apply_duplicate_200: a new application of its own', () {
      final model = SubmitApplicationResponseModel.fromJson(
        _data('apply_duplicate_200'),
      );
      expect(model.applicationId, 8);
      expect(model.universityIds, [1, 7]);
    });

    test('only the id and the university ids are needed', () {
      final model = SubmitApplicationResponseModel.fromJson({
        'applicationId': 3,
        'items': [
          {'universityId': 10},
        ],
      });
      expect(model.universityIds, [10]);
      expect(model.items.single.programName, isNull);
      expect(
        SubmitApplicationResponseModel.fromJson({
          'applicationId': 3,
        }).universityIds,
        isEmpty,
      );
    });

    test('a missing applicationId is a parse error', () {
      expect(
        () => SubmitApplicationResponseModel.fromJson({'items': <Object?>[]}),
        throwsA(anything),
      );
    });
  });
}
