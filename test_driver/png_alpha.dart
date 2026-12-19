import 'dart:io';
import 'dart:typed_data';

/// Removes the alpha channel of an 8-bit RGBA PNG, losslessly.
///
/// The App Store refuses screenshots with an alpha channel. A PNG that is
/// already RGB (colour type 2) is returned as it is. Anything else (palette,
/// 16-bit, interlaced) is refused with a [FormatException], because the
/// simulator never writes those.
///
/// Only the chunks the picture needs are kept (header, colour profile and
/// gamma hints, pixel density, data, end); `tRNS` goes, as it has another
/// meaning without alpha.
Uint8List stripPngAlpha(List<int> png) {
  final data = Uint8List.fromList(png);
  final view = ByteData.sublistView(data);
  const signature = [137, 80, 78, 71, 13, 10, 26, 10];
  if (data.length < 8 || !_startsWith(data, signature)) {
    throw const FormatException('Not a PNG');
  }

  var offset = 8;
  int? width;
  int? height;
  int? colorType;
  final idat = BytesBuilder(copy: false);
  final kept = <_Chunk>[];
  while (offset + 12 <= data.length) {
    final length = view.getUint32(offset);
    final type = String.fromCharCodes(data, offset + 4, offset + 8);
    final body = Uint8List.sublistView(data, offset + 8, offset + 8 + length);
    offset += 12 + length;
    switch (type) {
      case 'IHDR':
        width = ByteData.sublistView(body).getUint32(0);
        height = ByteData.sublistView(body).getUint32(4);
        colorType = body[9];
        if (body[8] != 8 || body[12] != 0) {
          throw const FormatException('Only 8-bit, non-interlaced PNGs');
        }
      case 'IDAT':
        idat.add(body);
      case 'IEND' || 'tRNS':
        break;
      case 'iCCP' || 'sRGB' || 'gAMA' || 'cHRM' || 'pHYs':
        kept.add(_Chunk(type, body));
    }
  }
  if (width == null || height == null || colorType == null) {
    throw const FormatException('PNG without a header');
  }
  if (colorType == 2) return data;
  if (colorType != 6) {
    throw FormatException('Unsupported PNG colour type $colorType');
  }

  final raw = Uint8List.fromList(zlib.decode(idat.takeBytes()));
  final rgb = _rgbRows(raw, width, height);
  final out = BytesBuilder(copy: false)..add(signature);
  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  _write(out, 'IHDR', header.buffer.asUint8List());
  for (final chunk in kept) {
    _write(out, chunk.type, chunk.body);
  }
  _write(out, 'IDAT', Uint8List.fromList(zlib.encode(rgb)));
  _write(out, 'IEND', Uint8List(0));
  return out.takeBytes();
}

// Undoes the PNG row filters of an RGBA image and returns RGB rows, each
// with filter type 0 in front.
Uint8List _rgbRows(Uint8List raw, int width, int height) {
  const inPixel = 4;
  final inStride = width * inPixel;
  if (raw.length != (inStride + 1) * height) {
    throw const FormatException('Unexpected PNG data length');
  }
  final outStride = width * 3;
  final out = Uint8List((outStride + 1) * height);
  var previous = Uint8List(inStride);
  var current = Uint8List(inStride);
  for (var y = 0; y < height; y++) {
    final start = y * (inStride + 1);
    final filter = raw[start];
    for (var x = 0; x < inStride; x++) {
      final value = raw[start + 1 + x];
      final left = x >= inPixel ? current[x - inPixel] : 0;
      final up = previous[x];
      final upLeft = x >= inPixel ? previous[x - inPixel] : 0;
      current[x] =
          (value +
              switch (filter) {
                0 => 0,
                1 => left,
                2 => up,
                3 => (left + up) >> 1,
                4 => _paeth(left, up, upLeft),
                _ => throw FormatException('Unknown PNG filter $filter'),
              }) &
          0xFF;
    }
    var write = y * (outStride + 1);
    out[write++] = 0;
    for (var x = 0; x < width; x++) {
      out[write++] = current[x * inPixel];
      out[write++] = current[x * inPixel + 1];
      out[write++] = current[x * inPixel + 2];
    }
    final swap = previous;
    previous = current;
    current = swap;
  }
  return out;
}

int _paeth(int a, int b, int c) {
  final p = a + b - c;
  final pa = (p - a).abs();
  final pb = (p - b).abs();
  final pc = (p - c).abs();
  if (pa <= pb && pa <= pc) return a;
  return pb <= pc ? b : c;
}

bool _startsWith(List<int> data, List<int> prefix) {
  for (var i = 0; i < prefix.length; i++) {
    if (data[i] != prefix[i]) return false;
  }
  return true;
}

class _Chunk {
  const _Chunk(this.type, this.body);

  final String type;
  final Uint8List body;
}

void _write(BytesBuilder out, String type, Uint8List body) {
  final typeBytes = Uint8List.fromList(type.codeUnits);
  final length = ByteData(4)..setUint32(0, body.length);
  final crc = ByteData(4)..setUint32(0, _crc32(typeBytes, body));
  out
    ..add(length.buffer.asUint8List())
    ..add(typeBytes)
    ..add(body)
    ..add(crc.buffer.asUint8List());
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(Uint8List type, Uint8List body) {
  var c = 0xFFFFFFFF;
  for (final byte in type) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
  }
  for (final byte in body) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}
