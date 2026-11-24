// The " · " in the apply and compare strings keeps its dot with the word
// before it (a no-break space), so a wrapped line never starts with the dot
// (device check 2026-11-12, Arabic at text scale 1.3). The "/" in the fee
// strings keeps no-break spaces too, so "{fee} / year" never splits.
import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

const String _nbsp = ' ';

void main() {
  for (final lang in ['en', 'ar']) {
    test('$lang: no apply or compare string has a breaking space before a '
        'dot', () {
      final arb =
          jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
              as Map<String, dynamic>;
      final offenders = [
        for (final entry in arb.entries)
          if (RegExp(r'^(apply|compare)[A-Za-z]*$').hasMatch(entry.key) &&
              entry.value is String &&
              (entry.value as String).contains(' ·'))
            entry.key,
      ];
      expect(offenders, isEmpty);
    });
  }

  test('"added to compare" keeps the dot and the count with their words', () {
    expect(
      AppLocalizationsEn().compareAdded(2),
      'Added to compare$_nbsp·${_nbsp}2${_nbsp}of${_nbsp}3',
    );
    expect(
      AppLocalizationsAr().compareAdded(2),
      'أُضيف إلى المقارنة$_nbsp·${_nbsp}2$_nbspمن${_nbsp}3',
    );
  });

  test('the programme meta line and the done label use the no-break space', () {
    expect(AppLocalizationsEn().applyProgrammeMeta('A', 'B'), 'A$_nbsp· B');
    expect(AppLocalizationsAr().applyProgrammeMeta('A', 'B'), 'A$_nbsp· B');
    expect(AppLocalizationsAr().applyDoneSelected(2), 'تم$_nbsp· 2 من 5');
  });

  test('the fee "/ year" parts keep the slash with the fee and the word', () {
    expect(
      AppLocalizationsEn().programmeFeePerYear('5800'),
      '5800$_nbsp/${_nbsp}year',
    );
    expect(
      AppLocalizationsAr().programmeFeePerYear('5800'),
      '5800$_nbsp/$_nbspسنة',
    );
    expect(
      AppLocalizationsEn().applyOfferingLine('Malaysia', '5800'),
      'Malaysia$_nbsp· 5800$_nbsp/${_nbsp}year',
    );
    expect(
      AppLocalizationsAr().applyOfferingLine('ماليزيا', '5800'),
      'ماليزيا$_nbsp· 5800$_nbsp/$_nbspسنة',
    );
    expect(AppLocalizationsEn().compareRowFee, 'Fee$_nbsp/${_nbsp}year');
    // Arabic keeps only the space before the slash: with both, the label is
    // one unbreakable word, which widens the label column until three
    // columns no longer fit at 402 (compare_page_test).
    expect(AppLocalizationsAr().compareRowFee, 'الرسوم$_nbsp/ سنة');
  });

  for (final lang in ['en', 'ar']) {
    test('$lang: no apply, saved or compare string has a breaking space '
        'around a slash', () {
      final arb =
          jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
              as Map<String, dynamic>;
      final offenders = [
        for (final entry in arb.entries)
          if (RegExp(r'^(apply|saved|compare)[A-Za-z]*$').hasMatch(entry.key) &&
              entry.value is String &&
              (entry.value as String).contains(' / '))
            entry.key,
      ];
      expect(offenders, isEmpty);
    });
  }
}
