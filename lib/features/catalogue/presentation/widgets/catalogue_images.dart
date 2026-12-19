import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/widgets.dart';

/// The catalogue's photos and logos as images, and what screen readers
/// announce for them (spec 005, research R15, FR-039).
///
/// Through `Image.network` with its memory cache only: nothing is kept on
/// disk, and a failed image shows the component's placeholder.
///
/// A label is given only with an image to show: a placeholder for a
/// university with no logo isn't announced as its logo.
abstract final class CatalogueImages {
  /// [url] as an image, or null (the placeholder) when there is none.
  static ImageProvider? of(Uri? url) =>
      url == null ? null : NetworkImage(url.toString());

  /// "{university} logo" for [university]'s logo at [url], or null.
  static String? logoLabel(BuildContext context, Uri? url, String university) =>
      url == null
      ? null
      : context.l10n.universityLogoLabel(isolate(university));

  /// "Photo of {university}" for [university]'s photo at [url], or null.
  static String? photoLabel(
    BuildContext context,
    Uri? url,
    String university,
  ) => url == null
      ? null
      : context.l10n.universityPhotoLabel(isolate(university));

  /// "Image of {programme}" for [programme]'s own image at [url], or null.
  static String? programmeImageLabel(
    BuildContext context,
    Uri? url,
    String programme,
  ) =>
      url == null ? null : context.l10n.programmeImageLabel(isolate(programme));
}
