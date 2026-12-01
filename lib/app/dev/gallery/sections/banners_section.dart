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
    // `offline` has no title, so it shows only the form it supports.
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
          label: 'warning (action needed; spec 007, token-drawn)',
          tag: GalleryTag.derived,
          child: AppBanner.warning(body: 'Upload your passport first'),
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
        // The snack bar is drawn at rest, not shown through a messenger.
        // IgnorePointer: its swipe-to-dismiss would catch the list's drags.
        GallerySpecimen(
          label: 'AppSnackbar, success (004, token-drawn: for review)',
          tag: GalleryTag.derived,
          child: IgnorePointer(
            child: appSnackBar(
              context,
              message: 'Password updated',
              animation: const AlwaysStoppedAnimation<double>(1),
            ),
          ),
        ),
        for (final (tone, message, action) in [
          (AppSnackbarTone.done, 'Saved to your programmes', 'View'),
          (
            AppSnackbarTone.failed,
            'Couldn’t save this programme. Try again.',
            'Retry',
          ),
          (
            AppSnackbarTone.neutral,
            'You can compare 3 at a time. Remove one first.',
            'View',
          ),
        ])
          GallerySpecimen(
            label:
                'AppSnackbar, ${tone.name} with an action (006, F.7/F.8/C.5)',
            tag: GalleryTag.derived,
            child: IgnorePointer(
              child: appSnackBar(
                context,
                message: message,
                tone: tone,
                actionLabel: action,
                onAction: () {},
                animation: const AlwaysStoppedAnimation<double>(1),
              ),
            ),
          ),
        GallerySpecimen(
          label: 'AppSnackbar, long Arabic message',
          tag: GalleryTag.derived,
          child: IgnorePointer(
            child: appSnackBar(
              context,
              message: GallerySamples.longArabicLabel,
              animation: const AlwaysStoppedAnimation<double>(1),
            ),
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
