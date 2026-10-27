import 'dart:convert';
import 'dart:ui';

import 'package:apply_uni_app/core/utils/arabic_folding.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:flutter/services.dart';

/// Every country a phone number can be typed under, with English and
/// Arabic names (spec 003 data-model §10, research R8).
///
/// The names come from `assets/data/countries.json` (CLDR); the dialling
/// codes from the phone parser's metadata, so they can't drift from its
/// rules. Lists are sorted by name in the shown language: Arabic ignores
/// a leading "ال" and hamza forms, English ignores accents and case.
class CountryCatalog {
  /// A catalog of [countries], in any order.
  CountryCatalog(Iterable<CountryOption> countries)
    : _byIso = {for (final c in countries) c.iso: c},
      _sorted = {};

  /// Reads a catalog from the asset's JSON: `[{"iso", "en", "ar"}, …]`.
  factory CountryCatalog.fromJson(String json) {
    final entries = (jsonDecode(json) as List<Object?>)
        .cast<Map<String, Object?>>();
    return CountryCatalog([
      for (final entry in entries)
        if (entry case {
          'iso': final String iso,
          'en': final String en,
          'ar': final String ar,
        })
          CountryOption(
            iso: iso,
            dialCode: PhoneRules.dialCodeOf(iso),
            nameEn: en,
            nameAr: ar,
          ),
    ]);
  }

  /// The asset the countries are read from.
  static const String assetPath = 'assets/data/countries.json';

  /// The ISO code of the default country, Egypt (+20).
  static const String defaultIso = 'EG';

  /// Reads the catalog from [bundle]'s [assetPath].
  static Future<CountryCatalog> load(AssetBundle bundle) async =>
      CountryCatalog.fromJson(await bundle.loadString(assetPath));

  final Map<String, CountryOption> _byIso;
  // One sorted list per language, built on first use.
  final Map<String, List<CountryOption>> _sorted;

  /// The country with ISO code [iso], or null.
  CountryOption? byIso(String iso) => _byIso[iso.toUpperCase()];

  /// Egypt, which a new phone number starts on (FR-006).
  CountryOption get defaultCountry =>
      _byIso[defaultIso] ??
      // The asset always has Egypt; a hand-built catalog may not.
      CountryOption(
        iso: defaultIso,
        dialCode: PhoneRules.dialCodeOf(defaultIso),
        nameEn: 'Egypt',
        nameAr: 'مصر',
      );

  /// Every country, sorted by its name in [locale]'s language.
  List<CountryOption> all(Locale locale) =>
      _sorted[locale.languageCode] ??= List.unmodifiable(
        _byIso.values.toList()..sort((a, b) {
          final byName = _sortKey(a, locale).compareTo(_sortKey(b, locale));
          return byName != 0 ? byName : a.iso.compareTo(b.iso);
        }),
      );

  /// The countries matching [query], in [all]'s order.
  ///
  /// A query matches a name in either language (folded, anywhere in it),
  /// an ISO code, or the start of a dialling code; a leading `+` or `00`
  /// is ignored, and Arabic-Indic digits count as digits. An empty query
  /// matches everything.
  List<CountryOption> search(String query, Locale locale) {
    final text = query.trim();
    if (text.isEmpty) return all(locale);
    final digits = _digitsOf(text);
    final name = _fold(text);
    final iso = text.toUpperCase();
    return [
      for (final country in all(locale))
        if ((digits != null && country.dialCode.startsWith(digits)) ||
            country.iso == iso ||
            _fold(country.nameEn).contains(name) ||
            _fold(country.nameAr).contains(name))
          country,
    ];
  }

  static String _sortKey(CountryOption country, Locale locale) =>
      locale.languageCode == 'ar'
      ? sortKeyArabic(country.nameAr)
      : _foldLatin(country.nameEn.toLowerCase());

  static String _fold(String text) =>
      _foldLatin(foldArabic(text).toLowerCase());

  // The query as dialling-code digits, or null when it isn't one.
  static String? _digitsOf(String text) {
    var value = text.replaceAll(RegExp(r'[\s\-]'), '');
    if (value.startsWith('+')) {
      value = value.substring(1);
    } else if (value.startsWith('00')) {
      value = value.substring(2);
    }
    if (value.isEmpty) return null;
    final out = StringBuffer();
    for (final rune in value.runes) {
      final digit = _digitValue(rune);
      if (digit == null) return null;
      out.write(digit);
    }
    return out.toString();
  }

  static int? _digitValue(int rune) {
    const zeros = [0x30, 0x0660, 0x06F0]; // Western, Arabic-Indic, Persian.
    for (final zero in zeros) {
      if (rune >= zero && rune <= zero + 9) return rune - zero;
    }
    return null;
  }

  // The accented Latin letters CLDR's English names use (Åland, Côte
  // d’Ivoire, Curaçao, São Tomé, Türkiye…), so they sort and match as
  // their plain letters.
  static const Map<String, String> _latin = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
    'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', //
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y', //
    '’': "'",
  };

  static String _foldLatin(String lowerCased) {
    final out = StringBuffer();
    for (final rune in lowerCased.runes) {
      final char = String.fromCharCode(rune);
      out.write(_latin[char] ?? char);
    }
    return out.toString();
  }
}
