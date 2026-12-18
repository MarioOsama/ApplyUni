import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../test_driver/png_alpha.dart';

// Builds an RGBA PNG whose rows use all five filter types, so the unfilter
// code is exercised, then checks the stripped copy pixel by pixel.
void main() {
  const width = 7;
  const height = 10;

  int sample(int x, int y, int channel) =>
      (x * 31 + y * 17 + channel * 59) & 0xFF;

  Uint8List rgbaPng() {
    const stride = width * 4;
    final raw = BytesBuilder();
    var previous = Uint8List(stride);
    for (var y = 0; y < height; y++) {
      final row = Uint8List(stride);
      for (var x = 0; x < width; x++) {
        for (var c = 0; c < 4; c++) {
          row[x * 4 + c] = sample(x, y, c);
        }
      }
      final filter = y % 5;
      raw.addByte(filter);
      for (var i = 0; i < stride; i++) {
        final left = i >= 4 ? row[i - 4] : 0;
        final up = previous[i];
        final upLeft = i >= 4 ? previous[i - 4] : 0;
        final predictor = switch (filter) {
          0 => 0,
          1 => left,
          2 => up,
          3 => (left + up) >> 1,
          _ => _paeth(left, up, upLeft),
        };
        raw.addByte((row[i] - predictor) & 0xFF);
      }
      previous = row;
    }
    final out = BytesBuilder()..add([137, 80, 78, 71, 13, 10, 26, 10]);
    final header = ByteData(13)
      ..setUint32(0, width)
      ..setUint32(4, height)
      ..setUint8(8, 8)
      ..setUint8(9, 6);
    _chunk(out, 'IHDR', header.buffer.asUint8List());
    _chunk(out, 'IDAT', Uint8List.fromList(zlib.encode(raw.takeBytes())));
    _chunk(out, 'IEND', Uint8List(0));
    return out.takeBytes();
  }

  test('strips the alpha channel and keeps every colour value', () {
    final stripped = stripPngAlpha(rgbaPng());

    final header = ByteData.sublistView(stripped, 16, 29);
    expect(header.getUint32(0), width);
    expect(header.getUint32(4), height);
    expect(header.getUint8(9), 2, reason: 'colour type RGB');

    final idat = _firstIdat(stripped);
    final raw = zlib.decode(idat);
    const stride = width * 3;
    expect(raw.length, (stride + 1) * height);
    for (var y = 0; y < height; y++) {
      expect(raw[y * (stride + 1)], 0);
      for (var x = 0; x < width; x++) {
        for (var c = 0; c < 3; c++) {
          expect(raw[y * (stride + 1) + 1 + x * 3 + c], sample(x, y, c));
        }
      }
    }
  });

  test('leaves an RGB PNG alone and refuses a file that is not a PNG', () {
    final once = stripPngAlpha(rgbaPng());
    expect(stripPngAlpha(once), once);
    expect(() => stripPngAlpha([1, 2, 3]), throwsFormatException);
  });
}

int _paeth(int a, int b, int c) {
  final p = a + b - c;
  final pa = (p - a).abs();
  final pb = (p - b).abs();
  final pc = (p - c).abs();
  if (pa <= pb && pa <= pc) return a;
  return pb <= pc ? b : c;
}

void _chunk(BytesBuilder out, String type, Uint8List body) {
  final typeBytes = Uint8List.fromList(type.codeUnits);
  out
    ..add((ByteData(4)..setUint32(0, body.length)).buffer.asUint8List())
    ..add(typeBytes)
    ..add(body)
    // The reader does not check the CRC.
    ..add(Uint8List(4));
}

Uint8List _firstIdat(Uint8List png) {
  var offset = 8;
  final view = ByteData.sublistView(png);
  while (offset + 12 <= png.length) {
    final length = view.getUint32(offset);
    final type = String.fromCharCodes(png, offset + 4, offset + 8);
    if (type == 'IDAT') {
      return Uint8List.sublistView(png, offset + 8, offset + 8 + length);
    }
    offset += 12 + length;
  }
  throw StateError('No IDAT');
}
