import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The gallery's "Chips and badges" section.
class ChipsBadgesSection extends StatelessWidget {
  /// Creates the section.
  const ChipsBadgesSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Chips and badges';

  static void _noop(bool _) {}

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'AppChip.md: selected and unselected',
          child: _wrap([
            const AppChip.md(
              label: 'Engineering',
              selected: true,
              onSelected: _noop,
            ),
            const AppChip.md(
              label: 'Engineering',
              selected: false,
              onSelected: _noop,
            ),
          ]),
        ),
        GallerySpecimen(
          label: 'AppChip.sm: selected and unselected',
          child: _wrap([
            const AppChip.sm(
              label: 'Engineering',
              selected: true,
              onSelected: _noop,
            ),
            const AppChip.sm(
              label: 'Engineering',
              selected: false,
              onSelected: _noop,
            ),
          ]),
        ),
        GallerySpecimen(
          label: 'AppChip.tag and AppChip.tagNeutral',
          child: _wrap([
            const AppChip.tag(label: 'Scholarship'),
            const AppChip.tagNeutral(label: 'Undergraduate'),
          ]),
        ),
        GallerySpecimen(
          label: 'Pressed (forced)',
          tag: GalleryTag.derived,
          child: ForcedInteractionState(
            states: const {WidgetState.pressed},
            child: _wrap([
              const AppChip.md(
                label: 'Engineering',
                selected: true,
                onSelected: _noop,
              ),
              const AppChip.md(
                label: 'Engineering',
                selected: false,
                onSelected: _noop,
              ),
              const AppChip.sm(
                label: 'Engineering',
                selected: true,
                onSelected: _noop,
              ),
              const AppChip.sm(
                label: 'Engineering',
                selected: false,
                onSelected: _noop,
              ),
            ]),
          ),
        ),
        GallerySpecimen(
          label: 'Disabled (null callback)',
          tag: GalleryTag.derived,
          child: _wrap([
            const AppChip.md(label: 'Engineering', selected: true),
            const AppChip.md(label: 'Engineering', selected: false),
            const AppChip.sm(label: 'Engineering', selected: true),
            const AppChip.sm(label: 'Engineering', selected: false),
          ]),
        ),
        GallerySpecimen(
          label:
              'AppStatusChip: rose, apricot, neutral, closed, success, '
              'roseSmall',
          child: _wrap([
            for (final tone in AppStatusTone.values)
              AppStatusChip(label: tone.name, tone: tone),
          ]),
        ),
        GallerySpecimen(
          label: 'Long badge truncates (English)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              for (final tone in AppStatusTone.values)
                AppStatusChip(
                  label: GallerySamples.longEnglishLabel,
                  tone: tone,
                ),
              const AppChip.tag(label: GallerySamples.longEnglishLabel),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Long badge truncates (Arabic)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              for (final tone in AppStatusTone.values)
                AppStatusChip(
                  label: GallerySamples.longArabicLabel,
                  tone: tone,
                ),
              const AppChip.tagNeutral(label: GallerySamples.longArabicLabel),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Mixed-script label',
          child: _wrap([
            const AppStatusChip(
              label: GallerySamples.mixedScriptName,
              tone: AppStatusTone.rose,
            ),
            const AppChip.tag(label: GallerySamples.mixedScriptName),
          ]),
        ),
      ],
    );
  }

  static Widget _wrap(List<Widget> children) => Wrap(
    spacing: AppSpacing.s8,
    runSpacing: AppSpacing.s8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}
