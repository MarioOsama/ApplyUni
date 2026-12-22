import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';

const _captured = [
  'mine_passport_only_200',
  'mine_attachment_only_200',
  'mine_complete_200',
  'mine_ten_attachments_200',
  'mine_ten_attachments_no_passport_200',
  'mine_no_token_401',
  'prod_mine_no_token_401',
  'upload_passport_200',
  'upload_passport_replace_200',
  'upload_attachment_200',
  'upload_attachment_limit_400',
  'upload_too_large_400',
  'upload_bad_type_400',
  'upload_no_token_401',
  'delete_200',
  'delete_passport_200',
  'delete_not_found_404',
  'delete_no_token_401',
  'file_pdf_200',
  'file_png_200',
  'file_jpg_200',
  'file_not_found_404',
  'file_no_token_401',
  // Captured on prod on 2026-12-22 (spec 010, T013/T014).
  'prod_mine_empty_200',
  'prod_mine_complete_200',
  'prod_upload_passport_200',
  'prod_upload_attachment_200',
  'prod_delete_200',
  'prod_file_jpg_200',
  'prod_file_pdf_200',
];
const _provisional = ['mine_empty_200', 'mine_prod_404'];
const List<String> _all = [..._captured, ..._provisional];
const _mine = [
  'mine_empty_200',
  'mine_passport_only_200',
  'mine_attachment_only_200',
  'mine_complete_200',
  'mine_ten_attachments_200',
  'mine_ten_attachments_no_passport_200',
  'prod_mine_empty_200',
  'prod_mine_complete_200',
];

Map<String, Object?> _file(String name) => fixture('documents/$name.json');

Map<String, Object?> _envelope(String name) =>
    _file(name)['body']! as Map<String, Object?>;

Map<String, Object?> _data(String name) =>
    _envelope(name)['data']! as Map<String, Object?>;

Map<String, Object?> _headers(String name) =>
    _file(name)['headers']! as Map<String, Object?>;

List<Map<String, Object?>> _documents(String name) =>
    (_data(name)['documents']! as List<Object?>).cast<Map<String, Object?>>();

Map<String, Object?> _slot(String name, String type) =>
    _documents(name).singleWhere((slot) => slot['type'] == type);

List<Map<String, Object?>> _files(Map<String, Object?> slotOrData) =>
    (slotOrData['files']! as List<Object?>).cast<Map<String, Object?>>();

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
    for (final name in _all) {
      final status = int.parse(name.split('_').last);
      expect(_file(name)['status'], status, reason: name);
    }
  });

  test('every file in the folder, except the README, is listed', () {
    final files = Directory(folder)
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((file) => file != 'README.md')
        .toSet();
    expect(files, _all.map((name) => '$name.json').toSet());
  });

  test('every listed file has a row in the README', () {
    final readme = File('$folder/README.md').readAsStringSync();
    for (final name in _all) {
      expect(readme, contains('| `$name.json` |'), reason: name);
    }
  });

  test('the old provisional download note is gone', () {
    expect(File('$folder/file_PROVISIONAL.md').existsSync(), isFalse);
  });

  test('no driveId is a real id: each is null or FAKE-DRIVE-ID-NN', () {
    var seen = 0;
    for (final name in _all) {
      final body = _file(name)['body'];
      if (body == null) continue;
      final data = (body as Map<String, Object?>)['data'];
      final entries = switch (data) {
        {'documents': final List<Object?> documents} => [
          for (final slot in documents.cast<Map<String, Object?>>())
            ..._files(slot),
        ],
        {'files': final List<Object?> files} =>
          files.cast<Map<String, Object?>>(),
        _ => <Map<String, Object?>>[],
      };
      for (final entry in entries) {
        final driveId = entry['driveId'];
        if (driveId != null) {
          seen++;
          expect(driveId, matches(fakeDrive), reason: name);
        }
      }
    }
    expect(seen, greaterThan(20));
  });

  test('ids are ints and file names are specimen names', () {
    final specimen = RegExp(r'^[a-z-]+-specimen(-\d)?\.(jpg|png|pdf)$');
    for (final name in _all) {
      final body = _file(name)['body'];
      if (body == null) continue;
      final data = (body as Map<String, Object?>)['data'];
      final entries = switch (data) {
        {'documents': final List<Object?> documents} => [
          for (final slot in documents.cast<Map<String, Object?>>())
            ..._files(slot),
        ],
        {'files': final List<Object?> files} =>
          files.cast<Map<String, Object?>>(),
        _ => <Map<String, Object?>>[],
      };
      for (final entry in entries) {
        expect(entry['id'], isA<int>(), reason: name);
        expect(entry['fileName'], matches(specimen), reason: name);
      }
    }
  });

  group('Documents/mine (200)', () {
    test('every mine fixture has both types, files and maxAttachments 10', () {
      for (final name in _mine) {
        expect(_data(name)['maxAttachments'], 10, reason: name);
        expect(_documents(name).map((slot) => slot['type']), {
          'Attachment',
          'Passport',
        }, reason: name);
        for (final slot in _documents(name)) {
          expect(
            slot['uploaded'],
            _files(slot).isNotEmpty,
            reason: '$name ${slot['type']}',
          );
        }
      }
    });

    test('mine_empty_200 (PROVISIONAL): nothing uploaded, not complete', () {
      expect(_data('mine_empty_200')['complete'], isFalse);
      for (final slot in _documents('mine_empty_200')) {
        expect(_files(slot), isEmpty);
      }
    });

    test('mine_passport_only_200: the passport only, not complete', () {
      expect(_data('mine_passport_only_200')['complete'], isFalse);
      final passport = _files(_slot('mine_passport_only_200', 'Passport'));
      expect(passport.single['id'], 13);
      expect(passport.single['fileName'], 'passport-specimen.jpg');
      expect(passport.single['driveId'], 'FAKE-DRIVE-ID-01');
      expect(_files(_slot('mine_passport_only_200', 'Attachment')), isEmpty);
    });

    test('mine_attachment_only_200: one attachment, not complete', () {
      expect(_data('mine_attachment_only_200')['complete'], isFalse);
      final attachments = _files(
        _slot('mine_attachment_only_200', 'Attachment'),
      );
      expect(attachments.single['id'], 16);
      expect(attachments.single['fileName'], 'transcript-specimen.pdf');
      expect(_files(_slot('mine_attachment_only_200', 'Passport')), isEmpty);
    });

    test('mine_complete_200: a passport and an attachment, complete', () {
      expect(_data('mine_complete_200')['complete'], isTrue);
      expect(_files(_slot('mine_complete_200', 'Passport')), hasLength(1));
      expect(_files(_slot('mine_complete_200', 'Attachment')), hasLength(1));
    });

    test('mine_ten_attachments_200: ten attachments, oldest first', () {
      expect(_data('mine_ten_attachments_200')['complete'], isTrue);
      final attachments = _files(
        _slot('mine_ten_attachments_200', 'Attachment'),
      );
      expect(attachments, hasLength(10));
      final ids = [for (final file in attachments) file['id']! as int];
      expect(ids, [...ids]..sort());
      final dates = [for (final file in attachments) '${file['createdDate']}'];
      expect(dates, [...dates]..sort());
      // The same name is kept as separate files.
      expect(
        attachments.map((file) => file['fileName']).toSet().length,
        lessThan(10),
      );
      expect(
        _files(_slot('mine_ten_attachments_200', 'Passport')),
        hasLength(1),
      );
    });

    test('mine_ten_attachments_no_passport_200: ten files, no passport', () {
      expect(
        _data('mine_ten_attachments_no_passport_200')['complete'],
        isFalse,
      );
      expect(
        _files(_slot('mine_ten_attachments_no_passport_200', 'Attachment')),
        hasLength(10),
      );
      expect(
        _files(_slot('mine_ten_attachments_no_passport_200', 'Passport')),
        isEmpty,
      );
    });
  });

  group('Documents/upload', () {
    test('upload_passport_200: the stored passport, date with an offset', () {
      final envelope = _envelope('upload_passport_200');
      expect(envelope['success'], isTrue);
      expect(envelope['message'], 'Passport uploaded successfully');
      final data = _data('upload_passport_200');
      expect(data['type'], 'Passport');
      expect(data['failed'], isEmpty);
      final file = _files(data).single;
      expect(file['fileName'], 'passport-specimen.jpg');
      expect(file['createdDate'], endsWith('+02:00'));
    });

    test('upload_passport_replace_200: the same id, a new name', () {
      final first = _files(_data('upload_passport_200')).single;
      final second = _files(_data('upload_passport_replace_200')).single;
      expect(second['id'], first['id']);
      expect(second['fileName'], isNot(first['fileName']));
      expect(second['driveId'], isNot(first['driveId']));
    });

    test('upload_attachment_200: the stored attachment', () {
      final envelope = _envelope('upload_attachment_200');
      expect(envelope['success'], isTrue);
      expect(envelope['message'], 'Attachment uploaded successfully');
      final data = _data('upload_attachment_200');
      expect(data['type'], 'Attachment');
      expect(_files(data).single['fileName'], endsWith('.pdf'));
    });

    for (final (name, message) in [
      ('upload_too_large_400', 'File is too large (max 15 MB).'),
      ('upload_bad_type_400', "Type must be 'Attachment' or 'Passport'."),
      (
        'upload_attachment_limit_400',
        'You can keep up to 10 attachments (10 already uploaded). '
            'Delete some first.',
      ),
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

  group('Documents/{id} (delete)', () {
    test('delete_200 and delete_passport_200: Document deleted, the id', () {
      for (final (name, id) in [
        ('delete_200', 14),
        ('delete_passport_200', 18),
      ]) {
        expect(_envelope(name), {
          'success': true,
          'message': 'Document deleted',
          'data': {'id': id},
        });
      }
    });

    test('delete_not_found_404: Document not found.', () {
      expect(_envelope('delete_not_found_404'), {
        'success': false,
        'message': 'Document not found.',
        'data': null,
      });
    });
  });

  group('Documents/file/{id} (download)', () {
    const files = {
      'file_pdf_200': (
        'application/pdf',
        'transcript-specimen.pdf',
        '255044462d',
      ),
      'file_png_200': (
        'image/png',
        'passport-specimen-2.png',
        '89504e470d0a1a0a',
      ),
      'file_jpg_200': (
        'image/jpeg',
        'passport-specimen.jpg',
        'ffd8ffe000104a46',
      ),
      'prod_file_pdf_200': (
        'application/pdf',
        'high-school-certificate-specimen.pdf',
        '255044462d',
      ),
      'prod_file_jpg_200': (
        'image/jpeg',
        'passport-specimen.jpg',
        'ffd8ffe000104a46',
      ),
    };

    for (final MapEntry(key: name, value: (type, fileName, magic))
        in files.entries) {
      test('$name: the type, a specimen content-disposition, a size and '
          'the magic', () {
        final headers = _headers(name);
        expect(headers['content-type'], type);
        expect(
          headers['content-disposition'],
          "attachment; filename=$fileName; filename*=UTF-8''$fileName",
        );
        final body = _file(name)['body']! as Map<String, Object?>;
        expect(body['_bytes'], isA<int>());
        expect(body['_bytes']! as int, greaterThan(0));
        expect(body['_magic'], magic);
      });
    }

    test('file_not_found_404: Document not found.', () {
      expect(_envelope('file_not_found_404'), {
        'success': false,
        'message': 'Document not found.',
        'data': null,
      });
    });
  });

  group('captured on prod (2026-12-22)', () {
    test('prod_mine_empty_200: the same shape and values as the dev reading '
        '(mine_empty_200), now captured', () {
      expect(_file('prod_mine_empty_200'), _file('mine_empty_200'));
      expect(_data('prod_mine_empty_200')['complete'], isFalse);
    });

    test('prod_mine_complete_200: a passport and an attachment, complete', () {
      expect(_data('prod_mine_complete_200')['complete'], isTrue);
      final passport = _files(_slot('prod_mine_complete_200', 'Passport'));
      final attachment = _files(_slot('prod_mine_complete_200', 'Attachment'));
      expect(passport.single['id'], 1);
      expect(passport.single['fileName'], 'passport-specimen.jpg');
      expect(passport.single['driveId'], 'FAKE-DRIVE-ID-17');
      expect(attachment.single['id'], 2);
      expect(
        attachment.single['fileName'],
        'high-school-certificate-specimen.pdf',
      );
      expect(attachment.single['driveId'], 'FAKE-DRIVE-ID-18');
      // No offset in the list (the upload reply carries +02:00).
      expect(attachment.single['createdDate'], isNot(contains('+')));
    });

    test('prod_upload_*_200: the stored file, the same shape as dev, date '
        'with a +02:00 offset', () {
      for (final (name, type, message, id, drive) in [
        (
          'prod_upload_passport_200',
          'Passport',
          'Passport uploaded successfully',
          1,
          'FAKE-DRIVE-ID-17',
        ),
        (
          'prod_upload_attachment_200',
          'Attachment',
          'Attachment uploaded successfully',
          2,
          'FAKE-DRIVE-ID-18',
        ),
      ]) {
        final envelope = _envelope(name);
        expect(envelope['success'], isTrue, reason: name);
        expect(envelope['message'], message, reason: name);
        final data = _data(name);
        expect(data.keys, unorderedEquals(['type', 'files', 'failed']));
        expect(data['type'], type, reason: name);
        expect(data['failed'], isEmpty, reason: name);
        final file = _files(data).single;
        expect(file['id'], id, reason: name);
        expect(file['driveId'], drive, reason: name);
        expect(file['createdDate'], endsWith('+02:00'), reason: name);
      }
    });

    test('prod_delete_200: Document deleted, the id (the same as dev)', () {
      expect(_envelope('prod_delete_200'), {
        'success': true,
        'message': 'Document deleted',
        'data': {'id': 3},
      });
    });
  });

  test('the 401s have no body and ask for a Bearer token', () {
    for (final name in _all.where((name) => name.endsWith('_401'))) {
      expect(_file(name)['body'], isNull, reason: name);
      expect(_file(name)['headers'], {'www-authenticate': 'Bearer'});
    }
  });

  test(
    'prod_mine_no_token_401: the same bare 401 as dev (prod, 2026-12-16)',
    () {
      // Prod serves Documents/mine: a guest gets 401, not the 404 that the
      // hand-made mine_prod_404 supposed.
      expect(_file('prod_mine_no_token_401'), _file('mine_no_token_401'));
    },
  );

  test('mine_prod_404: a bare 404, no headers and no body', () {
    final file = _file('mine_prod_404');
    expect(file['status'], 404);
    expect(file['headers'], isEmpty);
    expect(file['body'], isNull);
  });
}
