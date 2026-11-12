import 'package:apply_uni_app/core/config/app_links.dart';

/// Turns a catalogue image value into an address (spec 005, research R15).
///
/// Shared by every feature that shows catalogue images (catalogue, saved), so
/// it lives in `core/network/`; the name is kept from spec 005.
///
/// Universities send full addresses, while some programmes send a storage
/// path only (`programs_images/x.jpg`, programme 1902).
abstract final class CatalogueImageUrl {
  /// The image address for [raw]:
  ///
  /// - null, empty or blank → null (the screens show a placeholder);
  /// - `http://` or `https://` → as sent;
  /// - anything else → resolved against `AppLinks.catalogueStorage`, with
  ///   any leading `/` dropped so the `storage/` segment is kept.
  static Uri? resolve(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    final lower = value.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return Uri.tryParse(value);
    }
    final path = value.replaceFirst(RegExp('^/+'), '');
    return AppLinks.catalogueStorage.resolve(Uri.encodeFull(path));
  }
}
