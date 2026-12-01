import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Picker sheet" section: [AppPickerSheet] as spec 005 uses
/// it, the language sheet (G.8) and the level sheet drawn after it (U.7),
/// and spec 007's upload sheets (D.2, D.3), which add an icon per row and
/// disabled rows.
class PickerSheetSection extends StatelessWidget {
  /// Creates the section.
  const PickerSheetSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Picker sheet';

  // The dev catalogue's levels in study order, enough to show a list that
  // scrolls at text scale 1.3.
  static const List<String> _levels = [
    'Certificate',
    'Foundation',
    'Diploma',
    'Bachelor',
    'Masters',
    'Phd',
    'Doctor',
  ];

  // "All levels" needs a value of its own: a null would read as a
  // dismissal.
  static const String _allLevels = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languages = [
      AppPickerItem(label: l10n.languageEnglish, value: 'en'),
      AppPickerItem(label: l10n.languageArabic, value: 'ar'),
    ];
    final levels = [
      AppPickerItem(label: l10n.levelAll, value: _allLevels),
      for (final level in _levels) AppPickerItem(label: level, value: level),
    ];
    // D.2's choices: an icon each. While one type is uploading, it is
    // disabled and says why (the app disables only the sheet's busy rows).
    final types = [
      AppPickerItem(
        label: l10n.documentsPassport,
        subLabel: l10n.documentsPassportHint,
        value: 'passport',
        icon: AppIcons.fileCheck,
      ),
      AppPickerItem(
        label: l10n.documentsAttachment,
        subLabel: l10n.documentsAttachmentHint,
        value: 'attachment',
        icon: AppIcons.folder,
      ),
    ];
    final typesBusy = [
      AppPickerItem(
        label: l10n.documentsPassport,
        subLabel: l10n.documentsUploading,
        value: 'passport',
        icon: AppIcons.fileCheck,
        enabled: false,
      ),
      types.last,
    ];
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          // A still: its rows would pop the gallery. The button opens the
          // real one.
          label: 'language (G.8), English selected (preview)',
          child: _still(
            AppPickerSheet<String>(
              title: l10n.languageRowLabel,
              message: l10n.languageSheetBody,
              items: languages,
              selected: 'en',
            ),
          ),
        ),
        GallerySpecimen(
          label: 'language, as a modal (returns the value or null)',
          child: AppButton.outline(
            label: 'Open the language sheet',
            onPressed: () => showAppPickerSheet<String>(
              context,
              title: l10n.languageRowLabel,
              message: l10n.languageSheetBody,
              items: languages,
              selected: 'en',
              closeLabel: l10n.actionClose,
            ),
          ),
        ),
        GallerySpecimen(
          label: 'levels (U.7), as a modal: All levels and 7 levels',
          tag: GalleryTag.derived,
          child: AppButton.outline(
            label: 'Open the level sheet',
            onPressed: () => showAppPickerSheet<String>(
              context,
              title: l10n.levelSheetTitle,
              items: levels,
              selected: 'Diploma',
              closeLabel: l10n.actionClose,
            ),
          ),
        ),
        GallerySpecimen(
          // A still, like the language sheet above.
          label: 'upload type (D.2): an icon and a chevron per row (preview)',
          tag: GalleryTag.derived,
          child: _still(
            AppPickerSheet<String>(
              title: l10n.documentsPickTypeTitle,
              items: types,
              selected: null,
            ),
          ),
        ),
        GallerySpecimen(
          label: 'upload type, Passport disabled while it uploads (preview)',
          tag: GalleryTag.derived,
          child: _still(
            AppPickerSheet<String>(
              title: l10n.documentsPickTypeTitle,
              items: typesBusy,
              selected: null,
            ),
          ),
        ),
        GallerySpecimen(
          label: 'upload type, as a modal (the disabled row takes no taps)',
          tag: GalleryTag.derived,
          child: AppButton.outline(
            label: 'Open the upload type sheet',
            onPressed: () => showAppPickerSheet<String>(
              context,
              title: l10n.documentsPickTypeTitle,
              items: typesBusy,
              selected: null,
              closeLabel: l10n.actionClose,
            ),
          ),
        ),
      ],
    );
  }

  /// [sheet] as it looks open, but inert and silent.
  static Widget _still(Widget sheet) => IgnorePointer(
    child: ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
        child: ColoredBox(color: AppColors.white, child: sheet),
      ),
    ),
  );
}
