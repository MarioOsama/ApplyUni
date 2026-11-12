import 'package:apply_uni_app/app/dev/gallery/gallery_samples.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The gallery's "Buttons" section.
class ButtonsSection extends StatelessWidget {
  /// Creates the section.
  const ButtonsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Buttons';

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: sectionTitle,
      children: [
        for (final (name, build) in _variants)
          GallerySpecimen(
            label: '$name: full width, with and without icon',
            child: Column(
              spacing: AppSpacing.s8,
              children: [
                build(
                  label: 'Apply now',
                  icon: AppIcons.send,
                  onPressed: _noop,
                ),
                build(label: 'Apply now', onPressed: _noop),
              ],
            ),
          ),
        for (final (name, build) in _variants)
          GallerySpecimen(
            label: '$name: content width, with and without icon',
            child: Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                build(
                  label: 'Apply now',
                  icon: AppIcons.send,
                  onPressed: _noop,
                  expand: false,
                ),
                build(label: 'Apply now', onPressed: _noop, expand: false),
              ],
            ),
          ),
        GallerySpecimen(
          label: 'AppIconButton: outlined and floating',
          child: Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s8,
            children: const [
              AppIconButton.outlined(
                icon: AppIcons.heart,
                semanticLabel: 'Save',
                onPressed: _noop,
              ),
              AppIconButton.floating(
                icon: AppIcons.share,
                semanticLabel: 'Share',
                onPressed: _noop,
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'AppBareIconButton: enabled and disabled (006: Saved row F.1)',
          child: Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s8,
            children: const [
              AppBareIconButton(
                icon: AppIcons.heart,
                color: AppColors.raspberry,
                label: 'Remove from Saved',
                onPressed: _noop,
              ),
              AppBareIconButton(
                icon: AppIcons.heart,
                color: AppColors.raspberry,
                label: 'Remove from Saved',
                onPressed: null,
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label:
              'AppIconButton: toggles off and on (006: heart F.7, compare C.4)',
          tag: GalleryTag.derived,
          child: Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s8,
            children: [
              const AppIconButton.outlined(
                icon: AppIcons.heart,
                semanticLabel: 'Save',
                onPressed: _noop,
                selected: false,
              ),
              const AppIconButton.outlined(
                icon: AppIcons.heart,
                semanticLabel: 'Remove from Saved',
                onPressed: _noop,
                selected: true,
              ),
              AppIconButton.floating(
                icon: AppIcons.columns3,
                semanticLabel: 'Add to compare',
                iconSize: AppIconSizes.row,
                onPressed: _noop,
                selected: false,
              ),
              AppIconButton.floating(
                icon: AppIcons.columns3,
                semanticLabel: 'Remove from compare',
                iconSize: AppIconSizes.row,
                onPressed: _noop,
                selected: true,
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Pressed (forced)',
          tag: GalleryTag.derived,
          child: ForcedInteractionState(
            states: const {WidgetState.pressed},
            child: _allControls(),
          ),
        ),
        GallerySpecimen(
          label: 'Focused (forced)',
          tag: GalleryTag.derived,
          child: ForcedInteractionState(
            states: const {WidgetState.focused},
            child: _allControls(),
          ),
        ),
        GallerySpecimen(
          label: 'Disabled (null callback)',
          tag: GalleryTag.derived,
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final (_, build) in _variants)
                build(label: 'Apply now', expand: false),
              const AppIconButton.outlined(
                icon: AppIcons.heart,
                semanticLabel: 'Save',
              ),
              const AppIconButton.floating(
                icon: AppIcons.share,
                semanticLabel: 'Share',
              ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Loading',
          tag: GalleryTag.derived,
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final (_, build) in _variants)
                build(
                  label: 'Apply now',
                  onPressed: _noop,
                  isLoading: true,
                  expand: false,
                ),
            ],
          ),
        ),
        GallerySpecimen(
          label: 'Long Arabic label, full width',
          child: Column(
            spacing: AppSpacing.s8,
            children: [
              for (final (_, build) in _variants)
                build(label: GallerySamples.longArabicLabel, onPressed: _noop),
            ],
          ),
        ),
        const GallerySpecimen(
          label: 'Mixed-script label, with icon',
          child: AppButton.primary(
            label: GallerySamples.mixedScriptName,
            icon: AppIcons.send,
            onPressed: _noop,
          ),
        ),
        // 003: the auth screens' text links (A.3, A.5).
        const GallerySpecimen(
          label: 'Text link',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppTextLink(label: 'Forgot password?', onTap: _noop),
          ),
        ),
        // 005: U.7's level selector, opening the level sheet.
        const GallerySpecimen(
          label: 'Dropdown (U.7 level selector)',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppDropdownButton(
              label: 'Diploma',
              semanticLabel: 'Programme level: Diploma',
              onPressed: _noop,
            ),
          ),
        ),
      ],
    );
  }

  /// Every control once, so a forced state shows on all of them.
  static Widget _allControls() {
    return Wrap(
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (_, build) in _variants)
          build(label: 'Apply now', onPressed: _noop, expand: false),
        const AppIconButton.outlined(
          icon: AppIcons.heart,
          semanticLabel: 'Save',
          onPressed: _noop,
        ),
        const AppIconButton.floating(
          icon: AppIcons.share,
          semanticLabel: 'Share',
          onPressed: _noop,
        ),
      ],
    );
  }
}

/// Builds one button variant, so every specimen loops over the same four.
// ignore: avoid_private_typedef_functions
typedef _Build =
    Widget Function({
      required String label,
      IconData? icon,
      VoidCallback? onPressed,
      bool isLoading,
      bool expand,
    });

final List<(String, _Build)> _variants = [
  (
    'primary',
    ({
      required label,
      icon,
      onPressed,
      isLoading = false,
      expand = true,
    }) => AppButton.primary(
      label: label,
      icon: icon,
      onPressed: onPressed,
      isLoading: isLoading,
      expand: expand,
    ),
  ),
  (
    'navy',
    ({
      required label,
      icon,
      onPressed,
      isLoading = false,
      expand = true,
    }) => AppButton.navy(
      label: label,
      icon: icon,
      onPressed: onPressed,
      isLoading: isLoading,
      expand: expand,
    ),
  ),
  (
    'outline',
    ({
      required label,
      icon,
      onPressed,
      isLoading = false,
      expand = true,
    }) => AppButton.outline(
      label: label,
      icon: icon,
      onPressed: onPressed,
      isLoading: isLoading,
      expand: expand,
    ),
  ),
  (
    'text',
    ({
      required label,
      icon,
      onPressed,
      isLoading = false,
      expand = true,
    }) => AppButton.text(
      label: label,
      icon: icon,
      onPressed: onPressed,
      isLoading: isLoading,
      expand: expand,
    ),
  ),
];
