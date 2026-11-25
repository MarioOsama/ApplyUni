import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Sheets" section: the bottom sheets 003 adds, the
/// sign-out confirmation (A.12) and the country-code picker (A.13).
class SheetsSection extends StatelessWidget {
  /// Creates the section.
  const SheetsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Sheets';

  // A few rows in each language, enough to show the layout; the app passes
  // the full country list.
  static List<AppCountryItem<String>> _items(bool arabic) => [
    AppCountryItem(
      value: 'AF',
      name: arabic ? 'أفغانستان' : 'Afghanistan',
      dialCode: '+93',
    ),
    AppCountryItem(
      value: 'AL',
      name: arabic ? 'ألبانيا' : 'Albania',
      dialCode: '+355',
    ),
    AppCountryItem(
      value: 'EG',
      name: arabic ? 'مصر' : 'Egypt',
      dialCode: '+20',
    ),
    AppCountryItem(
      value: 'GS',
      name: arabic
          ? 'جورجيا الجنوبية وجزر ساندويتش الجنوبية'
          : 'South Georgia & South Sandwich Islands',
      dialCode: '+500',
    ),
    AppCountryItem(
      value: 'AE',
      name: arabic ? 'الإمارات العربية المتحدة' : 'United Arab Emirates',
      dialCode: '+971',
    ),
  ];

  // Names only, as the application form's Country sheet draws them.
  static List<AppCountryItem<String>> _names(bool arabic) => [
    AppCountryItem(value: 'EG', name: arabic ? 'مصر' : 'Egypt'),
    AppCountryItem(
      value: 'SA',
      name: arabic ? 'المملكة العربية السعودية' : 'Saudi Arabia',
    ),
    AppCountryItem(
      value: 'AE',
      name: arabic ? 'الإمارات العربية المتحدة' : 'United Arab Emirates',
    ),
  ];

  // The preview's share of the screen: enough for the title, the search,
  // the selected row and a few countries.
  static const double _previewHeightFactor = 0.6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final items = _items(arabic);
    final sheet = AppCountryCodeSheet<String>(
      title: l10n.countrySheetTitle,
      searchHint: l10n.countrySheetSearchHint,
      selectedLabel: l10n.countrySheetSelected,
      allLabel: l10n.countrySheetAll,
      noResultsTitle: l10n.countrySheetNoResultsTitle,
      noResultsBody: l10n.countrySheetNoResults,
      items: items,
      selected: 'EG',
      search: (query) => _search(items, query),
    );
    final names = _names(arabic);
    AppCountryCodeSheet<String> namesSheet(AppCountrySheetStatus status) =>
        AppCountryCodeSheet<String>(
          title: l10n.applyCountrySheetTitle,
          searchHint: l10n.applyCountrySearchHint,
          selectedLabel: l10n.countrySheetSelected,
          allLabel: l10n.countrySheetAll,
          noResultsTitle: l10n.countrySheetNoResultsTitle,
          noResultsBody: l10n.countrySheetNoResults,
          items: names,
          selected: 'EG',
          search: (query) => _search(names, query),
          status: status,
        );
    final confirm = AppConfirmSheet(
      icon: AppIcons.logOut,
      title: l10n.signOutSheetTitle,
      body: l10n.signOutSheetBody,
      confirmLabel: l10n.signOutConfirm,
      cancelLabel: l10n.signOutCancel,
    );
    final threeActions = AppConfirmSheet(
      icon: AppIcons.ban,
      title: l10n.documentsCameraOffTitle,
      body: l10n.documentsCameraOffPassportBody,
      confirmLabel: l10n.documentsOpenSettings,
      cancelLabel: l10n.documentsChooseFileInstead,
      secondaryLabel: l10n.documentsNotNow,
    );
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          // A still, like the country sheet below: its buttons would pop the
          // gallery. The button after it opens the real one.
          label: 'AppConfirmSheet, sign out (preview)',
          child: _still(confirm),
        ),
        GallerySpecimen(
          // Spec 006's options, in AP.2's texts: a bold part of the body and
          // a list under it.
          label: 'AppConfirmSheet, with emphasis and details (preview)',
          child: _still(
            AppConfirmSheet(
              icon: AppIcons.repeat,
              title: l10n.applySwitchTitle('Diploma in Business Admin'),
              body:
                  '${l10n.applySwitchCurrent(3, 'Diploma in Accounting')} '
                  '${l10n.applySwitchRemoved(2, 'Diploma in Business Admin')}',
              emphasis: 'Diploma in Accounting',
              details: AppListCard(
                rows: [
                  AppListRow(
                    leading: AppRowLeading.none,
                    title: 'APU',
                    trailing: AppRowTrailing.badge(l10n.applySwitchKept),
                  ),
                  AppListRow(
                    leading: AppRowLeading.none,
                    title: 'MAHSA University',
                    trailing: AppRowTrailing.badge(l10n.applySwitchRemovedTag),
                  ),
                ],
              ),
              confirmLabel: l10n.applySwitchConfirm,
              cancelLabel: l10n.applySwitchKeep('Diploma in Accounting'),
            ),
          ),
        ),
        GallerySpecimen(
          // Spec 007's D.7: a third, text-only action under the cancel button.
          label: 'AppConfirmSheet, with a third action (preview)',
          tag: GalleryTag.derived,
          child: _still(threeActions),
        ),
        GallerySpecimen(
          label: 'AppConfirmSheet, as a modal (returns true, false or null)',
          child: AppButton.outline(
            label: 'Open the sign-out sheet',
            onPressed: () => showAppConfirmSheet(
              context,
              icon: confirm.icon,
              title: confirm.title,
              body: confirm.body,
              confirmLabel: confirm.confirmLabel,
              cancelLabel: confirm.cancelLabel,
            ),
          ),
        ),
        GallerySpecimen(
          label:
              'AppConfirmSheet, three actions, as a modal (returns an '
              'AppConfirmChoice or null)',
          tag: GalleryTag.derived,
          child: AppButton.outline(
            label: 'Open the camera-off sheet',
            onPressed: () => showAppConfirmChoiceSheet(
              context,
              icon: threeActions.icon,
              title: threeActions.title,
              body: threeActions.body,
              confirmLabel: threeActions.confirmLabel,
              cancelLabel: threeActions.cancelLabel,
              secondaryLabel: l10n.documentsNotNow,
            ),
          ),
        ),
        GallerySpecimen(
          // A still: the sheet's list would catch the gallery's drags, and
          // its close button would pop the gallery. The button below opens
          // the real one.
          label: 'AppCountryCodeSheet, Egypt selected (preview)',
          child: _tall(context, _still(sheet)),
        ),
        GallerySpecimen(
          label: 'AppCountryCodeSheet, names only (preview)',
          child: _tall(context, _still(namesSheet(_ready))),
        ),
        GallerySpecimen(
          label: 'AppCountryCodeSheet, loading (preview)',
          child: _tall(
            context,
            _still(namesSheet(const AppCountrySheetStatus.loading())),
          ),
        ),
        GallerySpecimen(
          label: 'AppCountryCodeSheet, error with Try again (preview)',
          child: _tall(
            context,
            _still(
              namesSheet(
                AppCountrySheetStatus.error(
                  title: l10n.applyCountriesLoadError,
                  body: l10n.errorUnknown,
                  retryLabel: l10n.catalogueTryAgain,
                  onRetry: () {},
                ),
              ),
            ),
          ),
        ),
        GallerySpecimen(
          label: 'AppCountryCodeSheet, offline (preview)',
          child: _tall(
            context,
            _still(
              namesSheet(
                AppCountrySheetStatus.offline(
                  title: l10n.offlineBanner,
                  body: l10n.errorNetwork,
                  retryLabel: l10n.catalogueTryAgain,
                  onRetry: () {},
                ),
              ),
            ),
          ),
        ),
        GallerySpecimen(
          label: 'AppCountryCodeSheet, as a modal (search and pick work)',
          child: AppButton.outline(
            label: 'Open the country code sheet',
            onPressed: () => showAppCountryCodeSheet<String>(
              context,
              title: sheet.title,
              searchHint: sheet.searchHint,
              selectedLabel: sheet.selectedLabel,
              allLabel: sheet.allLabel,
              noResultsTitle: sheet.noResultsTitle,
              noResultsBody: sheet.noResultsBody,
              items: items,
              selected: 'EG',
              search: sheet.search,
            ),
          ),
        ),
      ],
    );
  }

  static const AppCountrySheetStatus _ready = AppCountrySheetStatus.ready();

  static Widget _tall(BuildContext context, Widget sheet) => SizedBox(
    height: MediaQuery.sizeOf(context).height * _previewHeightFactor,
    child: sheet,
  );

  /// [sheet] as it looks open, but inert and silent: a preview in the
  /// gallery's scroll view, not a control.
  static Widget _still(Widget sheet) => IgnorePointer(
    child: ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
        child: ColoredBox(color: AppColors.white, child: sheet),
      ),
    ),
  );

  static List<AppCountryItem<String>> _search(
    List<AppCountryItem<String>> items,
    String query,
  ) => [
    for (final item in items)
      if (item.name.toLowerCase().contains(query.toLowerCase()) ||
          (item.dialCode?.contains(query) ?? false))
        item,
  ];
}
