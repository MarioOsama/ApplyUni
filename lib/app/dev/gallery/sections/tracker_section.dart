import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Tracker" section.
class TrackerSection extends StatelessWidget {
  /// Creates the section.
  const TrackerSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Tracker';

  // Sample dates are English like every gallery label (R15), wrapped in an
  // LTR isolate (U+2066 … U+2069, as `ltr()` does) so the Arabic gallery
  // keeps them in order. The app passes dates formatted for its locale.
  static const List<AppTrackerStep> _fiveSteps = [
    AppTrackerStep(label: 'Submitted', date: '\u20661 Mar 2026\u2069'),
    AppTrackerStep(label: 'Under review', date: '\u20668 Mar 2026\u2069'),
    AppTrackerStep(label: 'Documents requested'),
    AppTrackerStep(label: 'Offer'),
    AppTrackerStep(label: 'Enrolled'),
  ];

  static const List<AppTrackerStep> _sevenSteps = [
    AppTrackerStep(label: 'Submitted', date: '\u20661 Mar 2026\u2069'),
    AppTrackerStep(label: 'Received', date: '\u20662 Mar 2026\u2069'),
    AppTrackerStep(label: 'Under review', date: '\u20668 Mar 2026\u2069'),
    AppTrackerStep(label: 'Interview'),
    AppTrackerStep(label: 'Offer'),
    AppTrackerStep(label: 'Deposit'),
    AppTrackerStep(label: 'Enrolled'),
  ];

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        for (
          var total = AppProgressSegments.minTotal;
          total <= AppProgressSegments.maxTotal;
          total++
        )
          GallerySpecimen(
            label: 'AppProgressSegments, total $total',
            child: Column(
              children: [
                for (var step = 0; step <= total; step++) ...[
                  AppProgressSegments(
                    step: step,
                    total: total,
                    label: 'Step $step of $total',
                  ),
                  SizedBox(height: AppSpacing.s8),
                ],
              ],
            ),
          ),
        GallerySpecimen(
          label: 'AppProgressSegments, step out of range (clamped)',
          child: Column(
            children: [
              const AppProgressSegments(
                step: 9,
                total: 3,
                label: 'Step 9 of 3',
              ),
              SizedBox(height: AppSpacing.s8),
              const AppProgressSegments(
                step: -1,
                total: 3,
                label: 'Step -1 of 3',
              ),
            ],
          ),
        ),
        const GallerySpecimen(
          label: 'AppTrackerTimeline, current with a note',
          child: AppTrackerTimeline(
            steps: _fiveSteps,
            current: 2,
            note: 'Please upload your passport and transcript.',
          ),
        ),
        const GallerySpecimen(
          label: 'AppTrackerTimeline, first step current',
          child: AppTrackerTimeline(steps: _fiveSteps, current: 0),
        ),
        const GallerySpecimen(
          label: 'AppTrackerTimeline, all done',
          child: AppTrackerTimeline(steps: _fiveSteps, current: 5),
        ),
        const GallerySpecimen(
          label: 'AppTrackerTimeline, 7 steps (plumage reused)',
          child: AppTrackerTimeline(steps: _sevenSteps, current: 3),
        ),
      ],
    );
  }
}
