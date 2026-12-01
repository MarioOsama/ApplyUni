import 'dart:typed_data';

/// A file a picker handed over: its temporary copy's path and its name.
///
/// The name is the student's personal data, so it never reaches a log.
class SourceFile {
  /// Creates a [SourceFile].
  const SourceFile({required this.path, required this.name});

  /// Where the picker's temporary copy lives.
  final String path;

  /// The name the picker reports.
  final String name;

  @override
  String toString() => 'SourceFile()';
}

/// The pixel size of an image.
class ImageSize {
  /// Creates an [ImageSize].
  const ImageSize(this.width, this.height);

  /// Width in pixels, as stored (before any EXIF rotation).
  final int width;

  /// Height in pixels, as stored.
  final int height;
}

/// The camera and the photo library (wraps `image_picker`).
///
/// Both throw the plugin's `PlatformException` for a denied permission; the
/// file preparer maps it. A student leaving the picker gives null.
abstract interface class DocumentImageSource {
  /// Takes a photo; the plugin already scales it to 3000 px and encodes it as
  /// a JPG at quality 85.
  Future<SourceFile?> takePhoto();

  /// Picks a photo from the library, with no photo-permission prompt.
  Future<SourceFile?> pickPhoto();
}

/// The files app (wraps `file_picker`).
abstract interface class DocumentFileSource {
  /// Picks one PDF, JPG or PNG by path; null when the student cancels.
  Future<SourceFile?> pickFile();

  /// Wipes every temporary file the picker made, including other jobs'.
  Future<void> clearCache();
}

/// Reads and re-encodes images in native code (wraps
/// `flutter_image_compress`).
abstract interface class ImageCompressor {
  /// The stored size of the image at [path]; null when the engine can't
  /// describe it (a HEIC it doesn't know, a broken file).
  Future<ImageSize?> sizeOf(String path);

  /// Encodes the image at [path] as a JPG without EXIF.
  ///
  /// [minSide] goes to the plugin as both `minWidth` and `minHeight`; see
  /// `reducedSide` for how it sets the long side. Returns null or throws when
  /// the image can't be decoded.
  Future<Uint8List?> toJpeg(
    String path, {
    required int minSide,
    required int quality,
  });
}
