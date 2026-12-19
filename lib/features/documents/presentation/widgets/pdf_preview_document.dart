import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:pdfx/pdfx.dart';

/// Opens a PDF from a file path; `PdfDocument.openFile` in the app.
typedef PdfOpenFile = Future<PdfDocument> Function(String path);

/// Opens a PDF from its bytes; `PdfDocument.openData` in the app.
typedef PdfOpenData = Future<PdfDocument> Function(Uint8List bytes);

Future<PdfDocument> _openFile(String path) => PdfDocument.openFile(path);

Future<PdfDocument> _openData(Uint8List bytes) => PdfDocument.openData(bytes);

int _copies = 0;

/// A PDF opened for the preview, and the one temporary file it may need
/// (spec 007 FR-022, research R9).
///
/// pdfx 2.11.0 on **Android** can only render a file: its `openData` writes
/// the bytes to `<cacheDir>/<random>.pdf` (`Messages.kt`,
/// `openDataDocument`) and nothing deletes that file, not even
/// `PdfDocument.close()`. So on Android the bytes go to a file this class
/// owns, in its own folder, and `PdfDocument.openFile` reads that: [close]
/// deletes it. On iOS `openData` keeps the bytes in memory
/// (`CGDataProvider`), so there is no file at all. The page-by-page
/// renderer of `PdfViewPinch` draws to textures and writes none either.
///
/// If the copy can't be written, [open] fails and the preview shows D.18:
/// falling back to pdfx's `openData` would leave its undeletable copy of the
/// document on the phone (FR-022).
///
/// Nothing here logs, and the path is never shown.
class PdfPreviewDocument {
  PdfPreviewDocument._(this.document, this._copy);

  /// The opened document, for the viewer.
  final PdfDocument document;

  final File? _copy;
  bool _closed = false;

  /// Opens [bytes].
  ///
  /// [useCopy] says whether to go through a temporary file; it defaults to
  /// Android, the only platform that needs one. [folder], [openFile] and
  /// [openData] are the seams for tests: by default the folder is
  /// `document_preview` under the system's temporary directory (the app's
  /// private cache on Android), and the openers are pdfx's.
  ///
  /// The folder is emptied first, which removes a copy that a killed app
  /// left behind; only one preview is open at a time.
  static Future<PdfPreviewDocument> open(
    Uint8List bytes, {
    bool? useCopy,
    Directory? folder,
    PdfOpenFile openFile = _openFile,
    PdfOpenData openData = _openData,
  }) async {
    if (!(useCopy ?? Platform.isAndroid)) {
      return PdfPreviewDocument._(await openData(bytes), null);
    }
    final copy = await _writeCopy(
      bytes,
      folder ?? Directory('${Directory.systemTemp.path}/document_preview'),
    );
    // Not pdfx's openData: its copy would outlive the preview (FR-022).
    if (copy == null) throw const FileSystemException('preview copy');
    try {
      return PdfPreviewDocument._(await openFile(copy.path), copy);
    } on Object {
      await _delete(copy);
      rethrow;
    }
  }

  /// Closes the document and deletes the copy. Safe to call twice, and it
  /// never throws: a document that is already closed, or a file that is
  /// already gone, is what it wants.
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      if (!document.isClosed) await document.close();
    } on Object {
      // The renderer is gone already; the copy still has to go.
    }
    final copy = _copy;
    if (copy != null) await _delete(copy);
  }

  static Future<File?> _writeCopy(Uint8List bytes, Directory folder) async {
    try {
      if (folder.existsSync()) await folder.delete(recursive: true);
      await folder.create(recursive: true);
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final copy = File('${folder.path}/preview_${stamp}_${_copies++}.pdf');
      await copy.writeAsBytes(bytes, flush: true);
      return copy;
    } on FileSystemException {
      // A half-written copy must not stay behind.
      try {
        if (folder.existsSync()) folder.deleteSync(recursive: true);
      } on FileSystemException {
        // Emptied on the next open.
      }
      return null;
    }
  }

  static Future<void> _delete(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } on FileSystemException {
      // Nothing more can be done; the folder is emptied on the next open.
    }
  }
}
