import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';

/// The leading options of [AppListRow], each with a caption.
final List<(String, AppRowLeading)> galleryLeadings = [
  ('logo', const AppRowLeading.logo(GallerySamples.logoImage)),
  ('logo, missing', const AppRowLeading.logo(GallerySamples.missingImage)),
  ('logo, broken', const AppRowLeading.logo(GallerySamples.brokenImage)),
  ('icon', const AppRowLeading.icon(AppIcons.landmark)),
  ('bubble', const AppRowLeading.bubble(AppIcons.circleUser)),
  ('checkbox, checked', const AppRowLeading.checkbox(true)),
  ('checkbox, unchecked', const AppRowLeading.checkbox(false)),
  ('none', AppRowLeading.none),
];

/// The trailing options of [AppListRow], each with a caption.
final List<(String, AppRowTrailing)> galleryTrailings = [
  ('chevron', AppRowTrailing.chevron),
  ('check', AppRowTrailing.check),
  ('price', const AppRowTrailing.price(GallerySamples.fee)),
  ('heart', AppRowTrailing.heart),
  ('badge', const AppRowTrailing.badge('Open')),
  ('added', const AppRowTrailing.added('Added')),
  ('done', AppRowTrailing.done),
  ('value', const AppRowTrailing.value('English')),
  ('none', AppRowTrailing.none),
];

void _noop() {}

/// One row per trailing option, all with [leading]: together the cards cover
/// every leading x trailing pair the row supports.
List<AppListRow> rowsForLeading(AppRowLeading leading) => [
  for (final (name, trailing) in galleryTrailings)
    AppListRow(
      title: GallerySamples.universityName,
      subtitle: 'trailing: $name',
      leading: leading,
      trailing: trailing,
      onTap: _noop,
    ),
];

/// Rows that stress the title, the subtitle and the badge.
List<AppListRow> awkwardRows() => [
  const AppListRow(
    title: GallerySamples.mixedScriptName,
    subtitleName: GallerySamples.mixedScriptName,
    subtitle: GallerySamples.cityCountry,
    leading: AppRowLeading.logo(GallerySamples.logoImage),
    trailing: AppRowTrailing.chevron,
  ),
  const AppListRow(
    title: GallerySamples.longEnglishLabel,
    subtitle: GallerySamples.longEnglishLabel,
    leading: AppRowLeading.logo(GallerySamples.logoImage),
    trailing: AppRowTrailing.price(GallerySamples.fee),
  ),
  const AppListRow(
    title: GallerySamples.longArabicLabel,
    subtitle: GallerySamples.longArabicLabel,
    leading: AppRowLeading.logo(GallerySamples.brokenImage),
    trailing: AppRowTrailing.badge(GallerySamples.longArabicLabel),
  ),
  const AppListRow(
    title: GallerySamples.universityName,
    leading: AppRowLeading.logo(GallerySamples.missingImage),
    trailing: AppRowTrailing.badge(GallerySamples.longEnglishLabel),
  ),
  const AppListRow(
    title: GallerySamples.mixedScriptName,
    leading: AppRowLeading.icon(AppIcons.landmark),
    trailing: AppRowTrailing.added(GallerySamples.longArabicLabel),
  ),
];
