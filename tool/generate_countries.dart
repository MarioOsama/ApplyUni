// Builds assets/data/countries.json: the English and Arabic name of every
// country the phone number parser knows (spec 003, research R8).
//
// Source: Unicode CLDR 48.2.3, package cldr-localenames-full,
// main/en/territories.json and main/ar/territories.json, from
// https://github.com/unicode-org/cldr-json/tree/48.2.3/cldr-json/cldr-localenames-full
// (downloaded 2026-10-26). CLDR data is under the Unicode License v3,
// shipped as assets/licenses/cldr-unicode-3.0.txt.
//
// Usage:
//   dart run tool/generate_countries.dart --en <en/territories.json>
//       --ar <ar/territories.json>
//   dart run tool/generate_countries.dart --check
//
// The CLDR files are downloaded by hand into a folder outside the repo; the
// tool itself never touches the network. Dial codes are not stored: they come
// from phone_numbers_parser at run time, so they can't drift from the
// validation rules.
//
// Exit codes:
//   0  the asset was written, or --check found nothing wrong
//   1  --check found a problem, or the inputs lack a name the parser needs
//   2  the arguments are wrong, or a file is missing or unreadable
import 'dart:convert';
import 'dart:io';

import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// The asset this tool writes and checks, relative to the package root.
const String countriesAssetPath = 'assets/data/countries.json';

/// Exit code when the asset was written or passed the check.
const int exitPassed = 0;

/// Exit code when the check failed or the CLDR data lacks a needed name.
const int exitInvalid = 1;

/// Exit code when the arguments are wrong or a file can't be read.
const int exitInputError = 2;

const _usage =
    'Usage: dart run tool/generate_countries.dart '
    '--en <en/territories.json> --ar <ar/territories.json>\n'
    '   or: dart run tool/generate_countries.dart --check';

/// The ISO 3166 alpha-2 codes phone_numbers_parser can validate.
Set<String> parserIsoCodes() => {for (final code in IsoCode.values) code.name};

/// One country in the asset.
class CountryEntry {
  /// Creates the entry for [iso] with its English and Arabic names.
  const CountryEntry({required this.iso, required this.en, required this.ar});

  /// The ISO 3166 alpha-2 code, for example `EG`.
  final String iso;

  /// The English name, for example `Egypt`.
  final String en;

  /// The Arabic name, for example `مصر`.
  final String ar;

  /// The asset's JSON form, with keys in a fixed order.
  Map<String, String> toJson() => {'iso': iso, 'en': en, 'ar': ar};
}

/// Raised when the CLDR data can't produce a complete asset.
class CountriesException implements Exception {
  /// Creates the exception with a human-readable [message].
  const CountriesException(this.message);

  /// What is wrong, for the tool's error output.
  final String message;

  @override
  String toString() => message;
}

/// Reads the territory names from one CLDR `territories.json` file for
/// [locale] (`en` or `ar`).
///
/// Throws a [FormatException] when the JSON doesn't have CLDR's shape.
Map<String, String> readTerritories(String json, String locale) {
  if (jsonDecode(json) case {'main': final Map<String, dynamic> main}) {
    if (main[locale] case {
      'localeDisplayNames': {'territories': final Map<String, dynamic> names},
    }) {
      return {
        for (final MapEntry(:key, :value) in names.entries)
          if (value is String) key: value,
      };
    }
  }
  throw FormatException('not a CLDR territories file for "$locale"');
}

/// Builds the sorted entries for every code in [isoCodes] from the CLDR
/// names in [en] and [ar].
///
/// Only plain keys are used: `-alt-short`, `-alt-variant` and other `-alt-`
/// forms are ignored, as are regions (`001`, `150`) and codes the parser
/// doesn't know. Throws a [CountriesException] naming every code that lacks a
/// non-empty name, so a fresh asset never fails [checkCountries].
List<CountryEntry> buildCountries({
  required Map<String, String> en,
  required Map<String, String> ar,
  required Set<String> isoCodes,
}) {
  final missing = <String>[];
  final entries = <CountryEntry>[];
  for (final iso in isoCodes.toList()..sort()) {
    final enName = en[iso]?.trim() ?? '';
    final arName = ar[iso]?.trim() ?? '';
    if (enName.isEmpty || arName.isEmpty) {
      missing.add(iso);
      continue;
    }
    entries.add(CountryEntry(iso: iso, en: enName, ar: arName));
  }
  if (missing.isNotEmpty) {
    throw CountriesException('No English or Arabic name for: $missing');
  }
  return entries;
}

/// Encodes [entries] as the asset's text: a JSON array with one entry per
/// line (readable diffs), UTF-8 names left unescaped, and a trailing newline.
String encodeCountries(List<CountryEntry> entries) {
  final lines = entries.map((entry) => '  ${jsonEncode(entry.toJson())}');
  return '[\n${lines.join(',\n')}\n]\n';
}

/// Checks the asset text [json] against [isoCodes] and returns every problem
/// found, or an empty list when the asset is valid.
///
/// The asset is valid when it is a JSON array of objects with non-empty
/// string `iso`, `en` and `ar` fields, has no duplicate codes, and holds
/// exactly the codes in [isoCodes].
List<String> checkCountries(String json, Set<String> isoCodes) {
  final Object? root;
  try {
    root = jsonDecode(json);
  } on FormatException catch (error) {
    return ['not valid JSON: ${error.message}'];
  }
  if (root is! List) return ['not a JSON array'];

  final problems = <String>[];
  final seen = <String>{};
  for (final (index, item) in root.indexed) {
    if (item is! Map) {
      problems.add('entry $index is not an object');
      continue;
    }
    final iso = item['iso'];
    if (iso is! String || iso.isEmpty) {
      problems.add('entry $index has no iso code');
      continue;
    }
    if (!seen.add(iso)) problems.add('$iso is listed twice');
    for (final field in const ['en', 'ar']) {
      final name = item[field];
      if (name is! String || name.trim().isEmpty) {
        problems.add('$iso has no "$field" name');
      }
    }
  }

  final missing = isoCodes.difference(seen).toList()..sort();
  final extra = seen.difference(isoCodes).toList()..sort();
  if (missing.isNotEmpty) problems.add('missing codes: $missing');
  if (extra.isNotEmpty) problems.add('codes the parser does not know: $extra');
  return problems;
}

/// Runs the tool and returns the process exit code.
///
/// [assetPath] is where the asset is written or checked; tests point it at a
/// temporary file. Reports go to [out] and errors to [err], which default to
/// stdout and stderr.
int run(
  List<String> args, {
  String assetPath = countriesAssetPath,
  StringSink? out,
  StringSink? err,
}) {
  final output = out ?? stdout;
  final errors = err ?? stderr;

  if (args.length == 1 && args.single == '--check') {
    return _check(assetPath, output, errors);
  }

  final paths = _readPaths(args);
  if (paths == null) {
    errors.writeln(_usage);
    return exitInputError;
  }

  final Map<String, String> en;
  final Map<String, String> ar;
  try {
    en = readTerritories(File(paths.en).readAsStringSync(), 'en');
    ar = readTerritories(File(paths.ar).readAsStringSync(), 'ar');
  } on FileSystemException catch (error) {
    errors.writeln('Could not read ${error.path}: ${error.message}');
    return exitInputError;
  } on FormatException catch (error) {
    errors.writeln('Could not parse the CLDR input: ${error.message}');
    return exitInputError;
  }

  final List<CountryEntry> entries;
  try {
    entries = buildCountries(en: en, ar: ar, isoCodes: parserIsoCodes());
  } on CountriesException catch (error) {
    errors.writeln(error.message);
    return exitInvalid;
  }

  File(assetPath)
    ..createSync(recursive: true)
    ..writeAsStringSync(encodeCountries(entries));
  output.writeln('Wrote ${entries.length} countries to $assetPath');
  return exitPassed;
}

int _check(String assetPath, StringSink out, StringSink err) {
  final file = File(assetPath);
  if (!file.existsSync()) {
    err.writeln('Asset not found: $assetPath');
    return exitInputError;
  }
  final problems = checkCountries(file.readAsStringSync(), parserIsoCodes());
  if (problems.isEmpty) {
    out.writeln('$assetPath: OK');
    return exitPassed;
  }
  for (final problem in problems) {
    err.writeln('$assetPath: $problem');
  }
  return exitInvalid;
}

/// The two input paths from `--en <path> --ar <path>`, in either order, or
/// null when the arguments are anything else.
({String en, String ar})? _readPaths(List<String> args) {
  if (args.length != 4) return null;
  final values = <String, String>{};
  for (var i = 0; i < args.length; i += 2) {
    final flag = args[i];
    if ((flag != '--en' && flag != '--ar') || values.containsKey(flag)) {
      return null;
    }
    values[flag] = args[i + 1];
  }
  // Two distinct flags, each --en or --ar, so both keys are set.
  return (en: values['--en']!, ar: values['--ar']!);
}

// Sets exitCode instead of calling exit() so buffered output is flushed
// before the process ends.
void main(List<String> args) {
  exitCode = run(args);
}
