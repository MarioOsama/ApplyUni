// Spec 007 (2026-11-29): the plurals for several attachments render in
// English and Arabic for every count that picks another category, with
// Western digits in both languages.
import 'dart:ui';

import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _counts = [0, 1, 2, 3, 10, 11, 100];

final _arabicIndicDigits = RegExp('[٠-٩۰-۹]');

final Map<String, String Function(AppLocalizations l10n, int n)> _plurals = {
  'documentsFilesCount': (l10n, n) => l10n.documentsFilesCount(n),
  'documentsAttachmentLimitNote': (l10n, n) =>
      l10n.documentsAttachmentLimitNote(n),
  'documentsFailedAttachmentLimit': (l10n, n) =>
      l10n.documentsFailedAttachmentLimit(n),
  'documentsSummaryPassportAttachments': (l10n, n) =>
      l10n.documentsSummaryPassportAttachments(n),
  'documentsAttachmentNote': (l10n, n) => l10n.documentsAttachmentNote(n),
};

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  for (final MapEntry(key: name, value: render) in _plurals.entries) {
    for (final count in _counts) {
      for (final (language, l10n) in [('en', en), ('ar', ar)]) {
        test('$name, $language, $count: a finished sentence in Western '
            'digits', () {
          final text = render(l10n, count);
          expect(text.trim(), isNotEmpty);
          expect(text, isNot(contains('{')));
          expect(text, isNot(contains('plural')));
          expect(text, isNot(matches(_arabicIndicDigits)));
        });
      }
    }
  }

  group('English', () {
    test('one is singular, the rest plural, and zero reads as 0', () {
      expect(en.documentsFilesCount(1), '1 file');
      expect(en.documentsFilesCount(0), '0 files');
      expect(en.documentsFilesCount(2), '2 files');
      expect(en.documentsFilesCount(100), '100 files');
      expect(en.documentsAttachmentLimitNote(1), contains('1 attachment.'));
      expect(en.documentsAttachmentLimitNote(10), contains('10 attachments.'));
      expect(en.documentsFailedAttachmentLimit(10), contains('10 attachments'));
      expect(
        en.documentsSummaryPassportAttachments(1),
        endsWith('1 attachment'),
      );
      expect(
        en.documentsSummaryPassportAttachments(3),
        endsWith('3 attachments'),
      );
    });

    test('the group counter names both numbers', () {
      expect(en.documentsGroupCountOf(1, 1), '1 of 1');
      expect(en.documentsGroupCountOf(3, 10), '3 of 10');
    });
  });

  group('Arabic', () {
    test('every CLDR category reads its own form', () {
      expect(ar.documentsFilesCount(0), 'لا ملفات');
      expect(ar.documentsFilesCount(1), 'ملف واحد');
      expect(ar.documentsFilesCount(2), 'ملفان');
      expect(ar.documentsFilesCount(3), '3 ملفات');
      expect(ar.documentsFilesCount(10), '10 ملفات');
      expect(ar.documentsFilesCount(11), '11 ملفاً');
      expect(ar.documentsFilesCount(100), '100 ملف');
    });

    test('the attachment forms follow the same categories', () {
      expect(ar.documentsAttachmentLimitNote(1), contains('مرفق واحد'));
      expect(ar.documentsAttachmentLimitNote(2), contains('مرفقين'));
      expect(ar.documentsAttachmentLimitNote(10), contains('10 مرفقات'));
      expect(ar.documentsAttachmentLimitNote(11), contains('11 مرفقاً'));
      expect(ar.documentsFailedAttachmentLimit(2), contains('مرفقان'));
      expect(
        ar.documentsSummaryPassportAttachments(100),
        endsWith('100 مرفق'),
      );
    });

    test('the group counter names both numbers', () {
      expect(ar.documentsGroupCountOf(1, 1), '1 من 1');
      expect(ar.documentsGroupCountOf(3, 10), '3 من 10');
    });
  });
}
