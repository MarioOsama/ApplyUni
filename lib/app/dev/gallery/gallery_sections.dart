import 'package:apply_uni_app/app/dev/gallery/sections/account_prompt_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/banners_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/bars_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/buttons_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/chips_badges_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/deviations_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/fields_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/file_rows_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/foundations_colors_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/foundations_icons_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/foundations_scales_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/foundations_type_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/nav_bars_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/notifications_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/picker_sheet_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/rows_cards_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/search_field_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/sheets_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/states_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/tiles_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/tracker_section.dart';
import 'package:flutter/widgets.dart';

/// One gallery section: its title and a builder for its widget.
typedef GalleryEntry = ({String title, Widget Function() build});

/// The gallery's sections in display order, the single list that
/// `GalleryPage` and the tests both read.
///
/// Each title matches the `GallerySection.title` its widget renders; the
/// per-section smoke test uses it as the test name (see
/// `gallery_sections_test.dart`). Builders, not instances, so the page
/// can create them lazily.
final List<GalleryEntry> gallerySections = [
  (
    title: FoundationsColorsSection.sectionTitle,
    build: FoundationsColorsSection.new,
  ),
  (
    title: FoundationsTypeSection.sectionTitle,
    build: FoundationsTypeSection.new,
  ),
  (
    title: FoundationsScalesSection.sectionTitle,
    build: FoundationsScalesSection.new,
  ),
  (
    title: FoundationsIconsSection.sectionTitle,
    build: FoundationsIconsSection.new,
  ),
  (title: ButtonsSection.sectionTitle, build: ButtonsSection.new),
  (title: FieldsSection.sectionTitle, build: FieldsSection.new),
  (title: SearchFieldSection.sectionTitle, build: SearchFieldSection.new),
  (title: ChipsBadgesSection.sectionTitle, build: ChipsBadgesSection.new),
  (title: BannersSection.sectionTitle, build: BannersSection.new),
  (title: RowsCardsSection.sectionTitle, build: RowsCardsSection.new),
  (title: FileRowsSection.sectionTitle, build: FileRowsSection.new),
  (title: TilesSection.sectionTitle, build: TilesSection.new),
  (title: TrackerSection.sectionTitle, build: TrackerSection.new),
  (title: NotificationsSection.sectionTitle, build: NotificationsSection.new),
  (title: StatesSection.sectionTitle, build: StatesSection.new),
  (title: NavBarsSection.sectionTitle, build: NavBarsSection.new),
  (title: BarsSection.sectionTitle, build: BarsSection.new),
  (title: SheetsSection.sectionTitle, build: SheetsSection.new),
  (title: PickerSheetSection.sectionTitle, build: PickerSheetSection.new),
  (
    title: AccountPromptSection.sectionTitle,
    build: AccountPromptSection.new,
  ),
  (title: DeviationsSection.sectionTitle, build: DeviationsSection.new),
];
