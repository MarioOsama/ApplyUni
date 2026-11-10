import 'dart:io';
import 'dart:typed_data';

import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:flutter_test/flutter_test.dart';

/// The codepoints the font's `cmap` maps to a glyph, read from its format 4
/// subtables (the Basic Multilingual Plane, where Lucide's private-use
/// codepoints live).
Set<int> _mappedCodepoints(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final tableCount = data.getUint16(4);
  int? cmap;
  for (var i = 0; i < tableCount; i++) {
    final record = 12 + 16 * i;
    final tag = String.fromCharCodes(bytes.sublist(record, record + 4));
    if (tag == 'cmap') cmap = data.getUint32(record + 8);
  }
  if (cmap == null) throw StateError('the font has no cmap table');
  final mapped = <int>{};
  final subtables = data.getUint16(cmap + 2);
  for (var i = 0; i < subtables; i++) {
    final start = cmap + data.getUint32(cmap + 4 + 8 * i + 4);
    if (data.getUint16(start) != 4) continue;
    final segments = data.getUint16(start + 6) ~/ 2;
    final ends = start + 14;
    final starts = ends + 2 * segments + 2;
    final deltas = starts + 2 * segments;
    final offsets = deltas + 2 * segments;
    for (var s = 0; s < segments; s++) {
      final first = data.getUint16(starts + 2 * s);
      final last = data.getUint16(ends + 2 * s);
      final delta = data.getInt16(deltas + 2 * s);
      final rangeOffset = data.getUint16(offsets + 2 * s);
      for (var code = first; code <= last && code != 0xFFFF; code++) {
        var glyph = 0;
        if (rangeOffset == 0) {
          glyph = (code + delta) & 0xFFFF;
        } else {
          final at = offsets + 2 * s + rangeOffset + 2 * (code - first);
          final raw = data.getUint16(at);
          if (raw != 0) glyph = (raw + delta) & 0xFFFF;
        }
        if (glyph != 0) mapped.add(code);
      }
    }
  }
  return mapped;
}

void main() {
  // An icon whose codepoint the font lacks renders as nothing on a device,
  // while every other AppIcons test still passes.
  test('every AppIcons codepoint has a glyph in the bundled Lucide font', () {
    final mapped = _mappedCodepoints(
      File('assets/fonts/lucide/lucide.ttf').readAsBytesSync(),
    );
    expect(mapped, isNotEmpty);
    for (final (index, icon) in AppIcons.all.indexed) {
      expect(mapped, contains(icon.codePoint), reason: AppIcons.names[index]);
    }
  });

  test('a codepoint outside the font is caught', () {
    final mapped = _mappedCodepoints(
      File('assets/fonts/lucide/lucide.ttf').readAsBytesSync(),
    );
    expect(mapped, isNot(contains(0xF8FF)));
  });
}
