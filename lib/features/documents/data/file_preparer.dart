import 'dart:io';

import 'package:apply_uni_app/features/documents/data/file_inspector.dart';
import 'package:apply_uni_app/features/documents/data/file_preparer_defaults.dart';
import 'package:apply_uni_app/features/documents/data/file_preparer_seams.dart';
import 'package:apply_uni_app/features/documents/data/image_scale.dart';
import 'package:apply_uni_app/features/documents/data/picked_file_discarder.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:flutter/services.dart';

/// The encode steps for an image over the size cap, as (long side in pixels,
/// JPG quality); the first result under 5 MiB wins. The last long side, 2200,
/// is the floor: below it a passport's machine-readable lines blur (R6).
const imageLadder = <({int longSide, int quality})>[
  (longSide: 3000, quality: 85),
  (longSide: 2600, quality: 75),
  (longSide: 2200, quality: 65),
];

// The long side and quality of the plain conversion, used only to read the
// size of an image the engine can't describe as it is (HEIC): the side is so
// large it never scales down.
const int _convertSide = 1 << 20;
const int _convertQuality = 95;

// The name of a rejected file the picker gave no name for.
const _unknownName = 'file';

int _tempCounter = 0;

/// Picks a document and makes it ready to send (spec 007, DM §2.3, R6).
///
/// Wraps `image_picker`, `file_picker` and `flutter_image_compress` behind
/// seams. Checks the content (not the name), refuses what can't be sent and
/// reduces images under 5 MiB. Nothing it logs or throws carries a name.
class FilePreparer implements DocumentPicker, PickedFileDiscarder {
  /// Creates a [FilePreparer]; every part defaults to the real one.
  ///
  /// [now] gives the device date for photo names.
  FilePreparer({
    DocumentImageSource? images,
    DocumentFileSource? files,
    ImageCompressor? compressor,
    DateTime Function()? now,
  }) : _images = images ?? ImagePickerSource(),
       _files = files ?? const FilePickerSource(),
       _compressor = compressor ?? const NativeImageCompressor(),
       _now = now ?? DateTime.now;

  final DocumentImageSource _images;
  final DocumentFileSource _files;
  final ImageCompressor _compressor;
  final DateTime Function() _now;

  @override
  Future<PickResult> pick(
    PickSource source,
    DocumentType type, {
    Set<String> takenNames = const {},
  }) async {
    final SourceFile? chosen;
    try {
      chosen = switch (source) {
        PickSource.camera => await _images.takePhoto(),
        PickSource.photos => await _images.pickPhoto(),
        PickSource.files => await _files.pickFile(),
      };
    } on PlatformException catch (error) {
      return switch (error.code) {
        'camera_access_denied' => const AccessDenied(PickSource.camera),
        'photo_access_denied' => const AccessDenied(PickSource.photos),
        _ => const Rejected(Unusable(), _unknownName),
      };
    } on Object {
      return const Rejected(Unusable(), _unknownName);
    }
    if (chosen == null) return const PickCancelled();
    final ownName = chosen.name;

    final isCamera = source == PickSource.camera;
    // Photos from the camera and the library get a generated name; a file
    // from Files keeps its own (FR-015a).
    final generated = isCamera || source == PickSource.photos;
    String nameFor(String extension) => generated
        ? photoName(type, _now(), takenNames, extension: extension)
        : ownName;
    final rejectedName = nameFor('jpg');
    PickResult result;
    try {
      result = await _prepare(
        chosen,
        isCamera: isCamera,
        asIsName: nameFor,
        reducedName: generated ? nameFor('jpg') : convertedName(chosen.name),
      );
    } on Object {
      result = Rejected(const Unusable(), rejectedName);
    }
    // A file we send is the picker's copy or its reduced successor; any other
    // outcome leaves nothing on the phone (FR-020).
    if (result is! Picked || result.file.path != chosen.path) {
      await _delete(chosen.path);
    }
    return result;
  }

  /// [asIsName] gives the name of a file sent unchanged (from its extension);
  /// [reducedName] the name of an image that was reduced or converted (a JPG).
  Future<PickResult> _prepare(
    SourceFile chosen, {
    required bool isCamera,
    required String Function(String extension) asIsName,
    required String reducedName,
  }) async {
    final file = File(chosen.path);
    final length = await file.length();
    final head = await _readHead(file);
    final kind = detectKind(head);

    switch (kind) {
      case DetectedKind.empty:
        return Rejected(const Unusable(), asIsName('jpg'));
      case DetectedKind.unsupported:
        return Rejected(const UnsupportedType(), asIsName('jpg'));
      case DetectedKind.pdf:
        if (!isPdfWithinLimit(length)) {
          return Rejected(TooBig(length), asIsName('jpg'));
        }
        return _picked(asIsName('pdf'), length, FileKind.pdf, chosen.path);
      case DetectedKind.jpg || DetectedKind.png:
        // A camera photo is already image_picker's re-encode (a JPG), so a
        // camera PNG is re-encoded too; this is about the re-encode, not the
        // name.
        final asIs =
            isImageWithinLimit(length) &&
            !(isCamera && kind != DetectedKind.jpg);
        if (asIs) {
          final isJpg = kind == DetectedKind.jpg;
          return _picked(
            asIsName(isJpg ? 'jpg' : 'png'),
            length,
            isJpg ? FileKind.jpg : FileKind.png,
            chosen.path,
          );
        }
        return _reduce(chosen, reducedName);
      case DetectedKind.convertible:
        return _reduce(chosen, reducedName);
    }
  }

  /// Encodes the image down the [imageLadder] and keeps the first result
  /// under 5 MiB, written next to the picked copy.
  Future<PickResult> _reduce(SourceFile chosen, String name) async {
    var source = chosen.path;
    final intermediate = <String>[];
    try {
      var size = await _compressor.sizeOf(source);
      if (size == null) {
        // The engine can't describe it as it is (HEIC): turn it into a JPG
        // first, then read that.
        final jpeg = await _compressor.toJpeg(
          source,
          minSide: _convertSide,
          quality: _convertQuality,
        );
        if (jpeg == null || jpeg.isEmpty) {
          return Rejected(const Unusable(), name);
        }
        source = await _writeNextTo(chosen.path, jpeg);
        intermediate.add(source);
        size = await _compressor.sizeOf(source);
        if (size == null) return Rejected(const Unusable(), name);
      }
      for (final step in imageLadder) {
        final bytes = await _compressor.toJpeg(
          source,
          minSide: reducedSide(size.width, size.height, step.longSide),
          quality: step.quality,
        );
        if (bytes == null || bytes.isEmpty) {
          return Rejected(const Unusable(), name);
        }
        if (isImageWithinLimit(bytes.length)) {
          final path = await _writeNextTo(chosen.path, bytes);
          return _picked(name, bytes.length, FileKind.jpg, path);
        }
      }
      return Rejected(const Unusable(), name);
    } finally {
      for (final path in intermediate) {
        await _delete(path);
      }
    }
  }

  PickResult _picked(String name, int length, FileKind kind, String path) =>
      Picked(
        PickedFile(name: name, lengthInBytes: length, kind: kind, path: path),
      );

  Future<Uint8List> _readHead(File file) async {
    final handle = await file.open();
    try {
      return await handle.read(fileHeadBytes);
    } finally {
      await handle.close();
    }
  }

  /// Writes [bytes] in [original]'s folder under a name with no student data.
  Future<String> _writeNextTo(String original, Uint8List bytes) async {
    final dir = File(original).parent.path;
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final path =
        '$dir${Platform.pathSeparator}upload_${stamp}_${_tempCounter++}.jpg';
    await File(path).writeAsBytes(bytes, flush: true);
    return path;
  }

  Future<void> _delete(String path) async {
    try {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    } on Object {
      // A file that can't be deleted is left to the OS cache cleaner; the
      // caller can't act on it.
    }
  }

  @override
  Future<void> discard(PickedFile file) => _delete(file.path);

  @override
  Future<void> clearPickerCache() async {
    try {
      await _files.clearCache();
    } on Object {
      // Best effort: the cache is the OS's to clean in the end.
    }
  }
}
