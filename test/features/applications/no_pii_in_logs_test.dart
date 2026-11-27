import 'dart:convert';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/network/api_endpoints.dart';
import 'package:apply_uni_app/core/utils/applications_changed_notifier.dart';
import 'package:apply_uni_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:apply_uni_app/features/applications/data/models/application_department_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_item_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_model.dart';
import 'package:apply_uni_app/features/applications/data/models/my_applications_model.dart';
import 'package:apply_uni_app/features/applications/data/repositories/applications_repository_impl.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_state.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_effect.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixture.dart';
import '../auth/auth_api_harness.dart';
import 'applications_fixtures.dart';
import 'applications_samples.dart';

/// Spec 007 FR-030 / SC-008, research R16: what a student applied for (the
/// programme and university names, the field, the name and phone the server
/// echoes, the sheet id) never reaches a log line or Sentry, neither through
/// the request log and the repository's failure log nor through `toString`
/// of the entities, models and states that hold them.
///
/// Spec 006's `apply/no_pii_in_logs_test.dart` proves the same for the apply
/// request and its `mine` replies; this file runs spec 007's own fixtures,
/// `Application/{id}` and the new entities.
class _Recorder extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) => lines.addAll(event.lines);

  String get text => lines.join('\n');
}

const _captured = [
  'mine_empty_200',
  'mine_one_200',
  'mine_three_200',
  // PROVISIONAL: hand-made, with null names and an application without items.
  'mine_item_nulls_PROVISIONAL',
  'application_by_id_200',
];

const _refused = [
  'application_by_id_404',
  'application_no_token_401',
];

// Keys whose values are the student's, or say where they applied.
bool _isPersonalKey(String key) {
  final lower = key.toLowerCase();
  return lower.contains('name') ||
      lower.contains('phone') ||
      lower == 'sheetid';
}

/// Every personal value a fixture holds, cut into words (a cut at a space
/// must not leave a name readable); words of two letters or fewer and
/// placeholders such as `<masked>` are left out.
Set<String> _secretsOf(String name) {
  final secrets = <String>{};
  void walk(Object? node) {
    switch (node) {
      case final Map<String, Object?> map:
        for (final MapEntry(:key, :value) in map.entries) {
          if (value is String && _isPersonalKey(key)) {
            secrets.addAll(
              value
                  .split(RegExp(r'[\s,]+'))
                  .where((word) => word.length > 2 && !word.startsWith('<')),
            );
            // A GUID (the sheet id) must not appear whole either.
            if (key.toLowerCase() == 'sheetid') secrets.add(value);
          } else {
            walk(value);
          }
        }
      case final List<Object?> list:
        list.forEach(walk);
    }
  }

  walk(fixture('applications/$name.json')['body']);
  return secrets;
}

void main() {
  const redactor = Redactor();

  void expectNoSecret(String text, Iterable<String> secrets) {
    for (final secret in secrets) {
      expect(text, isNot(contains(secret)), reason: 'leaked "$secret"');
    }
  }

  group('the fixtures hold what the tests look for', () {
    test('the sets of secrets are not empty (the guard against a typo)', () {
      expect(_secretsOf('mine_three_200'), isNotEmpty);
      expect(_secretsOf('mine_one_200'), contains('Diploma'));
      expect(_secretsOf('application_by_id_200'), contains('Accounting'));
    });
  });

  group('the request log, through the real interceptor and AppLogger', () {
    late _Recorder recorder;
    late AuthApiHarness api;
    late ApplicationsRemoteDataSource remote;

    setUp(() {
      recorder = _Recorder();
      api = AuthApiHarness(
        logger: AppLogger(
          redactor: const Redactor(),
          // Every level, as in a debug build.
          output: recorder,
        ),
      );
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      remote = ApplicationsRemoteDataSource(api.client);
    });

    tearDown(() => api.dispose());

    for (final name in _captured.where((name) => name.startsWith('mine'))) {
      test('$name: no name, phone, sheet id or country is logged', () async {
        final secrets = _secretsOf(name);
        api.adapter.enqueue(applicationsResponse(name));

        final model = await remote.getMine();

        // The call really went through the logger.
        expect(recorder.text, contains(ApiEndpoints.applicationMine));
        expect(recorder.text, contains('"success":true'));
        expectNoSecret(recorder.text, secrets);
        expect(recorder.text, isNot(contains('"countryCode":"EG"')));
        expectNoSecret(model.toString(), secrets);
        expectNoSecret(model.toEntity().toString(), secrets);
      });
    }

    test('application_by_id_200: no name or sheet id is logged', () async {
      final secrets = _secretsOf('application_by_id_200');
      api.adapter.enqueue(applicationsResponse('application_by_id_200'));

      final model = await remote.getApplication(25);

      expect(recorder.text, contains(ApiEndpoints.application(25)));
      expectNoSecret(recorder.text, secrets);
      expectNoSecret(model.toString(), secrets);
      expectNoSecret(model.toEntity().toString(), secrets);
      // What is not personal stays readable for debugging.
      expect(recorder.text, contains('"applicationId":25'));
    });

    for (final name in _refused) {
      test(
        '$name: the refusal is logged without a body or a message',
        () async {
          api.adapter.enqueue(applicationsResponse(name));

          await expectLater(remote.getApplication(25), throwsA(isA<Object>()));

          expect(recorder.text, contains(ApiEndpoints.application(25)));
          // The server's own words ("Application not found.") are not logged.
          expect(recorder.text, isNot(contains('not found')));
        },
      );
    }
  });

  group('the repository logs the exception type only', () {
    late _Recorder recorder;
    late AuthApiHarness api;
    late ApplicationsChangedNotifier notifier;
    late ApplicationsRepositoryImpl repository;

    setUp(() {
      recorder = _Recorder();
      final logger = AppLogger(redactor: const Redactor(), output: recorder);
      api = AuthApiHarness(logger: logger);
      when(api.secureStorage.readToken).thenAnswer((_) async => 'token');
      notifier = ApplicationsChangedNotifier();
      repository = ApplicationsRepositoryImpl(
        remote: ApplicationsRemoteDataSource(api.client),
        notifier: notifier,
        logger: logger,
      );
    });

    tearDown(() async {
      await repository.dispose();
      await notifier.dispose();
      await api.dispose();
    });

    test('a failed list names the type, never the reply', () async {
      api.adapter.enqueue(
        FakeResponse.json(const {
          'success': false,
          'message': 'Could not read applications of Amal Tester',
          'data': null,
        }, statusCode: 500),
      );

      final result = await repository.getApplications();

      expect(result.isLeft(), isTrue);
      expect(recorder.text, contains('Applications failed: ServerException'));
      expectNoSecret(recorder.text, ['Amal', 'Tester']);
    });

    test("another student's application (404) is not an error line", () async {
      api.adapter.enqueue(applicationsResponse('application_by_id_404'));

      final result = await repository.getApplication(25);

      expect(result.isRight(), isTrue);
      expectNoSecret(recorder.text, ['Application not found']);
    });

    test('a failed lookup names the type, never the reply', () async {
      api.adapter.enqueue(
        FakeResponse.json(const {
          'success': false,
          'message': 'Broken for Amal Tester',
          'data': null,
        }, statusCode: 500),
      );

      final result = await repository.getApplication(25);

      expect(result.isLeft(), isTrue);
      expect(recorder.text, contains('Application failed: ServerException'));
      expectNoSecret(recorder.text, ['Amal', 'Tester']);
    });
  });

  group('Redactor on every captured reply', () {
    for (final name in [..._captured, ..._refused]) {
      test('$name: the decoded body keeps no name, phone or sheet id', () {
        final secrets = _secretsOf(name);
        final body = fixture('applications/$name.json')['body'];

        // The interceptor decodes a JSON text and redacts by key.
        final logged = jsonEncode(
          redactor.redact(jsonDecode(jsonEncode(body))),
        );

        expectNoSecret(logged, secrets);
      });

      test('$name: the raw JSON text keeps no sheet id', () {
        final text = jsonEncode(fixture('applications/$name.json')['body']);

        // As free text only the GUID and the key=value shapes are caught;
        // the names are masked by key above.
        expectNoSecret(
          redactor.redactText(text),
          _secretsOf(name).where((secret) => secret.contains('-')),
        );
      });
    }
  });

  group('toString holds no programme, university, field, name or phone', () {
    const secrets = [
      'Amal Tester',
      'Amal',
      'Tester',
      '+201099990000',
      'Diploma in Accounting',
      'Accounting',
      'Secret University',
      'Secret',
      'Banking',
      'https://example.com/secret-logo.webp',
      'secret-logo',
      '0000-0000',
    ];

    void hides(Object value) {
      final text = value.toString();
      expectNoSecret(text, secrets);
    }

    const university = AppliedUniversity(
      universityId: 1,
      programmeId: 29,
      programmeName: 'Diploma in Accounting',
      universityName: 'Secret University',
      logoUrl: 'https://example.com/secret-logo.webp',
    );
    final summary = ApplicationSummary(
      id: 25,
      departmentId: 1,
      sentOn: DateTime(2026, 11, 25),
      programmeName: 'Diploma in Accounting',
      firstProgrammeId: 29,
      universities: const [university],
    );
    const labels = ApplicationLabels(
      fieldName: 'Accounting, Banking, Finance',
      level: ApplicationsSamples.diploma,
    );
    const row = UniversityRowInfo(
      name: 'Secret University',
      fee: 'RM 12,000 secret',
      opensDetails: true,
    );
    final details = ApplicationDetails(summary: summary);

    test('the entities', () {
      <Object>[
        university,
        summary,
        details,
        labels,
        row,
        ApplicationFound(details),
        const ApplicationNotFound(),
      ].forEach(hides);
    });

    test('the data models, built with the names', () {
      const department = ApplicationDepartmentModel(
        id: 1,
        name: 'Accounting, Banking, Finance',
      );
      const item = ApplicationItemModel(
        programId: 29,
        universityId: 1,
        programName: 'Diploma in Accounting',
        universityName: 'Secret University',
        universityLogoUrl: 'https://example.com/secret-logo.webp',
      );
      const application = ApplicationModel(
        applicationId: 25,
        department: department,
        sheetId: '0000-0000',
        createdDate: '2026-11-25T13:24:46.7764799',
        items: [item],
      );
      const mine = MyApplicationsModel(
        fullName: 'Amal Tester',
        phone: '+201099990000',
        countryCode: 'EG',
        applications: [application],
      );

      <Object>[department, item, application, mine].forEach(hides);
      expect(mine.toString(), isNot(contains('EG')));
    });

    test('the model and entities of every captured reply', () {
      for (final name in _captured.where((name) => name.startsWith('mine'))) {
        final body =
            fixture('applications/$name.json')['body']! as Map<String, Object?>;
        final model = MyApplicationsModel.fromData(body['data']);

        final all = _secretsOf(name);
        expectNoSecret(model.toString(), all);
        for (final application in model.applications) {
          expectNoSecret(application.toString(), all);
          expectNoSecret(application.department.toString(), all);
          application.items.map((item) => item.toString()).forEach((text) {
            expectNoSecret(text, all);
          });
        }
        for (final entity in model.toEntity()) {
          expectNoSecret(entity.toString(), all);
          expectNoSecret(entity.universities.toString(), all);
        }
      }
    });

    test('ApplicationsState, every case, with real summaries', () {
      <Object>[
        const ApplicationsState.loading(),
        ApplicationsState.loaded(
          items: [summary],
          labels: {summary.id: labels},
          refreshing: true,
          effect: ApplicationsRefreshFailedEffect(const Failure.network()),
        ),
        const ApplicationsState.empty(),
        const ApplicationsState.failure(Failure.network()),
        const ApplicationsState.offline(),
      ].forEach(hides);
    });

    test('ApplicationDetailsState, every case, with real rows', () {
      <Object>[
        const ApplicationDetailsState.loading(),
        ApplicationDetailsState.loaded(
          details: details,
          labels: labels,
          rows: const [row, UniversityRowInfo(opensDetails: false)],
        ),
        ApplicationDetailsState.loaded(details: details),
        const ApplicationDetailsState.notFound(),
        const ApplicationDetailsState.failure(Failure.unknown()),
        const ApplicationDetailsState.offline(),
      ].forEach(hides);
    });
  });
}
