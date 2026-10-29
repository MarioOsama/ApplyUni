import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Banners" section.
class BannersSection extends StatelessWidget {
  /// Creates the section.
  const BannersSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Banners';

  static const String _body =
      'Your application is saved. You can finish it any time before the '
      'deadline.';

  @override
  Widget build(BuildContext context) {
    // `error` requires a title and `offline` has none, so those two show
    // only the form they support.
    return GallerySection(
      title: sectionTitle,
      children: [
        const GallerySpecimen(
          label: 'info, with a title',
          child: AppBanner.info(title: 'Saved.', body: _body),
        ),
        const GallerySpecimen(
          label: 'info, without a title',
          child: AppBanner.info(body: _body),
        ),
        const GallerySpecimen(
          label: 'tint, with a title',
          child: AppBanner.tint(title: 'Tip.', body: _body),
        ),
        const GallerySpecimen(
          label: 'tint, without a title',
          child: AppBanner.tint(body: _body),
        ),
        const GallerySpecimen(
          label: 'error, with a title',
          child: AppBanner.error(
            title: 'Could not apply',
            body: 'Check your connection and try again.',
          ),
        ),
        const GallerySpecimen(
          label: 'error, without a title (A.7)',
          child: AppBanner.error(
            body: 'That code didn’t work. Check it, or request a new one.',
          ),
        ),
        const GallerySpecimen(
          label: 'offline (one line, no title)',
          child: AppBanner.offline(body: 'You are offline'),
        ),
        const GallerySpecimen(
          label: 'Mixed-script title, long Arabic body',
          child: AppBanner.info(
            title: GallerySamples.mixedScriptName,
            body: GallerySamples.longArabicLabel,
          ),
        ),
        GallerySpecimen(
          label: 'Long English body in error and offline',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppBanner.error(
                title: GallerySamples.longEnglishLabel,
                body: GallerySamples.longEnglishLabel,
              ),
              SizedBox(height: AppSpacing.s8),
              const AppBanner.offline(body: GallerySamples.longEnglishLabel),
            ],
          ),
        ),
      ],
    );
  }
}
