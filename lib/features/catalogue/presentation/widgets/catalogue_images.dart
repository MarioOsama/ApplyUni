import 'package:flutter/widgets.dart';

/// The catalogue's photos and logos as images (spec 005, research R15).
///
/// Through `Image.network` with its memory cache only: nothing is kept on
/// disk, and a failed image shows the component's placeholder.
abstract final class CatalogueImages {
  /// [url] as an image, or null (the placeholder) when there is none.
  static ImageProvider? of(Uri? url) =>
      url == null ? null : NetworkImage(url.toString());
}
