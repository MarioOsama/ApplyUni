import 'dart:typed_data';

import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';

/// What a file's first bytes say it is (spec 007, R6).
///
/// The name and the picker's filter are never trusted: a PDF named `.jpg` is
/// a PDF, and a text file named `.pdf` is [unsupported].
enum DetectedKind {
  /// Starts with `%PDF-`.
  pdf,

  /// Starts with `FF D8 FF`.
  jpg,

  /// Starts with the 8-byte PNG signature.
  png,

  /// An image the phone can turn into a JPG: HEIC/HEIF or WebP.
  convertible,

  /// No bytes at all.
  empty,

  /// Anything else.
  unsupported,
}

/// How many leading bytes [detectKind] needs to see every signature and the
/// compatible brands of a typical HEIC `ftyp` box.
const fileHeadBytes = 64;

/// The most a PDF may weigh: 15 MiB, the server's "15 MB". A PDF of exactly
/// this size is accepted; see [isPdfWithinLimit].
const int pdfLimitBytes = 15 * 1024 * 1024;

/// The size an image must stay under before it is sent: 5 MiB. Unlike the PDF
/// limit it is exclusive: an image of exactly this size is too big; see
/// [isImageWithinLimit].
const int imageLimitBytes = 5 * 1024 * 1024;

/// Whether a PDF of [bytes] bytes may be sent (at most [pdfLimitBytes]).
bool isPdfWithinLimit(int bytes) => bytes <= pdfLimitBytes;

/// Whether an image of [bytes] bytes is small enough to send (strictly under
/// [imageLimitBytes]).
bool isImageWithinLimit(int bytes) => bytes < imageLimitBytes;

const _pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

/// ISO-BMFF brands of HEIC/HEIF photos (iPhone and Android galleries).
const _heifBrands = {
  'heic',
  'heix',
  'heim',
  'heis',
  'hevc',
  'hevx',
  'mif1',
  'msf1',
};

/// The kind of file whose first bytes are [head] (read at least
/// [fileHeadBytes] of them when the file is that long).
DetectedKind detectKind(Uint8List head) {
  if (head.isEmpty) return DetectedKind.empty;
  if (_startsWith(head, 0, '%PDF-'.codeUnits)) return DetectedKind.pdf;
  if (_startsWith(head, 0, const [0xFF, 0xD8, 0xFF])) return DetectedKind.jpg;
  if (_startsWith(head, 0, _pngSignature)) return DetectedKind.png;
  if (_startsWith(head, 0, 'RIFF'.codeUnits) &&
      _startsWith(head, 8, 'WEBP'.codeUnits)) {
    return DetectedKind.convertible;
  }
  if (_isHeif(head)) return DetectedKind.convertible;
  return DetectedKind.unsupported;
}

/// A HEIC/HEIF `ftyp` box: size (4 bytes), `ftyp`, the major brand, a minor
/// version, then compatible brands up to the box size. A file counts when its
/// major brand or any compatible brand is a HEIF one.
bool _isHeif(Uint8List head) {
  if (head.length < 12 || !_startsWith(head, 4, 'ftyp'.codeUnits)) {
    return false;
  }
  if (_heifBrands.contains(_brandAt(head, 8))) return true;
  final size = ByteData.sublistView(head).getUint32(0);
  final end = size < head.length ? size : head.length;
  // Compatible brands start after the 4-byte minor version, at offset 16.
  for (var offset = 16; offset + 4 <= end; offset += 4) {
    if (_heifBrands.contains(_brandAt(head, offset))) return true;
  }
  return false;
}

String _brandAt(Uint8List bytes, int offset) =>
    String.fromCharCodes(bytes.sublist(offset, offset + 4));

bool _startsWith(Uint8List bytes, int offset, List<int> pattern) {
  if (bytes.length < offset + pattern.length) return false;
  for (var i = 0; i < pattern.length; i++) {
    if (bytes[offset + i] != pattern[i]) return false;
  }
  return true;
}

/// The name of a photo from the camera or the photo library:
/// `passport-2026-11-25.jpg`.
///
/// Both sources get it because the system pickers hand over generated names
/// (a media id, not the photo's own), so the student's own name can't be kept
/// (FR-015a). English whatever the app language, with Latin digits (built by
/// hand, not with `intl`, so the locale can't change them) from the device's
/// [today]. [extension] follows what is sent: `png` for a PNG sent as it is,
/// `jpg` for everything else. While the name equals one of the [taken] ones
/// (every listed document's and every running upload's, compared ignoring
/// case) a counter is added: `-2`, `-3`, … so two photos of one day never
/// share a name.
String photoName(
  DocumentType type,
  DateTime today,
  Iterable<String> taken, {
  String extension = 'jpg',
}) {
  final base =
      '${type.name}-${_four(today.year)}-${_two(today.month)}'
      '-${_two(today.day)}';
  final lowered = {for (final name in taken) name.toLowerCase()};
  var candidate = '$base.$extension';
  for (var counter = 2; lowered.contains(candidate.toLowerCase()); counter++) {
    candidate = '$base-$counter.$extension';
  }
  return candidate;
}

String _two(int n) => n.toString().padLeft(2, '0');

String _four(int n) => n.toString().padLeft(4, '0');

/// The name of [original] once its image became a JPG: the base name with
/// `.jpg` (`scan.heic` becomes `scan.jpg`, `photo` becomes `photo.jpg`).
///
/// Only the last extension is replaced, and a leading dot is not one
/// (`.hidden` becomes `.hidden.jpg`). A blank name becomes `image.jpg`.
String convertedName(String original) {
  final name = original.trim();
  if (name.isEmpty) return 'image.jpg';
  final dot = name.lastIndexOf('.');
  final base = dot > 0 ? name.substring(0, dot) : name;
  return '$base.jpg';
}
