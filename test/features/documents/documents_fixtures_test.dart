import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';

const _captured = [
  'mine_empty_200',
  'mine_passport_only_200',
  'mine_complete_200',
  'mine_unknown_kind_200',
  'mine_no_token_401',
  'upload_passport_200',
  'upload_attachment_200',
  'upload_too_large_400',
  'upload_bad_type_400',
  'upload_no_token_401',
];
const _provisional = ['mine_prod_404'];
const List<String> _all = [..._captured, ..._provisional];

Map<String, Object?> _file(String name) => fixture('documents/$name.json');

Map<String, Object?> _envelope(String name) =>
    _file(name)['body']! as Map<String, Object?>;

Map<String, Object?> _data(String name) =>
    _envelope(name)['data']! as Map<String, Object?>;

List<Map<String, Object?>> _documents(String name) =>
    (_data(name)['documents']! as List<Object?>).cast<Map<String, Object?>>();

Map<String, Object?> _slot(String name, String type) =>
    _documents(name).singleWhere((slot) => slot['type'] == type);

void main() {
  const folder = '$fixturesRoot/documents';
  final fakeDrive = RegExp(r'^FAKE-DRIVE-ID-\d\d$');

  test('every documents fixture loads as {status, headers, body}', () {
    for (final name in _all) {
      final data = _file(name);
      expect(
        data.keys,
        unorderedEquals(['status', 'headers', 'body']),
        reason: name,
      );
      expect(data['status'], isA<int>(), reason: name);
      expect(data['headers'], isA<Map<String, Object?>>(), reason: name);
    }
  });

  test("a capture's status matches its name", () {
    for (final name in [..._captured, ..._provisional]) {
      final status = int.parse(name.split('_').last);
      expect(_file(name)['status'], status, reason: name);
    }
  });

  test(
    'every file in the folder, except the README and the note, is listed',
    () {
      final files = Directory(folder)
          .listSync()
          .whereType<File>()
          .map((file) => file.uri.pathSegments.last)
          .where((file) => file != 'README.md' && file != 'file_PROVISIONAL.md')
          .toSet();
      expect(files, _all.map((name) => '$name.json').toSet());
    },
  );

  test('every listed file, and the note, has a row in the README', () {
    final readme = File('$folder/README.md').readAsStringSync();
    for (final name in _all) {
      expect(readme, contains('| `$name.json` |'), reason: name);
    }
    expect(readme, contains('| `file_PROVISIONAL.md` |'));
    expect(File('$folder/file_PROVISIONAL.md').existsSync(), isTrue);
  });

  test('no driveId is a real id: each is null or FAKE-DRIVE-ID-NN', () {
    for (final name in _all) {
      final body = _file(name)['body'];
      if (body == null) continue;
      final data = (body as Map<String, Object?>)['data'];
      final entries = switch (data) {
        {'documents': final List<Object?> documents} =>
          documents.cast<Map<String, Object?>>(),
        final Map<String, Object?> single => [single],
        _ => <Map<String, Object?>>[],
      };
      for (final entry in entries) {
        final driveId = entry['driveId'];
        if (driveId != null) {
          expect(driveId, matches(fakeDrive), reason: name);
        }
      }
    }
  });

  group('Documents/mine (200)', () {
    test('mine_empty_200: two empty slots, not complete', () {
      expect(_data('mine_empty_200')['complete'], isFalse);
      expect(_documents('mine_empty_200'), hasLength(2));
      for (final slot in _documents('mine_empty_200')) {
        expect(slot['uploaded'], isFalse);
        expect(slot['fileName'], isNull);
        expect(slot['driveId'], isNull);
        expect(slot['createdDate'], isNull);
      }
      expect(
        {for (final slot in _documents('mine_empty_200')) slot['type']},
        {'Attachment', 'Passport'},
      );
    });

    test('mine_passport_only_200: the passport only, not complete', () {
      expect(_data('mine_passport_only_200')['complete'], isFalse);
      final passport = _slot('mine_passport_only_200', 'Passport');
      expect(passport['uploaded'], isTrue);
      expect(passport['fileName'], 'passport-specimen.jpg');
      expect(passport['driveId'], 'FAKE-DRIVE-ID-01');
      expect(
        _slot('mine_passport_only_200', 'Attachment')['uploaded'],
        isFalse,
      );
    });

    test('mine_complete_200: both uploaded, complete', () {
      expect(_data('mine_complete_200')['complete'], isTrue);
      final attachment = _slot('mine_complete_200', 'Attachment');
      expect(attachment['uploaded'], isTrue);
      expect(attachment['fileName'], 'certificate-specimen.png');
      expect(_slot('mine_complete_200', 'Passport')['fileName'], isNotNull);
    });

    test('mine_unknown_kind_200: the attachment is notes.txt', () {
      expect(_data('mine_unknown_kind_200')['complete'], isTrue);
      final attachment = _slot('mine_unknown_kind_200', 'Attachment');
      expect(attachment['fileName'], 'notes.txt');
      expect(attachment['fileName']! as String, endsWith('.txt'));
    });
  });

  group('Documents/upload', () {
    test('upload_passport_200: the stored passport, date with an offset', () {
      final envelope = _envelope('upload_passport_200');
      expect(envelope['success'], isTrue);
      expect(envelope['message'], 'Passport uploaded successfully');
      final data = _data('upload_passport_200');
      expect(data['type'], 'Passport');
      expect(data['fileName'], 'passport-specimen.jpg');
      expect(data['createdDate'], endsWith('+02:00'));
    });

    test('upload_attachment_200: the stored attachment', () {
      final envelope = _envelope('upload_attachment_200');
      expect(envelope['success'], isTrue);
      expect(envelope['message'], 'Attachment uploaded successfully');
      expect(_data('upload_attachment_200')['type'], 'Attachment');
      expect(_data('upload_attachment_200')['fileName'], endsWith('.pdf'));
    });

    for (final (name, message) in [
      ('upload_too_large_400', 'File is too large (max 15 MB).'),
      ('upload_bad_type_400', "Type must be 'Attachment' or 'Passport'."),
    ]) {
      test('$name: a plain envelope with its message', () {
        expect(_envelope(name), {
          'success': false,
          'message': message,
          'data': null,
        });
      });
    }
  });

  test('the 401s have no body and ask for a Bearer token', () {
    for (final name in ['mine_no_token_401', 'upload_no_token_401']) {
      expect(_file(name)['body'], isNull, reason: name);
      expect(_file(name)['headers'], {'www-authenticate': 'Bearer'});
    }
  });

  test('mine_prod_404: a bare 404, no headers and no body', () {
    final file = _file('mine_prod_404');
    expect(file['status'], 404);
    expect(file['headers'], isEmpty);
    expect(file['body'], isNull);
  });
}
