import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/models/submit_application_response_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_fixtures.dart';

/// The body of the 2026-11-22 capture the server accepted
/// (`apply_country_code_200`, research R17; the request is in the raw
/// capture `apply_cc_EG`, not in the fixture).
const Map<String, Object?> _capturedBody = {
  'fullName': 'Devcheck Tester',
  'phone': '+201012345678',
  'countryCode': 'EG',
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
      countryCode: 'EG',
      items: const [
        ApplyItem(programmeId: 29, universityId: 1),
        ApplyItem(programmeId: 272, universityId: 7),
      ],
    );

    test('equals the captured body: the same keys, the server types', () {
      expect(ApplyRequestModel.fromParams(params).toJson(), _capturedBody);
    });

    test('always has the countryCode key, copied from the params '
        '(research R17)', () {
      final json = ApplyRequestModel.fromParams(params).toJson();
      expect(json['countryCode'], 'EG');
      expect(json.keys.toSet(), _capturedBody.keys.toSet());
      final other = ApplyRequestModel.fromParams(
        ApplyParams(
          fullName: 'A',
          phoneE164: '+966512345678',
          departmentId: 1,
          countryCode: 'SA',
          items: const [ApplyItem(programmeId: 29, universityId: 1)],
        ),
      ).toJson();
      expect(other['countryCode'], 'SA');
    });

    test('one item per university, in the order picked, each with its own '
        'programme', () {
      final json = ApplyRequestModel.fromParams(
        ApplyParams(
          fullName: 'A',
          phoneE164: '+201012345678',
          departmentId: 6,
          countryCode: 'EG',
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
      expect(text, isNot(contains('EG')));
      expect('$params', isNot(contains('EG')));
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

    test('prod_apply_success_200 (prod, 2026-12-22): the id and both '
        'universities, in order', () {
      final model = SubmitApplicationResponseModel.fromJson(
        _data('prod_apply_success_200'),
      );
      expect(model.applicationId, 1);
      expect(model.universityIds, [1, 32]);
      expect(model.items.first.programId, 54);
      expect(model.items.last.programId, 2649);
      expect(
        model.items.last.programName,
        'Bachelor of Science (Hons) in Accounting and Finance',
      );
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
