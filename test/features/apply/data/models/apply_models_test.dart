import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/models/submit_application_response_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_fixtures.dart';

/// The body the app sent in the confirmation capture, which the server
/// accepted (`apply_app_body_200`, specs/006-apply-saved-compare/
/// api-samples-2026-11-10.json; research R1).
const Map<String, Object?> _capturedAppBody = {
  'fullName': 'Devcheck Tester',
  'phone': '+201012345678',
  'programId': '29',
  'programName': 'Diploma in Accounting',
  'universityIds': [1, 5],
};

Map<String, dynamic> _data(String name) =>
    (applyFixtureBody(name)! as Map<String, Object?>)['data']!
        as Map<String, dynamic>;

void main() {
  group('ApplyRequestModel (data-model §2.4)', () {
    final params = ApplyParams(
      fullName: '  Devcheck Tester ',
      phoneE164: '+201012345678',
      programmeId: 29,
      programmeName: 'Diploma in Accounting',
      universityIds: const [1, 5],
    );

    test("equals the captured app body: the same keys, the server's types", () {
      expect(ApplyRequestModel.fromParams(params).toJson(), _capturedAppBody);
    });

    test('never carries countryCode, which makes the server answer 500 '
        '(research R2)', () {
      final json = ApplyRequestModel.fromParams(params).toJson();
      expect(json.containsKey('countryCode'), isFalse);
      expect(json.keys.toSet(), _capturedAppBody.keys.toSet());
    });

    test('universities in the order picked', () {
      final json = ApplyRequestModel.fromParams(
        ApplyParams(
          fullName: 'A',
          phoneE164: '+201012345678',
          programmeId: 29,
          programmeName: 'Diploma in Accounting',
          universityIds: const [6, 1, 5],
        ),
      ).toJson();
      expect(json['universityIds'], [6, 1, 5]);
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
    test('apply_success_200: the id and both universities', () {
      final model = SubmitApplicationResponseModel.fromJson(
        _data('apply_success_200'),
      );
      expect(model.id, '7324ca38-8512-4a58-963c-6a779ad0940a');
      expect(model.uniId, '1,5');
      expect(model.universityIds, [1, 5]);
      expect(model.updated, isFalse);
    });

    test('apply_updated_200: read the same way; updated is only kept', () {
      final model = SubmitApplicationResponseModel.fromJson(
        _data('apply_updated_200'),
      );
      expect(model.id, 'dcd80d79-cf8a-44e3-919c-9387eacbac1e');
      expect(model.universityIds, [5, 6]);
      expect(model.updated, isTrue);
    });

    test('no uniName or updated: still read', () {
      final model = SubmitApplicationResponseModel.fromJson({
        'id': 'x',
        'uniId': '10',
      });
      expect(model.universityIds, [10]);
      expect(model.uniName, isNull);
      expect(model.updated, isNull);
    });

    test('uniId parts are trimmed; parts that are not numbers are dropped', () {
      const model = SubmitApplicationResponseModel(id: 'x', uniId: '5, x,6,');
      expect(model.universityIds, [5, 6]);
    });
  });
}
