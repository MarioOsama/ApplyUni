// The PDF opener of the preview and its temporary copy (spec 007 FR-022,
// research R9, T057). pdfx's renderer is replaced by fakes: only the file
// handling is under test.
import 'dart:io';
import 'dart:typed_data';

import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_preview_document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfx/pdfx.dart';

class _FakeDocument extends PdfDocument {
  _FakeDocument({this.closeThrows = false})
    : super(sourceName: 'fake', id: 'fake', pagesCount: 2);

  final bool closeThrows;
  int closes = 0;

  @override
  Future<void> close() async {
    closes++;
    isClosed = true;
    if (closeThrows) throw PdfDocumentAlreadyClosedException();
  }

  @override
  Future<PdfPage> getPage(int pageNumber, {bool autoCloseAndroid = false}) =>
      throw UnimplementedError();

  @override
  // pdfx's PdfDocument declares both as abstract, so a fake has to.
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) => other is _FakeDocument;

  @override
  // ignore: avoid_equals_and_hash_code_on_mutable_classes, same reason.
  int get hashCode => 0;
}

void main() {
  late Directory root;
  late Directory folder;
  final bytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 1, 2, 3]);

  setUp(() {
    root = Directory.systemTemp.createTempSync('preview_test_');
    folder = Directory('${root.path}/document_preview');
  });

  tearDown(() => root.deleteSync(recursive: true));

  List<FileSystemEntity> left() =>
      folder.existsSync() ? folder.listSync() : <FileSystemEntity>[];

  test('with a copy, the file holds the bytes while open and is deleted by '
      'close, after the document', () async {
    final document = _FakeDocument();
    String? path;
    Uint8List? seen;
    final opened = await PdfPreviewDocument.open(
      bytes,
      useCopy: true,
      folder: folder,
      openFile: (given) async {
        path = given;
        seen = File(given).readAsBytesSync();
        return document;
      },
    );

    expect(path, startsWith(folder.path));
    expect(seen, bytes);
    expect(left(), hasLength(1));
    expect(opened.document, same(document));

    await opened.close();
    expect(document.closes, 1);
    expect(left(), isEmpty);
  });

  test('a copy is deleted when the file fails to open, and the error '
      'goes on', () async {
    await expectLater(
      PdfPreviewDocument.open(
        bytes,
        useCopy: true,
        folder: folder,
        openFile: (_) async => throw StateError('damaged'),
      ),
      throwsStateError,
    );
    expect(left(), isEmpty);
  });

  test('a copy a killed app left behind is removed by the next open', () async {
    folder.createSync(recursive: true);
    File('${folder.path}/stale.pdf').writeAsBytesSync([9, 9]);

    final opened = await PdfPreviewDocument.open(
      bytes,
      useCopy: true,
      folder: folder,
      openFile: (_) async => _FakeDocument(),
    );

    expect(File('${folder.path}/stale.pdf').existsSync(), isFalse);
    expect(left(), hasLength(1));
    await opened.close();
    expect(left(), isEmpty);
  });

  test(
    'without a copy, the bytes go to openData and no file is made',
    () async {
      Uint8List? given;
      final opened = await PdfPreviewDocument.open(
        bytes,
        useCopy: false,
        folder: folder,
        openData: (data) async {
          given = data;
          return _FakeDocument();
        },
        openFile: (_) async => throw StateError('no file expected'),
      );

      expect(given, bytes);
      expect(folder.existsSync(), isFalse);
      await opened.close();
    },
  );

  test('a folder that can not be written fails the open, and never falls '
      "back to pdfx's openData, whose copy would stay (FR-022)", () async {
    // A file where the folder's parent should be.
    final blocker = File('${root.path}/blocker')..writeAsStringSync('x');
    var usedData = false;

    await expectLater(
      PdfPreviewDocument.open(
        bytes,
        useCopy: true,
        folder: Directory('${blocker.path}/document_preview'),
        openData: (_) async {
          usedData = true;
          return _FakeDocument();
        },
        openFile: (_) async => throw StateError('no file expected'),
      ),
      throwsA(isA<FileSystemException>()),
    );

    expect(usedData, isFalse);
  });

  test('close is safe twice, and deletes the copy even when the document '
      'is already closed', () async {
    final document = _FakeDocument(closeThrows: true);
    final opened = await PdfPreviewDocument.open(
      bytes,
      useCopy: true,
      folder: folder,
      openFile: (_) async => document,
    );

    await opened.close();
    await opened.close();

    expect(document.closes, 1);
    expect(left(), isEmpty);
  });

  test('a document that is already closed is not closed again', () async {
    final document = _FakeDocument();
    final opened = await PdfPreviewDocument.open(
      bytes,
      useCopy: false,
      openData: (_) async => document,
    );
    await document.close();

    await opened.close();

    expect(document.closes, 1);
  });
}
