import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/rows_cards_parts.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The gallery's "Rows and cards" section.
class RowsCardsSection extends StatelessWidget {
  /// Creates the section.
  const RowsCardsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Rows and cards';

  static void _noop() {}

  static void _noopBool(bool _) {}

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        const GallerySpecimen(
          label: 'AppListRow: without a divider',
          child: AppListRow(
            title: GallerySamples.universityName,
            subtitle: GallerySamples.cityCountry,
            leading: AppRowLeading.logo(GallerySamples.logoImage),
            trailing: AppRowTrailing.chevron,
            onTap: _noop,
          ),
        ),
        const GallerySpecimen(
          label: 'AppListRow: with a divider',
          child: AppListRow(
            title: GallerySamples.universityName,
            subtitle: GallerySamples.cityCountry,
            leading: AppRowLeading.logo(GallerySamples.logoImage),
            trailing: AppRowTrailing.chevron,
            divider: true,
            onTap: _noop,
          ),
        ),
        const GallerySpecimen(
          label: 'AppListRow: not tappable (null onTap)',
          child: AppListRow(
            title: GallerySamples.universityName,
            leading: AppRowLeading.icon(AppIcons.landmark),
            trailing: AppRowTrailing.none,
          ),
        ),
        GallerySpecimen(
          label: 'AppListRow: accent, an action row (A.11 Sign out)',
          child: AppListCard(
            rows: [
              AppListRow(
                title: context.l10n.profileSignOut,
                leading: const AppRowLeading.icon(AppIcons.logOut),
                trailing: AppRowTrailing.none,
                accent: true,
                onTap: _noop,
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Pressed (forced)',
          tag: GalleryTag.derived,
          child: ForcedInteractionState(
            states: const {WidgetState.pressed},
            child: Column(
              spacing: AppSpacing.s8,
              children: const [
                AppListRow(
                  title: GallerySamples.universityName,
                  subtitle: GallerySamples.cityCountry,
                  leading: AppRowLeading.logo(GallerySamples.logoImage),
                  trailing: AppRowTrailing.chevron,
                  onTap: _noop,
                ),
                AppCard(onTap: _noop, child: Text('Tappable card')),
              ],
            ),
          ),
        ),
        for (final (name, leading) in galleryLeadings)
          GallerySpecimen(
            label: 'AppListCard: leading $name x every trailing',
            child: AppListCard(rows: rowsForLeading(leading)),
          ),
        const GallerySpecimen(
          label:
              'AppCheckboxRow in an AppListCard: ticked with a tag, '
              'not ticked, disabled (006, AP.3 / AP.4)',
          tag: GalleryTag.derived,
          child: AppListCard(
            rows: [
              AppCheckboxRow(
                checked: true,
                onChanged: _noopBool,
                title: GallerySamples.mixedScriptName,
                subtitle: 'Malaysia · 5800 / year',
                leading: AppRowLeading.logo(GallerySamples.logoImage),
                tag: 'Your pick',
              ),
              AppCheckboxRow(
                checked: false,
                onChanged: _noopBool,
                title: GallerySamples.longEnglishLabel,
                subtitle: GallerySamples.longArabicLabel,
                leading: AppRowLeading.logo(GallerySamples.missingImage),
              ),
              AppCheckboxRow(
                checked: false,
                onChanged: null,
                title: GallerySamples.universityName,
                subtitle: GallerySamples.cityCountry,
                leading: AppRowLeading.logo(GallerySamples.brokenImage),
              ),
              AppCheckboxRow(
                checked: true,
                onChanged: _noopBool,
                title: GallerySamples.programmeName,
                subtitle: GallerySamples.universityName,
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'AppSwitchRow: off and on (006, C.1)',
          tag: GalleryTag.derived,
          child: Column(
            children: [
              const AppSwitchRow(
                label: 'Only show differences',
                value: false,
                onChanged: _noopBool,
              ),
              SizedBox(height: AppSpacing.s8),
              const AppSwitchRow(
                label: GallerySamples.longArabicLabel,
                value: true,
                onChanged: _noopBool,
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Awkward content: mixed script, long, missing and broken logo',
          child: AppListCard(rows: awkwardRows()),
        ),
        const GallerySpecimen(
          label: 'AppCard: normal',
          child: AppCard(child: Text(GallerySamples.programmeName)),
        ),
        const GallerySpecimen(
          label: 'AppCard: large',
          child: AppCard(
            large: true,
            child: Text(GallerySamples.longEnglishLabel),
          ),
        ),
        const GallerySpecimen(
          label: 'AppCard: tappable',
          child: AppCard(
            onTap: _noop,
            child: Text(GallerySamples.longArabicLabel),
          ),
        ),
      ],
    );
  }
}
