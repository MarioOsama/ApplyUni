import 'dart:convert';
import 'dart:typed_data';

/// Small in-memory specimen files for the download tests (spec 007, T074).
///
/// Only what the app reads is real: the first bytes, which decide the kind.
/// They are never written to disk and never committed as files.

/// A tiny PDF: the `%PDF-` header, a body line and the end marker.
Uint8List specimenPdf() => Uint8List.fromList(
  ascii.encode(
    '%PDF-1.4\n% specimen\n1 0 obj\n<< /Type /Catalog >>\nendobj\n'
    'trailer\n<< /Root 1 0 R >>\n%%EOF\n',
  ),
);

/// A tiny PNG: the 8-byte signature and an `IHDR` chunk head.
Uint8List specimenPng() => Uint8List.fromList(const [
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, //
  0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
]);

/// A tiny JPG: the start-of-image marker, a JFIF `APP0` head and the end
/// marker.
Uint8List specimenJpg() => Uint8List.fromList(const [
  0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, //
  0x49, 0x46, 0x00, 0x01, 0xff, 0xd9,
]);
