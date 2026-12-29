// The store listing check CI runs after the PROVISIONAL gate (spec 010, T034).
//
// The release pipeline uploads the text and images under `fastlane/` as they
// are, and both stores refuse an over-long field or a screenshot of the wrong
// size only after the upload has started. This tool reads the same files and
// applies the limits of contracts/store-metadata.md (research R1) first. Like
// the other tools it needs nothing beyond the SDK, so CI runs it with no
// extra `pub get`.
//
// Usage:
//   dart run tool/check_store_metadata.dart [--strict] [--testflight] [--no-play]
//       [--play-only] [package-root]
//
// `package-root` defaults to the current directory.
//
// Default mode (CI) checks the limits and formats of every file that exists,
// and asks for the full text set only of a locale folder that exists, so a
// listing can grow one locale at a time. With no `fastlane/metadata` and no
// `fastlane/screenshots` it prints "no store metadata yet" and passes.
//
// `--strict` (release uploads) also needs every text file of all four
// locales, the top-level files, the review contact, the Play icon, feature
// graphic and phone screenshots, and at least one App Store screenshot of
// each required size per locale: iPhone 6.9-inch (1320x2868) and iPad 13-inch
// (2064x2752), because the app targets iPhone and iPad and Apple refuses an
// update that drops a device the live version supports. iPhone 6.3-inch
// (1206x2622) is allowed but optional (Apple scales the 6.9-inch set down); it
// still counts against the maximum of 10 per size.
//
// `--testflight` (the `vX.Y.Z-testflight` release tag) is strict for the App
// Store half only, and implies `--strict`. It relaxes exactly what outside
// people have not delivered yet and what that mode does not upload:
//   - `privacy_url.txt` may be missing (if the file exists it is checked);
//   - the App Review information is not checked (it is not uploaded);
//   - Google Play texts and images are not checked (Play is not part of it).
// Everything else stays strict, including the App Store texts, the top-level
// files and the required App Store screenshots above.
//
// `--no-play` (a `vX.Y.Z` or `vX.Y.Z-review` release while there is no Google
// Play account yet) is strict like `--strict` and implies it, but leaves out
// every Google Play text and image, because the release uploads none of them.
// Unlike `--testflight` it still needs the privacy URL and the App Review
// information, which the App Store submission uses. If `--testflight` is given
// as well, TestFlight's rules apply (it already leaves Google Play out).
//
// `--play-only` (the `vX.Y.Z-play` and `vX.Y.Z-play-review` release tags,
// Android only) is strict for the Google Play texts and images and implies
// `--strict`. It skips the App Store texts, screenshots, top-level files and
// review information, with one exception: `privacy_url.txt` of both App Store
// locales is still needed, because Google Play needs a privacy policy too.
// fastlane does not send it to Play (it is entered in Play Console); the file
// is the repository's record of the address. It cannot be combined with
// `--testflight` or `--no-play`, which leave Google Play out.
//
// Exit codes:
//   0  nothing is wrong
//   1  at least one problem
//   2  the root is missing, or the arguments are wrong
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Exit code when every checked file is within its limits.
const int exitPassed = 0;

/// Exit code when at least one file breaks a limit or is missing.
const int exitProblems = 1;

// Kept apart from [exitProblems] so a wrong working directory is not
// mistaken for a real finding.
/// Exit code when the root is missing or the arguments are wrong.
const int exitInputError = 2;

/// The App Store locales, as fastlane names them.
const List<String> appStoreLocales = ['en-GB', 'ar-SA'];

/// The Google Play locales, as fastlane names them.
const List<String> playLocales = ['en-US', 'ar'];

/// The App Store text folder, relative to the package root.
const String metadataPath = 'fastlane/metadata';

/// The Google Play text and image folder, relative to the package root.
const String playPath = 'fastlane/metadata/android';

/// The App Store screenshots folder, relative to the package root.
const String screenshotsPath = 'fastlane/screenshots';

/// The allowed App Store screenshot sizes, as `WxH` (portrait): iPhone
/// 6.9-inch, iPad 13-inch and the optional iPhone 6.3-inch.
const List<String> appStoreScreenshotSizes = [
  ...appStoreScreenshotSizesRequired,
  '1206x2622',
];

/// The sizes strict and TestFlight modes need at least one of per locale.
const List<String> appStoreScreenshotSizesRequired = [
  '1320x2868',
  '2064x2752',
];

/// Most App Store screenshots per size and locale.
const int appStoreScreenshotsMax = 10;

/// The only primary category the app is listed under.
const String primaryCategory = 'EDUCATION';

/// The app's own name: keywords must not repeat it, the store indexes it.
const String appName = 'ApplyUni';

const String _privacyUrlFile = 'privacy_url.txt';

const String _appStore = 'App Store';
const String _play = 'Google Play';

/// How one text file is checked.
class _Rule {
  const _Rule(
    this.file, {
    required this.max,
    this.min = 1,
    this.bytes = false,
    this.singleLine = false,
    this.extra,
  });

  final String file;
  final int min;
  final int max;

  /// Whether the limit counts UTF-8 bytes instead of characters.
  final bool bytes;
  final bool singleLine;

  /// Returns a problem text for a rule that is not a plain length.
  final String? Function(String text)? extra;

  String get label => file.replaceAll('.txt', '');
}

String? _urlProblem(String text) {
  final uri = Uri.tryParse(text);
  if (!text.startsWith('https://') ||
      RegExp(r'\s').hasMatch(text) ||
      uri == null ||
      uri.host.isEmpty) {
    return 'must be a full https:// URL';
  }
  return null;
}

String? _keywordsProblem(String text) {
  if (text.contains('،')) {
    return 'uses the Arabic comma; keywords are separated by ","';
  }
  if (RegExp(r'\s,|,\s').hasMatch(text)) {
    return 'has a space next to a comma; keywords are separated by "," only';
  }
  if (text.split(',').any((keyword) => keyword.trim().isEmpty)) {
    return 'has an empty keyword (a leading, trailing or double comma)';
  }
  if (text.toLowerCase().contains(appName.toLowerCase())) {
    return 'repeats the app name "$appName", which the store already indexes';
  }
  return null;
}

String? _phoneProblem(String text) => RegExp(r'^\+[0-9][0-9 ]*$').hasMatch(text)
    ? null
    : 'must be in international format: "+" then digits and spaces only';

String? _categoryProblem(String text) =>
    text == primaryCategory ? null : 'must be $primaryCategory';

// Also checked on its own by the Play-only mode.
const _Rule _privacyRule = _Rule(
  _privacyUrlFile,
  max: 2000,
  singleLine: true,
  extra: _urlProblem,
);

const List<_Rule> _appStoreRules = [
  _Rule('name.txt', min: 2, max: 30, singleLine: true),
  _Rule('subtitle.txt', max: 30, singleLine: true),
  _Rule(
    'keywords.txt',
    max: 100,
    bytes: true,
    singleLine: true,
    extra: _keywordsProblem,
  ),
  _Rule('promotional_text.txt', max: 170),
  _Rule('description.txt', max: 4000),
  _Rule('release_notes.txt', max: 4000),
  _Rule('support_url.txt', max: 2000, singleLine: true, extra: _urlProblem),
  _Rule('marketing_url.txt', max: 2000, singleLine: true, extra: _urlProblem),
  _privacyRule,
];

const List<_Rule> _playRules = [
  _Rule('title.txt', max: 30, singleLine: true),
  _Rule('short_description.txt', max: 80, singleLine: true),
  _Rule('full_description.txt', max: 4000),
];

const _Rule _changelogRule = _Rule('changelog', max: 500);

const List<_Rule> _topLevelRules = [
  _Rule('copyright.txt', max: 200, singleLine: true),
  _Rule(
    'primary_category.txt',
    max: 50,
    singleLine: true,
    extra: _categoryProblem,
  ),
];

// demo_user and demo_password are written from secrets in the release job
// and are gitignored, so they are never required here.
const List<_Rule> _reviewRules = [
  _Rule('first_name.txt', max: 100, singleLine: true),
  _Rule('last_name.txt', max: 100, singleLine: true),
  _Rule('phone_number.txt', max: 50, singleLine: true, extra: _phoneProblem),
  _Rule('email_address.txt', max: 200, singleLine: true),
  _Rule('notes.txt', max: 4000),
];

/// What a PNG's header says.
class PngInfo {
  /// Creates the header facts of a PNG.
  const PngInfo({
    required this.width,
    required this.height,
    required this.colorType,
    required this.hasTransparencyChunk,
  });

  /// Width in pixels.
  final int width;

  /// Height in pixels.
  final int height;

  /// The IHDR colour type: 0 grey, 2 RGB, 3 palette, 4 grey+alpha, 6 RGBA.
  final int colorType;

  /// Whether a `tRNS` chunk makes some pixels transparent.
  final bool hasTransparencyChunk;

  /// Whether the image can be transparent, which the stores refuse for
  /// screenshots and the feature graphic.
  bool get hasAlpha => colorType == 4 || colorType == 6 || hasTransparencyChunk;

  /// The size as `WxH`.
  String get size => '${width}x$height';
}

const List<int> _pngSignature = [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
];

String _chunkType(Uint8List bytes, int offset) =>
    String.fromCharCodes(bytes.sublist(offset, offset + 4));

/// Reads the header of a PNG, or returns null when [bytes] is not a complete
/// PNG: the signature, an `IHDR` first, and a closing `IEND`.
PngInfo? readPng(Uint8List bytes) {
  // Signature + IHDR chunk (8 + 25 bytes) + a closing IEND chunk (12 bytes).
  if (bytes.length < 45) return null;
  for (var i = 0; i < _pngSignature.length; i++) {
    if (bytes[i] != _pngSignature[i]) return null;
  }
  final data = ByteData.sublistView(bytes);
  if (data.getUint32(8) != 13 || _chunkType(bytes, 12) != 'IHDR') return null;
  final width = data.getUint32(16);
  final height = data.getUint32(20);
  if (width == 0 || height == 0) return null;
  final colorType = bytes[25];
  if (_chunkType(bytes, bytes.length - 8) != 'IEND') return null;

  var hasTrns = false;
  // tRNS must come before the first IDAT, so the walk stops there.
  var offset = 33;
  while (offset + 8 <= bytes.length) {
    final length = data.getUint32(offset);
    final type = _chunkType(bytes, offset + 4);
    if (type == 'tRNS') hasTrns = true;
    if (type == 'IDAT' || type == 'IEND') break;
    offset += 12 + length;
  }
  return PngInfo(
    width: width,
    height: height,
    colorType: colorType,
    hasTransparencyChunk: hasTrns,
  );
}

/// The outcome of one check.
class StoreMetadataResult {
  /// Creates a result.
  const StoreMetadataResult({
    required this.problems,
    required this.checkedFiles,
    required this.treeFound,
  });

  /// One line per problem, each naming store, locale, field and the length
  /// against its limit.
  final List<String> problems;

  /// How many files were read.
  final int checkedFiles;

  /// Whether there was a `fastlane/metadata` or `fastlane/screenshots` folder
  /// to check; false means "no store metadata yet" (default mode only).
  final bool treeFound;

  /// Whether nothing is wrong.
  bool get passed => problems.isEmpty;
}

/// Thrown when the root cannot be used.
class StoreMetadataInputException implements Exception {
  /// Creates an input error with [message].
  const StoreMetadataInputException(this.message);

  /// What is wrong, ready to print.
  final String message;

  @override
  String toString() => message;
}

String _plural(int count, String unit) => count == 1 ? unit : '${unit}s';

class _Checker {
  _Checker(
    this.root, {
    required this.strict,
    required this.testflight,
    required this.noPlay,
    required this.playOnly,
  });

  final String root;
  final bool strict;

  /// TestFlight mode (implies [strict]): no privacy URL, review information
  /// or Google Play requirement.
  final bool testflight;

  /// No-Google-Play mode (implies [strict]): everything is strict except the
  /// Google Play texts and images; the privacy URL and review information stay
  /// required.
  final bool noPlay;

  /// Play-only mode (implies [strict]): the Google Play texts and images, and
  /// the privacy URL; nothing else of the App Store.
  final bool playOnly;
  final List<String> problems = [];
  int checked = 0;

  bool _dirExists(String rel) => Directory('$root/$rel').existsSync();

  // Names of the files (not folders, not dot files) directly in [rel].
  List<String> _fileNames(String rel) {
    final directory = Directory('$root/$rel');
    if (!directory.existsSync()) return [];
    return [
      for (final entity in directory.listSync(followLinks: false))
        if (entity is File) entity.uri.pathSegments.last,
    ].where((name) => !name.startsWith('.')).toList()..sort();
  }

  /// The text of the file at [rel] without one trailing newline, or null when
  /// it is missing or unreadable (a problem is recorded when it matters).
  String? _read(String rel, String where, {required bool required}) {
    final file = File('$root/$rel');
    if (!file.existsSync()) {
      if (required) problems.add('$where: file missing ($rel)');
      return null;
    }
    checked++;
    final bytes = file.readAsBytesSync();
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      problems.add('$where: file starts with a byte order mark ($rel)');
      return null;
    }
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      problems.add('$where: file is not UTF-8 ($rel)');
      return null;
    }
    if (text.endsWith('\r\n')) return text.substring(0, text.length - 2);
    if (text.endsWith('\n')) return text.substring(0, text.length - 1);
    return text;
  }

  void _text(
    String rel,
    String where,
    _Rule rule, {
    required bool required,
  }) {
    final text = _read(rel, where, required: required);
    if (text == null) return;
    if (text.trim().isEmpty) {
      problems.add('$where: file is empty ($rel)');
      return;
    }
    if (rule.singleLine && text.contains(RegExp('[\r\n]'))) {
      problems.add('$where: must be a single line ($rel)');
      return;
    }
    final size = rule.bytes ? utf8.encode(text).length : text.runes.length;
    if (size > rule.max || size < rule.min) {
      final unit = _plural(size, rule.bytes ? 'byte' : 'character');
      final limit = rule.min > 1 ? '${rule.min} to ${rule.max}' : '${rule.max}';
      problems.add('$where: $size $unit, limit $limit');
    }
    final detail = rule.extra?.call(text);
    if (detail != null) problems.add('$where: $detail');
  }

  void run() {
    if (playOnly) {
      appStoreLocales.forEach(_privacyUrl);
    } else {
      appStoreLocales.forEach(_appStoreText);
    }
    // TestFlight and no-Google-Play modes do not touch Google Play.
    if (!testflight && !noPlay) {
      for (final locale in playLocales) {
        _playText(locale);
        _playImages(locale);
      }
    }
    if (playOnly) return;
    appStoreLocales.forEach(_appStoreScreenshots);
    _topLevel();
  }

  // Play-only mode: the one App Store file Google Play needs as well.
  void _privacyUrl(String locale) {
    _text(
      '$metadataPath/$locale/${_privacyRule.file}',
      '$_appStore $locale ${_privacyRule.label}',
      _privacyRule,
      required: true,
    );
  }

  void _appStoreText(String locale) {
    final dir = '$metadataPath/$locale';
    if (!_dirExists(dir)) {
      if (strict) problems.add('$_appStore $locale: folder missing ($dir)');
      return;
    }
    for (final rule in _appStoreRules) {
      _text(
        '$dir/${rule.file}',
        '$_appStore $locale ${rule.label}',
        rule,
        // The privacy URL waits on Abeer's published app policy (T047), so
        // only a full release upload needs it (not TestFlight mode); if the
        // file exists it is checked.
        required:
            (strict && !(testflight && rule.file == _privacyUrlFile)) ||
            rule.file != _privacyUrlFile,
      );
    }
  }

  void _playText(String locale) {
    final dir = '$playPath/$locale';
    if (!_dirExists(dir)) {
      if (strict) problems.add('$_play $locale: folder missing ($dir)');
      return;
    }
    for (final rule in _playRules) {
      _text(
        '$dir/${rule.file}',
        '$_play $locale ${rule.label}',
        rule,
        required: true,
      );
    }
    final changelogs = _fileNames('$dir/changelogs');
    if (changelogs.isEmpty) {
      problems.add(
        '$_play $locale changelog: file missing ($dir/changelogs/default.txt)',
      );
    }
    for (final name in changelogs) {
      _text(
        '$dir/changelogs/$name',
        '$_play $locale changelog $name',
        _changelogRule,
        required: true,
      );
    }
  }

  void _topLevel() {
    for (final rule in _topLevelRules) {
      _text(
        '$metadataPath/${rule.file}',
        'App Store ${rule.label}',
        rule,
        required: strict,
      );
    }
    // TestFlight mode uploads no review information, so it is not checked.
    if (testflight) return;
    for (final rule in _reviewRules) {
      _text(
        '$metadataPath/review_information/${rule.file}',
        'App Store review information ${rule.label}',
        rule,
        required: strict,
      );
    }
  }

  /// The header of the PNG at [rel], or null with a problem recorded.
  PngInfo? _image(String rel, String where) {
    final name = rel.split('/').last;
    if (!name.toLowerCase().endsWith('.png')) {
      problems.add('$where: not a PNG file, only .png is allowed ($rel)');
      return null;
    }
    checked++;
    final info = readPng(File('$root/$rel').readAsBytesSync());
    if (info == null) {
      problems.add('$where: not a complete PNG image ($rel)');
    }
    return info;
  }

  void _noAlpha(PngInfo info, String where) {
    if (info.hasAlpha) {
      problems.add('$where: has an alpha channel, which is not allowed');
    }
  }

  void _appStoreScreenshots(String locale) {
    final dir = '$screenshotsPath/$locale';
    final where = '$_appStore $locale';
    if (!_dirExists(dir)) {
      if (strict) problems.add('$where screenshots: folder missing ($dir)');
      return;
    }
    final counts = {for (final size in appStoreScreenshotSizes) size: 0};
    for (final name in _fileNames(dir)) {
      final info = _image('$dir/$name', '$where screenshot $name');
      if (info == null) continue;
      if (counts.containsKey(info.size)) {
        counts[info.size] = counts[info.size]! + 1; // key checked just above
      } else {
        problems.add(
          '$where screenshot $name: ${info.size}, '
          'allowed ${appStoreScreenshotSizes.join(' or ')}',
        );
      }
      _noAlpha(info, '$where screenshot $name');
    }
    counts.forEach((size, count) {
      if (count > appStoreScreenshotsMax ||
          (strict &&
              count < 1 &&
              appStoreScreenshotSizesRequired.contains(size))) {
        problems.add(
          '$where screenshots $size: $count ${_plural(count, 'screenshot')}, '
          'limit 1 to $appStoreScreenshotsMax',
        );
      }
    });
  }

  void _playImages(String locale) {
    final dir = '$playPath/$locale/images';
    final where = '$_play $locale';
    if (!_dirExists('$playPath/$locale')) return;
    if (!_dirExists(dir)) {
      if (strict) problems.add('$where images: folder missing ($dir)');
      return;
    }
    final names = _fileNames(dir);
    for (final name in names) {
      final stem = name.split('.').first;
      if ((stem == 'icon' || stem == 'featureGraphic') && name != '$stem.png') {
        problems.add(
          '$where $name: not a PNG file, only .png is allowed ($dir/$name)',
        );
      }
    }
    _fixedImage(
      '$dir/icon.png',
      '$where icon.png',
      names,
      width: 512,
      height: 512,
      alphaAllowed: true,
    );
    _fixedImage(
      '$dir/featureGraphic.png',
      '$where featureGraphic.png',
      names,
      width: 1024,
      height: 500,
      alphaAllowed: false,
    );
    _phoneScreenshots('$dir/phoneScreenshots', where);
  }

  void _fixedImage(
    String rel,
    String where,
    List<String> names, {
    required int width,
    required int height,
    required bool alphaAllowed,
  }) {
    if (!names.contains(rel.split('/').last)) {
      if (strict) problems.add('$where: file missing ($rel)');
      return;
    }
    final info = _image(rel, where);
    if (info == null) return;
    if (info.width != width || info.height != height) {
      problems.add('$where: ${info.size}, required ${width}x$height');
    }
    if (!alphaAllowed) _noAlpha(info, where);
  }

  void _phoneScreenshots(String dir, String where) {
    if (!_dirExists(dir)) {
      if (strict) {
        problems.add('$where phone screenshots: folder missing ($dir)');
      }
      return;
    }
    var count = 0;
    for (final name in _fileNames(dir)) {
      final label = '$where phone screenshot $name';
      final info = _image('$dir/$name', label);
      if (name.toLowerCase().endsWith('.png')) count++;
      if (info == null) continue;
      if (info.width * 16 != info.height * 9) {
        problems.add('$label: ${info.size}, required exactly 9:16 portrait');
      }
      if ([info.width, info.height].any((side) => side < 320 || side > 3840)) {
        problems.add('$label: ${info.size}, each side must be 320 to 3840');
      }
      _noAlpha(info, label);
    }
    if (count > 8 || (strict && count < 2)) {
      problems.add(
        '$where phone screenshots: $count ${_plural(count, 'screenshot')}, '
        'limit 2 to 8',
      );
    }
  }
}

/// Checks the store listing files under [root].
///
/// With [strict] every required file must exist (release uploads); without
/// it only the files that exist are checked. [testflight] (which implies
/// [strict]) is the TestFlight release: the privacy URL, the review
/// information and everything for Google Play are left out; the App Store
/// texts and screenshots stay strict. [noPlay] (which also implies [strict])
/// leaves out only the Google Play texts and images; the privacy URL and the
/// review information stay required. [playOnly] (which also implies [strict])
/// checks only the Google Play texts and images and the privacy URL, and
/// cannot be combined with [testflight] or [noPlay]. Throws
/// [StoreMetadataInputException] when [root] does not exist or the modes
/// conflict.
StoreMetadataResult checkStoreMetadata({
  required Directory root,
  bool strict = false,
  bool testflight = false,
  bool noPlay = false,
  bool playOnly = false,
}) {
  if (playOnly && (testflight || noPlay)) {
    throw const StoreMetadataInputException(
      '--play-only cannot be combined with --testflight or --no-play: '
      'they leave Google Play out',
    );
  }
  if (!root.existsSync()) {
    throw StoreMetadataInputException('Package root not found: ${root.path}');
  }
  final rootPath = root.absolute.path.replaceAll(r'\', '/');
  final isStrict = strict || testflight || noPlay || playOnly;
  final checker = _Checker(
    rootPath,
    strict: isStrict,
    testflight: testflight,
    noPlay: noPlay,
    playOnly: playOnly,
  );
  final treeFound =
      checker._dirExists(metadataPath) || checker._dirExists(screenshotsPath);
  if (!isStrict && !treeFound) {
    return const StoreMetadataResult(
      problems: [],
      checkedFiles: 0,
      treeFound: false,
    );
  }
  checker.run();
  return StoreMetadataResult(
    problems: checker.problems,
    checkedFiles: checker.checked,
    treeFound: treeFound,
  );
}

/// Runs the tool for [args] and returns the exit code.
///
/// Output goes to [out] and [err] (stdout and stderr by default) so tests
/// can read it.
int run(List<String> args, {StringSink? out, StringSink? err}) {
  final stdoutSink = out ?? stdout;
  final stderrSink = err ?? stderr;
  var strict = false;
  var testflight = false;
  var noPlay = false;
  var playOnly = false;
  final positional = <String>[];
  for (final arg in args) {
    if (arg == '--strict') {
      strict = true;
    } else if (arg == '--testflight') {
      testflight = true;
    } else if (arg == '--no-play') {
      noPlay = true;
    } else if (arg == '--play-only') {
      playOnly = true;
    } else if (arg.startsWith('-')) {
      stderrSink.writeln('Unknown option: $arg');
      return exitInputError;
    } else {
      positional.add(arg);
    }
  }
  if (positional.length > 1) {
    stderrSink.writeln(
      'Usage: dart run tool/check_store_metadata.dart [--strict] '
      '[--testflight] [--no-play] [--play-only] [package-root]',
    );
    return exitInputError;
  }
  final root = Directory(positional.isEmpty ? '.' : positional.single);

  final StoreMetadataResult result;
  try {
    result = checkStoreMetadata(
      root: root,
      strict: strict,
      testflight: testflight,
      noPlay: noPlay,
      playOnly: playOnly,
    );
  } on StoreMetadataInputException catch (e) {
    stderrSink.writeln(e.message);
    return exitInputError;
  }

  final isStrict = strict || testflight || noPlay || playOnly;
  if (!result.treeFound && !isStrict) {
    stdoutSink.writeln(
      'Store metadata: no store metadata yet, nothing to check',
    );
    return exitPassed;
  }
  result.problems.forEach(stdoutSink.writeln);
  final mode = testflight
      ? ' (strict, TestFlight)'
      : noPlay
      ? ' (strict, no Google Play)'
      : playOnly
      ? ' (strict, Google Play only)'
      : strict
      ? ' (strict)'
      : '';
  if (result.passed) {
    stdoutSink.writeln(
      'Store metadata$mode: ${result.checkedFiles} files checked, '
      'no problems',
    );
    return exitPassed;
  }
  stdoutSink.writeln(
    'Store metadata$mode failed: ${result.problems.length} '
    '${_plural(result.problems.length, 'problem')} in '
    '${result.checkedFiles} files checked',
  );
  return exitProblems;
}

// Sets exitCode instead of calling exit() so buffered output is flushed.
void main(List<String> args) {
  exitCode = run(args);
}
