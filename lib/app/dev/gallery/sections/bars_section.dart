import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Tab and action bars" section.
class BarsSection extends StatelessWidget {
  /// Creates the section.
  const BarsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Tab and action bars';

  // Room for a page line above the bar in the shell specimen.
  static const double _shellHeight = 160;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      for (final tab in AppTab.values)
        AppTabItem(icon: tab.icon, label: tab.label(l10n)),
    ];
    return GallerySection(
      title: sectionTitle,
      children: [
        for (var i = 0; i < items.length; i++)
          GallerySpecimen(
            label: 'AppTabBar, ${AppTab.values[i].name} active',
            child: _Bottom(
              AppTabBar(currentIndex: i, onTap: (_) {}, items: items),
            ),
          ),
        GallerySpecimen(
          label: 'AppTabBar, inactive tab pressed',
          tag: GalleryTag.derived,
          child: _Bottom(
            ForcedInteractionState(
              states: const {WidgetState.pressed},
              child: AppTabBar(currentIndex: 0, onTap: (_) {}, items: items),
            ),
          ),
        ),
        for (final variant in _Variant.values)
          for (final save in const [true, false])
            for (final secondary in const [true, false])
              for (final caption in const [true, false])
                GallerySpecimen(
                  label:
                      'AppActionBar.${variant.name}, '
                      'save ${save ? 'on' : 'off'}, '
                      'secondary ${secondary ? 'on' : 'off'}, '
                      'caption ${caption ? 'on' : 'off'}',
                  child: _Bottom(
                    variant.build(
                      onSave: save ? () {} : null,
                      secondary: secondary,
                      caption: caption,
                    ),
                  ),
                ),
        // Spec 006: F.2's "Compare 2 programmes" with its icon.
        GallerySpecimen(
          label: 'AppActionBar.primary, icon',
          child: _Bottom(
            AppActionBar.primary(
              label: 'Compare 2 programmes',
              icon: AppIcons.columns3,
              onPressed: () {},
            ),
          ),
        ),
        const GallerySpecimen(
          label: 'AppActionBar.primary, icon, loading',
          child: _Bottom(
            AppActionBar.primary(
              label: 'Compare 2 programmes',
              icon: AppIcons.columns3,
              isLoading: true,
            ),
          ),
        ),
        // Spec 006: F.2 hides the tab bar and the shell hosts the Compare bar
        // in its place, in the same bottom slot.
        GallerySpecimen(
          label: 'AppShellScaffold.bottomBuilder, Compare bar in place of tabs',
          child: SizedBox(
            height: _shellHeight,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: AppShellScaffold(
                currentIndex: AppTab.saved.index,
                onTabSelected: (_) {},
                tabs: items,
                bottomBuilder: (context, _) => AppActionBar.primary(
                  label: 'Compare 2 programmes',
                  icon: AppIcons.columns3,
                  onPressed: () {},
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _Variant {
  primary,
  navy,
  contact;

  Widget build({
    required VoidCallback? onSave,
    required bool secondary,
    required bool caption,
  }) {
    final label = switch (this) {
      _Variant.contact => 'Contact us',
      _ => 'Apply now',
    };
    final secondaryLabel = secondary ? 'Compare' : null;
    final onSecondary = secondary ? () {} : null;
    final captionText = caption ? 'Free to apply, no hidden fees' : null;
    return switch (this) {
      _Variant.primary => AppActionBar.primary(
        label: label,
        onPressed: () {},
        onSave: onSave,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
        caption: captionText,
      ),
      _Variant.navy => AppActionBar.navy(
        label: label,
        onPressed: () {},
        onSave: onSave,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
        caption: captionText,
      ),
      _Variant.contact => AppActionBar.contact(
        label: label,
        onPressed: () {},
        onSave: onSave,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
        caption: captionText,
      ),
    };
  }
}

/// Shows one bottom bar as a specimen. The bars pad themselves by the
/// home-indicator inset, so it is removed to keep each specimen the bar.
class _Bottom extends StatelessWidget {
  const _Bottom(this.bar);

  final Widget bar;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: bar,
    );
  }
}
