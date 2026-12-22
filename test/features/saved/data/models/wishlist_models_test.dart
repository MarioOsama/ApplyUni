import 'package:apply_uni_app/features/saved/data/models/wishlist_entry_model.dart';
import 'package:apply_uni_app/features/saved/data/models/wishlist_item_model.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apply/apply_samples.dart';
import '../../saved_fixtures.dart';

Map<String, dynamic> _data(String name) =>
    (savedFixtureBody(name)! as Map<String, dynamic>)['data']
        as Map<String, dynamic>;

List<SavedProgramme> _rows(String name) {
  final body = savedFixtureBody(name)! as Map<String, dynamic>;
  return WishlistItemModel.toEntities(
    WishlistItemModel.listFromData(body['data']),
  );
}

void main() {
  group('wishlist_list_empty_200', () {
    test('no items', () {
      expect(_rows('wishlist_list_empty_200'), isEmpty);
    });
  });

  group('wishlist_list_three_200', () {
    late List<SavedProgramme> rows;

    setUp(() => rows = _rows('wishlist_list_three_200'));

    test('three rows, newest first, as the server sent them', () {
      expect(rows.map((r) => r.programmeId), [367, 29, 272]);
      expect(rows.map((r) => r.entryId), [3, 2, 1]);
    });

    test('the first row carries every field', () {
      final row = rows.first;
      expect(row.name, 'Diploma in Accounting');
      expect(row.universityId, 5);
      expect(row.universityName, 'جامعة Mahsa');
      expect(row.fee, '1900');
      expect(row.levelId, 6);
      expect(row.levelName, 'Diploma');
      expect(row.departmentId, 1);
      expect(row.departmentName, 'ACCOUNTING, BANKING, FINANCE');
    });

    test('the logo is the address as sent', () {
      expect(
        rows.first.universityLogoUrl,
        Uri.parse(
          'https://abeereducation.com/storage/universities_logos/thumbs/'
          '01J30GZEW29458BEDX9HTM8GKV.webp',
        ),
      );
    });

    test('a date with no offset is read as UTC', () {
      expect(
        rows.first.savedAt,
        DateTime.utc(2026, 11, 10, 14, 30, 31, 425, 476),
      );
      expect(rows.first.savedAt.isUtc, isTrue);
    });
  });

  group('wishlist_add_200 and wishlist_add_again_200', () {
    test('the entry: id, programme and a date with an offset', () {
      final entry = WishlistEntryModel.fromJson(_data('wishlist_add_200'));
      expect(entry.id, 1);
      expect(entry.programId, 272);
      // 14:30 at +02:00 is 12:30 UTC.
      expect(entry.savedAt, DateTime.utc(2026, 11, 10, 12, 30, 29, 683, 845));
    });

    test('the same entry again, its date with no offset (read as UTC)', () {
      final entry = WishlistEntryModel.fromJson(
        _data('wishlist_add_again_200'),
      );
      expect(entry.id, 1);
      expect(entry.programId, 272);
      expect(entry.savedAt, DateTime.utc(2026, 11, 10, 14, 30, 29, 683, 845));
    });

    test('a date that is not one is a FormatException', () {
      const entry = WishlistEntryModel(
        id: 1,
        programId: 2,
        createdDate: 'soon',
      );
      expect(() => entry.savedAt, throwsFormatException);
    });
  });

  group('prod_wishlist_list_* (prod, 2026-12-22)', () {
    test('prod_wishlist_list_empty_200: no items', () {
      expect(_rows('prod_wishlist_list_empty_200'), isEmpty);
    });

    test('prod_wishlist_list_two_200: two rows, newest first, with the same '
        'nested fields as dev', () {
      final rows = _rows('prod_wishlist_list_two_200');
      expect(rows.map((r) => r.entryId), [2, 1]);
      expect(rows.map((r) => r.programmeId), [2755, 54]);

      final full = rows.last;
      expect(full.name, 'BA (Hons) in Accounting and Finance');
      expect(full.universityId, 1);
      expect(full.universityName, 'جامعة APU');
      expect(full.fee, '7000');
      expect(full.levelId, 5);
      expect(full.levelName, 'Bachelor');
      expect(full.departmentId, 1);
      expect(full.departmentName, 'ACCOUNTING, BANKING, FINANCE');
      expect(full.universityLogoUrl, isNotNull);
    });

    test('prod_wishlist_list_two_200: a programme with no fee, duration or '
        'intake still maps', () {
      final item = _rows('prod_wishlist_list_two_200').first;
      expect(item.name, 'Bachelor of Finance (Honours)');
      expect(item.fee, isNull);
    });

    test('prod_wishlist_list_two_200: the list dates have no offset (read as '
        'UTC)', () {
      final rows = _rows('prod_wishlist_list_two_200');
      expect(rows.first.savedAt.isUtc, isTrue);
      expect(
        rows.first.savedAt,
        DateTime.utc(2026, 12, 22, 12, 44, 52, 701, 2),
      );
    });

    test('prod_wishlist_add_200: the entry, the same instant as the list but '
        'with a +02:00 offset', () {
      final entry = WishlistEntryModel.fromJson(
        _data('prod_wishlist_add_200'),
      );
      expect(entry.id, 1);
      expect(entry.programId, 54);
      // 12:44 at +02:00 is 10:44 UTC.
      expect(
        entry.savedAt,
        DateTime.utc(2026, 12, 22, 10, 44, 52, 175, 333),
      );
    });
  });

  group('wishlist_item_null_program_PROVISIONAL', () {
    test('the item whose programme is gone is dropped', () {
      final rows = _rows('wishlist_item_null_program_PROVISIONAL');
      expect(rows, hasLength(2));
      expect(rows.map((r) => r.programmeId), isNot(contains(272)));
    });

    test('its programme id is reported as left the catalogue', () {
      final body =
          savedFixtureBody('wishlist_item_null_program_PROVISIONAL')!
              as Map<String, dynamic>;
      final items = WishlistItemModel.listFromData(body['data']);
      expect(WishlistItemModel.leftCatalogueIds(items), [272]);
    });

    test('a list with every programme reports none', () {
      final body =
          savedFixtureBody('wishlist_list_three_200')! as Map<String, dynamic>;
      final items = WishlistItemModel.listFromData(body['data']);
      expect(WishlistItemModel.leftCatalogueIds(items), isEmpty);
    });
  });

  group('listFromData', () {
    test('anything but a list of objects is a FormatException', () {
      expect(() => WishlistItemModel.listFromData(null), throwsFormatException);
      expect(
        () => WishlistItemModel.listFromData({'a': 1}),
        throwsFormatException,
      );
      expect(() => WishlistItemModel.listFromData([1]), throwsFormatException);
    });
  });

  group('toEntity', () {
    test('trims the text, blank becomes null and a storage path resolves', () {
      final item = WishlistItemModel.fromJson(const {
        'id': 9,
        'programId': 4,
        'createdDate': '2026-11-10T14:30:31Z',
        'program': {
          'id': 4,
          'name': ' Law ',
          'universityId': 2,
          'universityName': ' جامعة X ',
          'universityLogoUrl': '/storage/logos/x.webp',
          'feePerYear': ' ',
          'degreeName': '',
        },
      });
      final row = item.toEntity()!;
      expect(row.name, 'Law');
      expect(row.universityName, 'جامعة X');
      expect(row.universityLogoUrl?.path, endsWith('storage/logos/x.webp'));
      expect(row.universityLogoUrl?.hasScheme, isTrue);
      expect(row.fee, isNull);
      expect(row.levelName, isNull);
      expect(row.levelId, isNull);
    });
  });

  group('SavedProgramme.fromProgramme', () {
    test('the optimistic row: no entry id, saved now, no logo', () {
      final now = DateTime.utc(2026, 11, 11, 9);
      final programme = ApplySamples.programme();

      final row = SavedProgramme.fromProgramme(programme, now: now);

      expect(row.entryId, isNull);
      expect(row.programmeId, 29);
      expect(row.savedAt, now);
      expect(row.name, 'Diploma in Accounting');
      expect(row.universityId, 1);
      expect(row.universityName, 'جامعة APU');
      expect(row.universityLogoUrl, isNull);
      expect(row.fee, '5800');
      expect(row.levelId, 6);
      expect(row.levelName, 'Diploma');
      expect(row.departmentId, 1);
      expect(row.departmentName, 'ACCOUNTING, BANKING, FINANCE');
    });

    test('without a clock it is saved now', () {
      final before = DateTime.now();
      final row = SavedProgramme.fromProgramme(ApplySamples.programme());
      expect(row.savedAt.isBefore(before), isFalse);
    });

    test('confirmed takes the entry id and date, nothing else', () {
      final row = SavedProgramme.fromProgramme(ApplySamples.programme());
      final at = DateTime.utc(2026);
      final done = row.confirmed(entryId: 7, savedAt: at);
      expect(done.entryId, 7);
      expect(done.savedAt, at);
      expect(done.programmeId, row.programmeId);
      expect(done.name, row.name);
    });
  });
}
