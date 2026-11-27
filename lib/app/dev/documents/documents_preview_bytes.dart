import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Sample document bytes made in code for the My documents previews (spec
/// 007, T066): a small PNG and a two-page PDF, so no binary asset and no
/// real document is ever in the repo.
///
/// PROVISIONAL(R9): the app has no download yet; the preview's bytes come
/// from the stub, never the network.
abstract final class DocumentsPreviewBytes {
  /// A 320 x 200 PNG: a blue gradient with a white "photo" box and text
  /// lines, drawn pixel by pixel and written as a valid PNG file.
  static Uint8List png() => _png ??= _buildPng();

  /// A two-page PDF, each page saying which it is, as a valid file with its
  /// offsets worked out here.
  static Uint8List pdf() => _pdf ??= _buildPdf();

  static Uint8List? _png;
  static Uint8List? _pdf;

  static const int _width = 320;
  static const int _height = 200;

  static Uint8List _buildPng() {
    final raw = BytesBuilder();
    for (var y = 0; y < _height; y++) {
      // Filter type 0: each row is stored as it is.
      raw.addByte(0);
      for (var x = 0; x < _width; x++) {
        raw.add(_pixel(x, y));
      }
    }
    final header = ByteData(13)
      ..setUint32(0, _width)
      ..setUint32(4, _height)
      // 8 bits per channel, colour type 2 (RGB), no interlace.
      ..setUint8(8, 8)
      ..setUint8(9, 2);
    final out = BytesBuilder()
      ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
      ..add(_chunk('IHDR', header.buffer.asUint8List()))
      ..add(_chunk('IDAT', ZLibEncoder().convert(raw.toBytes())))
      ..add(_chunk('IEND', const []));
    return out.toBytes();
  }

  // The RGB of the pixel at ([x], [y]).
  static List<int> _pixel(int x, int y) {
    final inPhoto = x >= 24 && x < 112 && y >= 40 && y < 140;
    final inLine =
        x >= 136 && x < 296 && y >= 48 && y < 140 && (y - 48) % 24 < 8;
    if (inPhoto) return const [235, 238, 245];
    if (inLine) return const [255, 255, 255];
    final shade = 60 + y * 90 ~/ _height;
    return [20, shade, 140 + x * 80 ~/ _width];
  }

  static Uint8List _chunk(String type, List<int> data) {
    final body = BytesBuilder()
      ..add(ascii.encode(type))
      ..add(data);
    final bytes = body.toBytes();
    // Length, then type and data, then the checksum of type and data.
    final out = ByteData(4 + bytes.length + 4)..setUint32(0, data.length);
    out.buffer.asUint8List().setRange(4, 4 + bytes.length, bytes);
    out.setUint32(4 + bytes.length, _crc32(bytes));
    return out.buffer.asUint8List();
  }

  static final List<int> _crcTable = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = c & 1 == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
    }
    return c;
  });

  static int _crc32(List<int> bytes) {
    var c = 0xFFFFFFFF;
    for (final byte in bytes) {
      c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
    }
    return c ^ 0xFFFFFFFF;
  }

  static Uint8List _buildPdf() {
    String page(int content) =>
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Contents $content 0 R '
        '/Resources << /Font << /F1 5 0 R >> >> >>';
    String stream(String text) =>
        '<< /Length ${text.length} >>\nstream\n$text\nendstream';
    String content(int number) =>
        'BT /F1 32 Tf 72 700 Td (SAMPLE PAGE $number OF 2) Tj ET\n'
        '72 420 300 200 re S';

    final objects = <String>[
      '<< /Type /Catalog /Pages 2 0 R >>',
      '<< /Type /Pages /Kids [3 0 R 4 0 R] /Count 2 >>',
      page(6),
      page(7),
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
      stream(content(1)),
      stream(content(2)),
    ];
    // Every character is ASCII, so a string's length is its byte length.
    final out = StringBuffer('%PDF-1.4\n');
    final offsets = <int>[];
    for (var i = 0; i < objects.length; i++) {
      offsets.add(out.length);
      out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
    }
    final xref = out.length;
    out
      ..write('xref\n0 ${objects.length + 1}\n')
      ..write('0000000000 65535 f \n');
    for (final offset in offsets) {
      out.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
    }
    out.write(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xref\n%%EOF\n',
    );
    return Uint8List.fromList(ascii.encode(out.toString()));
  }
}
