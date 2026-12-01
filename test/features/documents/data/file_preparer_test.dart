import 'dart:io';

import 'package:apply_uni_app/features/documents/data/file_inspector.dart';
import 'package:apply_uni_app/features/documents/data/file_preparer.dart';
import 'package:apply_uni_app/features/documents/data/file_preparer_seams.dart';
import 'package:apply_uni_app/features/documents/data/image_scale.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const int _mib = 1024 * 1024;

/// A [_FakeCompressor.results] entry that makes the call throw.
const int _throws = -1;

class _FakeImages implements DocumentImageSource {
  SourceFile? photo;
  Exception? error;
  final List<String> calls = <String>[];

  @override
  Future<SourceFile?> takePhoto() async {
    calls.add('camera');
    if (error != null) throw error!;
    return photo;
  }

  @override
  Future<SourceFile?> pickPhoto() async {
    calls.add('photos');
    if (error != null) throw error!;
    return photo;
  }
}

class _FakeFiles implements DocumentFileSource {
  SourceFile? file;
  Exception? error;
  Exception? clearError;
  int cleared = 0;
  int picked = 0;

  @override
  Future<SourceFile?> pickFile() async {
    picked++;
    if (error != null) throw error!;
    return file;
  }

  @override
  Future<void> clearCache() async {
    cleared++;
    if (clearError != null) throw clearError!;
  }
}

class _Call {
  _Call(this.path, this.minSide, this.quality);
  final String path;
  final int minSide;
  final int quality;
}

class _FakeCompressor implements ImageCompressor {
  /// The size every readable image has; null makes [sizeOf] fail.
  ImageSize? size = const ImageSize(4000, 3000);

  /// Paths [sizeOf] can't describe (a HEIC); others get [size].
  bool Function(String path) unreadable = (_) => false;

  /// Output length per [toJpeg] call, in order; null makes a call return
  /// null and [_throws] makes it throw.
  final List<int?> results = <int?>[];
  final List<_Call> calls = <_Call>[];
  final List<String> sizeReads = <String>[];

  @override
  Future<ImageSize?> sizeOf(String path) async {
    sizeReads.add(path);
    return unreadable(path) ? null : size;
  }

  @override
  Future<Uint8List?> toJpeg(
    String path, {
    required int minSide,
    required int quality,
  }) async {
    calls.add(_Call(path, minSide, quality));
    final next = results.removeAt(0);
    if (next == null) return null;
    if (next == _throws) throw StateError('engine failed');
    return Uint8List(next)..setRange(0, 3, [0xFF, 0xD8, 0xFF]);
  }
}

void main() {
  late Directory dir;
  late _FakeImages images;
  late _FakeFiles files;
  late _FakeCompressor compressor;
  late FilePreparer preparer;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('file_preparer_test');
    images = _FakeImages();
    files = _FakeFiles();
    compressor = _FakeCompressor();
    preparer = FilePreparer(
      images: images,
      files: files,
      compressor: compressor,
      now: () => DateTime(2026, 11, 25),
    );
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Uint8List jpg(int length) =>
      Uint8List(length)..setRange(0, 3, [0xFF, 0xD8, 0xFF]);

  Uint8List png(int length) =>
      Uint8List(length)
        ..setRange(0, 8, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);

  Uint8List pdf(int length) =>
      Uint8List(length)..setRange(0, 5, '%PDF-'.codeUnits);

  Uint8List heic() {
    final bytes = Uint8List(64)
      ..setRange(0, 4, [0, 0, 0, 16])
      ..setRange(4, 8, 'ftyp'.codeUnits)
      ..setRange(8, 12, 'heic'.codeUnits);
    return bytes;
  }

  Uint8List webp() => Uint8List(64)
    ..setRange(0, 4, 'RIFF'.codeUnits)
    ..setRange(8, 12, 'WEBP'.codeUnits);

  SourceFile write(String name, Uint8List bytes) {
    final file = File('${dir.path}/$name')..writeAsBytesSync(bytes);
    return SourceFile(path: file.path, name: name);
  }

  Future<PickResult> pickFile(
    String name,
    Uint8List bytes, {
    PickSource source = PickSource.files,
    Set<String> takenNames = const {},
    DocumentType type = DocumentType.passport,
  }) {
    final chosen = write(name, bytes);
    if (source == PickSource.files) {
      files.file = chosen;
    } else {
      images.photo = chosen;
    }
    return preparer.pick(source, type, takenNames: takenNames);
  }

  PickedFile picked(PickResult result) {
    expect(result, isA<Picked>());
    return (result as Picked).file;
  }

  Rejected rejected(PickResult result, [Type? type]) {
    expect(result, isA<Rejected>());
    final value = result as Rejected;
    if (type != null) expect(value.rejection.runtimeType, type);
    return value;
  }

  List<String> filesLeft() =>
      dir.listSync().map((e) => e.path.split('/').last).toList();

  group('PDF', () {
    test('is sent as it is, with its own name and no reduction', () async {
      final result = await pickFile('visa.pdf', pdf(1000));
      final file = picked(result);
      expect(file.name, 'visa.pdf');
      expect(file.kind, FileKind.pdf);
      expect(file.lengthInBytes, 1000);
      expect(file.path, '${dir.path}/visa.pdf');
      expect(File(file.path).existsSync(), isTrue);
      expect(compressor.calls, isEmpty);
    });

    test('named .jpg is still a PDF, by its content', () async {
      final file = picked(await pickFile('scan.jpg', pdf(1000)));
      expect(file.kind, FileKind.pdf);
      expect(file.name, 'scan.jpg');
    });

    test('of exactly 15 MiB is accepted', () async {
      final file = picked(await pickFile('a.pdf', pdf(pdfLimitBytes)));
      expect(file.lengthInBytes, pdfLimitBytes);
    });

    test(
      'of 15 MiB + 1 is TooBig with its size, and its copy is deleted',
      () async {
        final result = await pickFile('a.pdf', pdf(pdfLimitBytes + 1));
        final value = rejected(result);
        expect(value.rejection, const TooBig(pdfLimitBytes + 1));
        expect(value.name, 'a.pdf');
        expect(filesLeft(), isEmpty);
      },
    );
  });

  group('content', () {
    test('a text file named .pdf is UnsupportedType, copy deleted', () async {
      final result = await pickFile(
        'a.pdf',
        Uint8List.fromList('just text'.codeUnits),
      );
      rejected(result, UnsupportedType);
      expect(filesLeft(), isEmpty);
    });

    test('an empty file is Unusable, copy deleted', () async {
      final result = await pickFile('a.jpg', Uint8List(0));
      rejected(result, Unusable);
      expect(filesLeft(), isEmpty);
    });
  });

  group('JPG and PNG from files', () {
    test('a JPG under 5 MiB is sent as it is', () async {
      final file = picked(
        await pickFile('p.jpg', jpg(imageLimitBytes - 1)),
      );
      expect(file.kind, FileKind.jpg);
      expect(file.name, 'p.jpg');
      expect(file.path, '${dir.path}/p.jpg');
      expect(compressor.calls, isEmpty);
    });

    test('a PNG under 5 MiB is sent as it is, kind png', () async {
      final file = picked(await pickFile('p.png', png(2000)));
      expect(file.kind, FileKind.png);
      expect(file.name, 'p.png');
      expect(compressor.calls, isEmpty);
    });

    test('an image of exactly 5 MiB goes down the ladder', () async {
      compressor.results.add(2 * _mib);
      final file = picked(await pickFile('p.jpg', jpg(imageLimitBytes)));
      expect(compressor.calls, hasLength(1));
      expect(file.lengthInBytes, 2 * _mib);
    });
  });

  group('ladder', () {
    test('step 1 (3000 px, quality 85) wins when it is under 5 MiB', () async {
      compressor.results.add(4 * _mib);
      final original = write('big.png', png(6 * _mib));
      files.file = original;
      final result = await preparer.pick(
        PickSource.files,
        DocumentType.passport,
      );
      final file = picked(result);

      expect(compressor.calls, hasLength(1));
      // 4000 x 3000 to a 3000 long side: short side 2250.
      expect(compressor.calls.single.minSide, 2250);
      expect(compressor.calls.single.quality, 85);
      expect(compressor.calls.single.path, original.path);
      expect(file.name, 'big.jpg');
      expect(file.kind, FileKind.jpg);
      expect(file.lengthInBytes, 4 * _mib);
      expect(File(file.path).lengthSync(), 4 * _mib);
      expect(file.path, isNot(original.path));
      expect(File(file.path).parent.path, dir.path);
      expect(file.path, isNot(contains('big')));
      // The original picker copy is gone (FR-020).
      expect(File(original.path).existsSync(), isFalse);
    });

    test('step 2 (2600 px, quality 75) wins after step 1 is too big', () async {
      compressor.results.addAll([5 * _mib, 3 * _mib]);
      final file = picked(await pickFile('big.jpg', jpg(7 * _mib)));
      expect(compressor.calls.map((c) => c.quality), [85, 75]);
      // 2600 * 3000 / 4000.
      expect(compressor.calls.map((c) => c.minSide), [2250, 1950]);
      expect(file.lengthInBytes, 3 * _mib);
    });

    test('step 3 (2200 px, quality 65) wins last', () async {
      compressor.results.addAll([6 * _mib, 5 * _mib + 1, _mib]);
      final file = picked(await pickFile('big.jpg', jpg(9 * _mib)));
      expect(compressor.calls.map((c) => c.quality), [85, 75, 65]);
      expect(compressor.calls.map((c) => c.minSide), [2250, 1950, 1650]);
      expect(file.lengthInBytes, _mib);
    });

    test('never goes below 2200 px: three steps only, then Unusable', () async {
      compressor.results.addAll([8 * _mib, 7 * _mib, 6 * _mib]);
      final result = await pickFile('big.jpg', jpg(9 * _mib));
      expect(compressor.calls, hasLength(3));
      expect(imageLadder.last.longSide, 2200);
      rejected(result, Unusable);
      expect(filesLeft(), isEmpty);
    });

    test('an image smaller than the step is never scaled up', () async {
      compressor
        ..size = const ImageSize(2000, 1500)
        ..results.addAll([6 * _mib, 6 * _mib, _mib]);
      picked(await pickFile('big.jpg', jpg(9 * _mib)));
      // Long side 2000 is below every step except 3000/2600: short side 1500.
      expect(compressor.calls.map((c) => c.minSide), [1500, 1500, 1500]);
    });

    test('a portrait image gets the same side', () async {
      compressor
        ..size = const ImageSize(3000, 4000)
        ..results.add(_mib);
      picked(await pickFile('big.jpg', jpg(9 * _mib)));
      expect(compressor.calls.single.minSide, 2250);
    });

    test(
      'a decode failure (null) is Unusable and the copy is deleted',
      () async {
        compressor.results.add(null);
        final result = await pickFile('big.jpg', jpg(9 * _mib));
        rejected(result, Unusable);
        expect(filesLeft(), isEmpty);
      },
    );

    test('an exception from the engine is Unusable, nothing left', () async {
      compressor.results.add(_throws);
      final result = await pickFile('big.jpg', jpg(9 * _mib));
      rejected(result, Unusable);
      expect(filesLeft(), isEmpty);
    });
  });

  group('HEIC and WebP', () {
    test('HEIC the engine can describe is encoded and named .jpg', () async {
      compressor.results.add(2 * _mib);
      final file = picked(
        await pickFile('scan.heic', heic(), source: PickSource.photos),
      );
      expect(file.name, 'passport-2026-11-25.jpg');
      expect(file.kind, FileKind.jpg);
      expect(compressor.calls, hasLength(1));
      expect(filesLeft(), [file.path.split('/').last]);
    });

    test('WebP is encoded and named .jpg', () async {
      compressor.results.add(_mib);
      final file = picked(
        await pickFile('pic.webp', webp(), source: PickSource.photos),
      );
      expect(file.name, 'passport-2026-11-25.jpg');
      expect(file.kind, FileKind.jpg);
    });

    test(
      'HEIC the engine cannot describe is converted first, then reduced',
      () async {
        compressor.unreadable = (path) => path.endsWith('.heic');
        compressor.results.addAll([8 * _mib, 2 * _mib]);
        final original = write('scan.heic', heic());
        images.photo = original;
        final result = await preparer.pick(
          PickSource.photos,
          DocumentType.passport,
        );
        final file = picked(result);

        expect(compressor.calls, hasLength(2));
        expect(compressor.calls[0].path, original.path);
        expect(compressor.calls[0].minSide, 1 << 20);
        expect(compressor.calls[0].quality, 95);
        // The ladder runs on the converted copy, not the HEIC.
        final converted = compressor.calls[1].path;
        expect(converted, isNot(original.path));
        expect(compressor.sizeReads, [original.path, converted]);
        expect(file.name, 'passport-2026-11-25.jpg');
        // The original and the intermediate are both gone; only the result.
        expect(filesLeft(), [file.path.split('/').last]);
        expect(File(converted).existsSync(), file.path == converted);
      },
    );

    test('HEIC whose conversion gives nothing is Unusable', () async {
      compressor.unreadable = (_) => true;
      compressor.results.add(null);
      final result = await pickFile(
        'scan.heic',
        heic(),
        source: PickSource.photos,
      );
      rejected(result, Unusable);
      expect(filesLeft(), isEmpty);
    });

    test('a converted JPG the engine still cannot read is Unusable', () async {
      compressor.unreadable = (_) => true;
      compressor.results.add(_mib);
      final result = await pickFile(
        'scan.heic',
        heic(),
        source: PickSource.photos,
      );
      rejected(result, Unusable);
      expect(filesLeft(), isEmpty);
    });
  });

  group('camera', () {
    test('a small photo is sent as it is, named by type and date', () async {
      final file = picked(
        await pickFile('IMG_1.jpg', jpg(2 * _mib), source: PickSource.camera),
      );
      expect(file.name, 'passport-2026-11-25.jpg');
      expect(file.kind, FileKind.jpg);
      expect(file.path, '${dir.path}/IMG_1.jpg');
      expect(images.calls, ['camera']);
      expect(compressor.calls, isEmpty);
    });

    test('the name gets -2 when the type already has that file', () async {
      final file = picked(
        await pickFile(
          'IMG_1.jpg',
          jpg(1000),
          source: PickSource.camera,
          takenNames: {'passport-2026-11-25.jpg'},
        ),
      );
      expect(file.name, 'passport-2026-11-25-2.jpg');
    });

    test(
      'a photo still 5 MiB or more runs the ladder, keeps the camera name',
      () async {
        compressor.results.add(3 * _mib);
        final file = picked(
          await pickFile(
            'IMG_1.jpg',
            jpg(imageLimitBytes),
            source: PickSource.camera,
          ),
        );
        expect(file.name, 'passport-2026-11-25.jpg');
        expect(file.lengthInBytes, 3 * _mib);
      },
    );

    test('a camera PNG is re-encoded as a JPG with the camera name', () async {
      compressor.results.add(_mib);
      final file = picked(
        await pickFile('IMG_1.png', png(1000), source: PickSource.camera),
      );
      expect(file.name, 'passport-2026-11-25.jpg');
      expect(file.kind, FileKind.jpg);
    });
  });

  group('photo library', () {
    test('a JPG within the limits is sent as it is, named like a camera '
        'photo', () async {
      final file = picked(
        await pickFile('46.jpg', jpg(2 * _mib), source: PickSource.photos),
      );
      expect(file.name, 'passport-2026-11-25.jpg');
      expect(file.kind, FileKind.jpg);
      expect(file.path, '${dir.path}/46.jpg');
      expect(compressor.calls, isEmpty);
    });

    test('a PNG within the limits is sent as it is, named .png', () async {
      final file = picked(
        await pickFile('46.png', png(2000), source: PickSource.photos),
      );
      expect(file.name, 'passport-2026-11-25.png');
      expect(file.kind, FileKind.png);
      expect(compressor.calls, isEmpty);
    });

    test('a big photo is reduced and named .jpg', () async {
      compressor.results.add(3 * _mib);
      final file = picked(
        await pickFile('46.png', png(6 * _mib), source: PickSource.photos),
      );
      expect(file.name, 'passport-2026-11-25.jpg');
      expect(file.kind, FileKind.jpg);
      expect(file.lengthInBytes, 3 * _mib);
    });

    test('the name gets -2 when the slot holds the generated name', () async {
      final file = picked(
        await pickFile(
          '46.jpg',
          jpg(1000),
          source: PickSource.photos,
          takenNames: {'passport-2026-11-25.jpg'},
        ),
      );
      expect(file.name, 'passport-2026-11-25-2.jpg');
    });

    test('two photos on one day, a listed photo and a running upload each '
        'push the counter on (-2, -3, -4)', () async {
      final names = <String>{};
      for (var i = 0; i < 3; i++) {
        final file = picked(
          await pickFile(
            '${i + 40}.jpg',
            jpg(1000),
            source: PickSource.photos,
            type: DocumentType.attachment,
            takenNames: {
              // A listed photo of the day, and one still uploading.
              'attachment-2026-11-25.jpg',
              if (i > 0) 'attachment-2026-11-25-2.jpg',
              if (i > 1) 'attachment-2026-11-25-3.jpg',
            },
          ),
        );
        names.add(file.name);
      }
      expect(names, {
        'attachment-2026-11-25-2.jpg',
        'attachment-2026-11-25-3.jpg',
        'attachment-2026-11-25-4.jpg',
      });
    });

    test('a PNG next to a current .jpg of the day needs no counter', () async {
      final file = picked(
        await pickFile(
          '46.png',
          png(1000),
          source: PickSource.photos,
          takenNames: {'passport-2026-11-25.jpg'},
        ),
      );
      expect(file.name, 'passport-2026-11-25.png');
    });

    test(
      "a rejected photo shows the generated name, not the picker's",
      () async {
        final result = await pickFile(
          '46.jpg',
          Uint8List.fromList('just text'.codeUnits),
          source: PickSource.photos,
        );
        final value = rejected(result, UnsupportedType);
        expect(value.name, 'passport-2026-11-25.jpg');
        expect(filesLeft(), isEmpty);
      },
    );

    test('an unusable photo shows the generated name', () async {
      compressor.results.add(null);
      final result = await pickFile(
        '46.jpg',
        jpg(9 * _mib),
        source: PickSource.photos,
      );
      expect(rejected(result, Unusable).name, 'passport-2026-11-25.jpg');
    });
  });

  group('files keep their own names', () {
    test('a Files image reduced to a JPG keeps its base', () async {
      compressor.results.add(2 * _mib);
      final file = picked(await pickFile('Scan 1.png', png(6 * _mib)));
      expect(file.name, 'Scan 1.jpg');
    });

    test('a taken name changes nothing for a file from Files', () async {
      final file = picked(
        await pickFile(
          'passport-2026-11-25.jpg',
          jpg(1000),
          takenNames: {'passport-2026-11-25.jpg'},
        ),
      );
      expect(file.name, 'passport-2026-11-25.jpg');
    });

    test('a rejected Files file shows its own name', () async {
      final result = await pickFile(
        'notes.pdf',
        Uint8List.fromList('just text'.codeUnits),
      );
      expect(rejected(result).name, 'notes.pdf');
    });
  });

  group('sources and errors', () {
    test('each source calls its own picker', () async {
      await pickFile('a.pdf', pdf(100));
      await pickFile('a.pdf', pdf(100), source: PickSource.photos);
      await pickFile('a.pdf', pdf(100), source: PickSource.camera);
      expect(files.picked, 1);
      expect(images.calls, ['photos', 'camera']);
    });

    for (final source in PickSource.values) {
      test('a cancel from $source is PickCancelled', () async {
        final result = await preparer.pick(source, DocumentType.passport);
        expect(result, const PickCancelled());
      });
    }

    test('camera_access_denied is AccessDenied(camera)', () async {
      images.error = PlatformException(code: 'camera_access_denied');
      expect(
        await preparer.pick(PickSource.camera, DocumentType.passport),
        const AccessDenied(PickSource.camera),
      );
    });

    test('photo_access_denied is AccessDenied(photos)', () async {
      images.error = PlatformException(code: 'photo_access_denied');
      expect(
        await preparer.pick(PickSource.photos, DocumentType.passport),
        const AccessDenied(PickSource.photos),
      );
    });

    test('another PlatformException is Unusable', () async {
      files.error = PlatformException(code: 'weird');
      final result = await preparer.pick(
        PickSource.files,
        DocumentType.passport,
      );
      rejected(result, Unusable);
    });

    test('any other exception from a picker is Unusable', () async {
      files.error = Exception('no path');
      final result = await preparer.pick(
        PickSource.files,
        DocumentType.passport,
      );
      rejected(result, Unusable);
    });

    test('a file that vanished before reading is Unusable', () async {
      files.file = SourceFile(path: '${dir.path}/gone.pdf', name: 'gone.pdf');
      final result = await preparer.pick(
        PickSource.files,
        DocumentType.passport,
      );
      expect(rejected(result, Unusable).name, 'gone.pdf');
    });
  });

  group('discard', () {
    PickedFile ofPath(String path) => PickedFile(
      name: 'x.pdf',
      lengthInBytes: 1,
      kind: FileKind.pdf,
      path: path,
    );

    test('deletes that file only, and again is fine', () async {
      final a = write('a.pdf', pdf(10));
      final b = write('b.pdf', pdf(10));
      await preparer.discard(ofPath(a.path));
      expect(File(a.path).existsSync(), isFalse);
      expect(File(b.path).existsSync(), isTrue);
      await preparer.discard(ofPath(a.path));
      await preparer.discard(ofPath('${dir.path}/never.pdf'));
    });

    test('clearPickerCache wipes the picker cache', () async {
      await preparer.clearPickerCache();
      expect(files.cleared, 1);
    });

    test('clearPickerCache swallows an error', () async {
      files.clearError = Exception('nope');
      await preparer.clearPickerCache();
      expect(files.cleared, 1);
    });
  });

  group('reducedSide', () {
    test('gives the short side that makes the long side the target', () {
      expect(reducedSide(4000, 3000, 3000), 2250);
      expect(reducedSide(3000, 4000, 3000), 2250);
      expect(reducedSide(4032, 3024, 2600), 1950);
      expect(reducedSide(6000, 4000, 2200), 1467);
    });

    test('keeps the short side when the image already fits', () {
      expect(reducedSide(2000, 1500, 3000), 1500);
      expect(reducedSide(3000, 2000, 3000), 2000);
    });

    test('a square image gets the target itself', () {
      expect(reducedSide(5000, 5000, 3000), 3000);
    });

    test('never returns less than 1', () {
      expect(reducedSide(100000, 1, 2200), 1);
    });
  });
}
