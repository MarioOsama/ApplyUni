import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The decoded ARB file at [path].
Map<String, dynamic> readArb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// The message keys of [arb]: everything but `@@locale` and `@key` metadata.
Set<String> messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

// A placeholder is `{name}` or a plural/select head `{name,`. Plural branches
// such as `=1{` or `other{` start with no name, so they don't match.
final _placeholder = RegExp(r'\{(\w+)\s*[,}]');

// group(1) is never null: the pattern's only group is not optional.
/// The placeholder names used in [message].
Set<String> placeholdersIn(String message) =>
    _placeholder.allMatches(message).map((match) => match.group(1)!).toSet();

void main() {
  // gen-l10n only warns about untranslated or mismatched messages, so a
  // missing Arabic string would ship as English without this test.
  final en = readArb('lib/l10n/app_en.arb');
  final ar = readArb('lib/l10n/app_ar.arb');

  test('English and Arabic have the same messages', () {
    expect(messageKeys(ar), messageKeys(en));
  });

  test('every English message has a description', () {
    for (final key in messageKeys(en)) {
      final meta = en['@$key'];
      expect(meta, isA<Map<String, dynamic>>(), reason: key);
      final description = (meta as Map<String, dynamic>)['description'];
      expect(description, isA<String>(), reason: key);
      expect((description as String).trim(), isNotEmpty, reason: key);
    }
  });

  test('both languages use exactly the declared placeholders', () {
    for (final key in messageKeys(en)) {
      final meta = en['@$key'] as Map<String, dynamic>;
      final declared =
          (meta['placeholders'] as Map<String, dynamic>?)?.keys.toSet() ??
          const <String>{};

      expect(placeholdersIn(en[key] as String), declared, reason: 'en $key');
      expect(placeholdersIn(ar[key] as String), declared, reason: 'ar $key');
    }
  });

  test('Arabic messages are translated, not copied', () {
    // Brand names, emails, numbers and placeholders-only strings are the
    // same in both languages on purpose.
    const sameOnPurpose = {
      'appTitle',
      'languageEnglish',
      'languageArabic',
      'authEmailHint',
      'stepCounter',
      'stepOfTotal',
      'signUpPhoneHint',
      // "EN · ع" names both languages, so it reads the same in each (U.1).
      'exploreLanguageToggle',
      // "{fields} · {programmes}": placeholders only; each half is
      // translated on its own (U.17).
      'allFieldsSummary',
      // "{field} · {level}": placeholders only; both halves come translated
      // (AP.6, AP.9).
      'applyProgrammeMeta',
      // "{percent}%", "{kind} · {date}", "{page} / {pages}" and
      // "{type} · {meta}": placeholders and punctuation only (D.1, D.4, D.15,
      // D.16).
      'documentsProgress',
      'documentsRowMeta',
      'documentsPreviewPage',
      'documentsPreviewFooter',
      // A dash and "{count}/{max}": no words to translate (PR.3, CT.1).
      'profileDetailsPhoneUnknown',
      'contactCounter',
      // The language sheet always names Arabic in English too (ST.3).
      'languageArabicEnglishName',
    };
    final copied = messageKeys(en)
        .where((key) => !sameOnPurpose.contains(key) && en[key] == ar[key])
        .toList();

    expect(copied, isEmpty);
  });

  test('the placeholder pattern skips plural branches', () {
    expect(
      placeholdersIn('{count, plural, =1{1 item} other{{count} items}}'),
      {'count'},
    );
    expect(placeholdersIn('{step} / {total}'), {'step', 'total'});
  });
}
