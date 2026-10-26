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
}
