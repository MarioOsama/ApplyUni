import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:apply_uni_app/features/documents/data/file_preparer_seams.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

/// The real camera and photo library, through `image_picker`.
class ImagePickerSource implements DocumentImageSource {
  /// Creates an [ImagePickerSource].
  ImagePickerSource({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<SourceFile?> takePhoto() async => _wrap(
    await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 3000,
      maxHeight: 3000,
      imageQuality: 85,
    ),
  );

  @override
  Future<SourceFile?> pickPhoto() async => _wrap(
    // No photo permission on iOS 14+ (R11).
    await _picker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    ),
  );

  SourceFile? _wrap(XFile? file) =>
      file == null ? null : SourceFile(path: file.path, name: file.name);
}

/// The real files app, through `file_picker`.
class FilePickerSource implements DocumentFileSource {
  /// Creates a [FilePickerSource].
  const FilePickerSource();

  @override
  Future<SourceFile?> pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    final path = file.path;
    // No path means a file the app can't read as a file; the preparer turns
    // the error into "can't use this file".
    if (path == null) throw StateError('The picker gave no path.');
    return SourceFile(path: path, name: file.name);
  }

  @override
  Future<void> clearCache() async {
    await FilePicker.clearTemporaryFiles();
  }
}

/// The real image engine: `dart:ui` for the size, the plugin for encoding.
class NativeImageCompressor implements ImageCompressor {
  /// Creates a [NativeImageCompressor].
  const NativeImageCompressor();

  @override
  Future<ImageSize?> sizeOf(String path) async {
    ui.ImmutableBuffer? buffer;
    ui.ImageDescriptor? descriptor;
    try {
      buffer = await ui.ImmutableBuffer.fromFilePath(path);
      // Reads the header only; the image is not decoded.
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      return ImageSize(descriptor.width, descriptor.height);
    } on Object {
      return null;
    } finally {
      descriptor?.dispose();
      buffer?.dispose();
    }
  }

  @override
  Future<Uint8List?> toJpeg(
    String path, {
    required int minSide,
    required int quality,
  }) => FlutterImageCompress.compressWithFile(
    path,
    minWidth: minSide,
    minHeight: minSide,
    quality: quality,
    // keepExif stays at its default (false): no location or camera data is
    // sent (privacy).
  );
}
