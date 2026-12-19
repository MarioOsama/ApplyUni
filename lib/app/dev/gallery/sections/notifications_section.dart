import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Notifications" section.
class NotificationsSection extends StatelessWidget {
  /// Creates the section.
  const NotificationsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Notifications';

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        for (final tone in AppNotificationTone.values)
          for (final unread in const [true, false])
            for (final withUniversity in const [true, false])
              GallerySpecimen(
                label:
                    '${tone.name}, ${unread ? 'unread' : 'read'}, '
                    '${withUniversity ? 'with' : 'without'} university',
                child: AppNotificationRow(
                  title: 'Application update',
                  body: 'Your application status has changed.',
                  time: '2h',
                  icon: AppIcons.bell,
                  tone: tone,
                  unread: unread,
                  university: withUniversity
                      ? GallerySamples.mixedScriptName
                      : null,
                  onTap: () {},
                ),
              ),
        GallerySpecimen(
          label: 'plain, unread, highlighted (N.3)',
          child: AppNotificationRow(
            title: 'Document needed',
            body: 'Please upload a clear copy of your passport.',
            time: '3h',
            icon: AppIcons.bell,
            tone: AppNotificationTone.plain,
            unread: true,
            highlighted: true,
            onTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'plain, read, highlighted (N.3)',
          child: AppNotificationRow(
            title: 'Document needed',
            body: 'Please upload a clear copy of your passport.',
            time: '3h',
            icon: AppIcons.bell,
            tone: AppNotificationTone.plain,
            unread: false,
            highlighted: true,
            onTap: () {},
          ),
        ),
        GallerySpecimen(
          label: 'push banner (N.8)',
          child: _still(
            title: 'Document needed',
            body: 'Please upload a clear copy of your passport’s photo page.',
          ),
        ),
        GallerySpecimen(
          label: 'push banner, long title and body',
          child: _still(
            title: GallerySamples.longEnglishLabel,
            body: GallerySamples.longArabicLabel,
          ),
        ),
        GallerySpecimen(
          label: 'long title and body',
          child: AppNotificationRow(
            title: GallerySamples.longEnglishLabel,
            body: GallerySamples.longArabicLabel,
            time: '2h',
            icon: AppIcons.bell,
            tone: AppNotificationTone.apricot,
            unread: true,
            university: GallerySamples.universityName,
            onTap: () {},
          ),
        ),
      ],
    );
  }

  /// A banner that ignores touches: a swipe up would dismiss it (and the
  /// gallery has no host to remove it), and it would also swallow the drag
  /// that scrolls the list. Tap and swipe are covered by its tests.
  static Widget _still({required String title, required String body}) {
    return IgnorePointer(
      child: AppPushBanner(
        title: title,
        body: body,
        semanticLabel: 'New notification: $title',
        onTap: () {},
        onDismissed: () {},
      ),
    );
  }
}
