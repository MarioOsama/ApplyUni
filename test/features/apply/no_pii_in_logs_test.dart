import 'dart:convert';

import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/phone_input.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_request_model.dart';
import 'package:apply_uni_app/features/apply/data/models/past_application_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/full_name_input.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apply_fixtures.dart';
import 'apply_samples.dart';

/// Spec 006 FR-033 / research R14, R17: the student's name, phone and country
/// never reach a log line or Sentry, neither through the redactor (the
/// request body and `mine` replies) nor through `toString` of the values that
/// hold them.
void main() {
  const redactor = Redactor();

  const name = 'Test Learner';
  const phoneDigits = '1000000000';
  const phoneE164 = '+201000000000';
  const email = 'student@example.com';
  const userId = '11111111-2222-3333-4444-555555555555';

  final secrets = [name, 'Test', 'Learner', phoneDigits, phoneE164, email];

  void expectNoSecret(String text, Iterable<String> values) {
    for (final secret in values) {
      expect(text, isNot(contains(secret)), reason: 'leaked "$secret"');
    }
  }

  group('Redactor on the apply traffic (R14)', () {
    final params = ApplyParams(
      fullName: name,
      phoneE164: phoneE164,
      departmentId: 1,
      countryCode: 'EG',
      items: const [
        ApplyItem(programmeId: 29, universityId: 1),
        ApplyItem(programmeId: 272, universityId: 5),
      ],
    );

    test('the request body shows no name and no phone', () {
      final body = ApplyRequestModel.fromParams(params).toJson();

      final redacted = redactor.redact(body)! as Map<Object?, Object?>;

      expect(redacted['fullName'], Redactor.placeholder);
      expect(redacted['phone'], Redactor.placeholder);
      expectNoSecret('$redacted', secrets);
      // What is not personal stays readable for debugging.
      expect(redacted['departmentId'], 1);
      expect(redacted['items'], [
        {'programId': 29, 'universityId': 1},
        {'programId': 272, 'universityId': 5},
      ]);
    });

    test('the request body shows no country (R17)', () {
      final jordan = ApplyParams(
        fullName: name,
        phoneE164: phoneE164,
        departmentId: 1,
        countryCode: 'JO',
        items: const [ApplyItem(programmeId: 29, universityId: 1)],
      );
      final body = ApplyRequestModel.fromParams(jordan).toJson();
      expect(body['countryCode'], 'JO');

      final redacted = redactor.redact(body)! as Map<Object?, Object?>;
      expect(redacted['countryCode'], Redactor.placeholder);
      expect(redacted['departmentId'], 1);
      expect(jsonEncode(redacted), isNot(contains('JO')));
      expect(
        redactor.redactText(jsonEncode(body)),
        isNot(contains('"JO"')),
      );
      expect(
        jsonEncode(redactor.redact(jsonDecode(jsonEncode(body)))),
        isNot(contains('JO')),
      );
    });

    test('a `mine` reply with a country shows no country (R17)', () {
      final body = Map<String, Object?>.from(
        applyFixtureBody('mine_one_200')! as Map<String, Object?>,
      );
      final data = Map<String, Object?>.from(
        body['data']! as Map<String, Object?>,
      )..['countryCode'] = 'JO';
      body['data'] = data;

      final logged = jsonEncode(redactor.redact(jsonDecode(jsonEncode(body))));

      expect(logged, isNot(contains('JO')));
      expect(logged, contains('"applicationId":6'));
    });

    test('the raw JSON text of the body keeps no name or phone word', () {
      final text = jsonEncode(ApplyRequestModel.fromParams(params).toJson());

      expectNoSecret(redactor.redactText(text), secrets);
    });

    test('the request body as the interceptor logs it shows no name', () {
      // The logging interceptor decodes a JSON text and redacts by key, so a
      // name with a space cannot be cut at the space.
      final text = jsonEncode(ApplyRequestModel.fromParams(params).toJson());

      final logged = jsonEncode(redactor.redact(jsonDecode(text)));

      expectNoSecret(logged, secrets);
    });

    for (final fixtureName in ['mine_one_200', 'mine_three_200']) {
      test(
        'a `mine` reply ($fixtureName) shows no name, phone or sheet id',
        () {
          final body = applyFixtureBody(fixtureName)! as Map<String, Object?>;
          final data = body['data']! as Map<String, Object?>;
          final applications = (data['applications']! as List<Object?>)
              .cast<Map<String, Object?>>();
          expect(applications, isNotEmpty);

          // The interceptor decodes a JSON text and redacts by key.
          final logged = jsonEncode(
            redactor.redact(jsonDecode(jsonEncode(body))),
          );

          final personal = <String>[
            // Per word: a cut at a space must not leave a name readable.
            for (final key in ['fullName', 'phone'])
              ...(data[key]! as String).split(RegExp(r'\s+')),
            for (final application in applications) ...[
              application['sheetId']! as String,
              for (final item
                  in (application['items']! as List<Object?>)
                      .cast<Map<String, Object?>>()) ...[
                for (final key in ['programName', 'universityName'])
                  ...(item[key]! as String).split(RegExp(r'[\s,]+')),
              ],
            ],
          ];
          expect(personal, isNotEmpty);
          expectNoSecret(logged, personal.where((w) => w.length > 2));
        },
      );
    }
  });

  group('toString hides the name, the phone and the email (R14)', () {
    const country = CountryOption(
      iso: 'EG',
      dialCode: '20',
      nameEn: 'Egypt',
      nameAr: 'مصر',
    );

    test('ApplicationDraft', () {
      const draft = ApplicationDraft(
        ownerUserId: userId,
        fullName: name,
        phoneDigits: phoneDigits,
      );

      expectNoSecret(draft.toString(), [...secrets, userId]);
    });

    test('ApplicationDraft with a picked country names no country', () {
      const draft = ApplicationDraft(
        ownerUserId: userId,
        fullName: name,
        phoneDigits: phoneDigits,
        countryIso: 'KW',
        homeCountryIso: 'JO',
      );

      expectNoSecret(draft.toString(), [...secrets, userId, 'KW', 'JO', 'EG']);
    });

    test('ApplicantPrefill', () {
      const prefill = ApplicantPrefill(
        ownerUserId: userId,
        fullName: name,
        countryIso: 'EG',
        phoneDigits: phoneDigits,
      );

      expectNoSecret(prefill.toString(), [...secrets, userId]);
    });

    test('ApplyParams and the request model', () {
      final params = ApplyParams(
        fullName: name,
        phoneE164: phoneE164,
        departmentId: 1,
        countryCode: 'EG',
        items: const [ApplyItem(programmeId: 29, universityId: 1)],
      );

      expectNoSecret(params.toString(), [...secrets, 'EG']);
      expectNoSecret(ApplyRequestModel.fromParams(params).toString(), [
        ...secrets,
        'EG',
      ]);
    });

    test('PastApplicationModel', () {
      const model = PastApplicationModel(
        applicationId: 6,
        items: [
          PastApplicationItemModel(
            programId: 29,
            programName: 'Diploma in Accounting',
            universityId: 1,
          ),
        ],
      );

      expectNoSecret(model.toString(), secrets);
      expect(model.toString(), isNot(contains('Accounting')));
    });

    test('the form inputs and the form state', () {
      const nameInput = FullNameInput.dirty(name);
      const phoneInput = PhoneInput.dirty(PhoneValue(digits: phoneDigits));
      const state = ApplyFormState(
        ownerUserId: userId,
        fullName: nameInput,
        phone: phoneInput,
        country: country,
        showErrors: true,
      );

      expectNoSecret(nameInput.toString(), secrets);
      expectNoSecret(phoneInput.toString(), secrets);
      expectNoSecret(state.toString(), [...secrets, userId]);
      expectNoSecret(
        state.copyWith(selection: ApplySamples.selection([1, 5])).toString(),
        [...secrets, userId],
      );
    });

    test('the review state, with and without a draft', () {
      const draft = ApplicationDraft(
        ownerUserId: userId,
        fullName: name,
        phoneDigits: phoneDigits,
      );

      for (final state in [
        const ReviewState(draft: draft),
        ReviewState(
          selection: ApplySamples.selection([1, 5]),
          draft: draft,
          status: ReviewStatus.failed,
        ),
        ReviewState(
          selection: ApplySamples.selection(),
          draft: draft,
          status: ReviewStatus.sending,
        ),
      ]) {
        expectNoSecret(state.toString(), [...secrets, userId]);
      }
    });

    test('Student', () {
      const student = Student(
        firstName: 'Test',
        lastName: 'Learner',
        email: email,
        phoneNumber: phoneE164,
        userId: userId,
      );

      expectNoSecret(student.toString(), [...secrets, userId]);
    });
  });
}
