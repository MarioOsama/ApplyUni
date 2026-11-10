import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_samples.dart';

/// The states the Catalogue screens open (spec 005, T074), for T075's
/// review without the server. Labels are English: the page is never
/// user-facing (research R15 of spec 002).
enum CataloguePreviewEntry {
  /// U.1.
  explore('U.1 Explore', 'Levels, fields and universities'),

  /// U.8.
  exploreLoading(
    'U.8 Explore loading',
    'The placeholders',
    reply: PreviewReply.loading,
  ),

  /// U.9, offline.
  exploreOffline('U.9 Explore offline', 'No connection', offline: true),

  /// U.9, error.
  exploreError(
    'U.9 Explore error',
    'The server failed',
    reply: PreviewReply.error,
  ),

  /// U.4.
  universities(
    'U.4 Universities',
    'Every university',
    screen: PreviewScreen.universities,
  ),

  /// U.5.
  searchResults(
    'U.5 Search results',
    '"apu" found, the others under it',
    screen: PreviewScreen.universities,
    query: 'apu',
  ),

  /// U.6.
  searchNoResults(
    'U.6 Search no results',
    '"oxford" not found',
    screen: PreviewScreen.universities,
    query: 'oxford',
  ),

  /// U.11.
  emptyCatalogue(
    'U.11 Empty catalogue',
    'No universities at all',
    screen: PreviewScreen.universities,
    reply: PreviewReply.empty,
  ),

  /// U.4 loading.
  universitiesLoading(
    'U.4 Universities loading',
    'The placeholders',
    screen: PreviewScreen.universities,
    reply: PreviewReply.loading,
  ),

  /// U.4 error.
  universitiesError(
    'U.4 Universities error',
    'The server failed',
    screen: PreviewScreen.universities,
    reply: PreviewReply.error,
  ),

  /// U.4 offline.
  universitiesOffline(
    'U.4 Universities offline',
    'No connection',
    screen: PreviewScreen.universities,
    offline: true,
  ),

  /// U.2.
  field(
    'U.2 Field results',
    'Computing, every level; "+ more" on APU',
    screen: PreviewScreen.field,
  ),

  /// U.3.
  fieldNoResults(
    'U.3 Field no results',
    'Computing at Master',
    screen: PreviewScreen.field,
    levelId: CataloguePreviewSamples.emptyLevelId,
  ),

  /// U.2 loading.
  fieldLoading(
    'U.2 Field loading',
    'The placeholders',
    screen: PreviewScreen.field,
    reply: PreviewReply.loading,
  ),

  /// U.12.
  fieldError(
    'U.12 Field error',
    'The server failed',
    screen: PreviewScreen.field,
    reply: PreviewReply.error,
  ),

  /// U.13.
  fieldOffline(
    'U.13 Field offline',
    'No connection',
    screen: PreviewScreen.field,
    offline: true,
  ),

  /// U.17 (no frame: token-drawn, Maro 2026-11-09).
  fields(
    'U.17 All fields',
    'Every field, on Diploma',
    screen: PreviewScreen.fields,
    levelId: 6,
  ),

  /// U.17 with no fields.
  fieldsEmpty(
    'U.17 All fields empty',
    'No fields at all',
    screen: PreviewScreen.fields,
    reply: PreviewReply.empty,
  ),

  /// U.17 loading.
  fieldsLoading(
    'U.17 All fields loading',
    'The placeholders',
    screen: PreviewScreen.fields,
    reply: PreviewReply.loading,
  ),

  /// U.17 error.
  fieldsError(
    'U.17 All fields error',
    'The server failed',
    screen: PreviewScreen.fields,
    reply: PreviewReply.error,
  ),

  /// U.17 offline.
  fieldsOffline(
    'U.17 All fields offline',
    'No connection',
    screen: PreviewScreen.fields,
    offline: true,
  ),

  /// U.7.
  university(
    'U.7 University',
    'APU with its programmes',
    screen: PreviewScreen.university,
  ),

  /// U.7 with only a name.
  universityBare(
    'U.7 University, name only',
    'UCSI: no location, counts or about',
    screen: PreviewScreen.university,
    id: 3,
  ),

  /// U.7's level sheet.
  levelSheet(
    'U.7 Level sheet',
    'Token-drawn, over APU',
    screen: PreviewScreen.university,
    sheet: PreviewSheet.level,
  ),

  /// U.14.
  universityLoading(
    'U.14 University loading',
    'The placeholders',
    screen: PreviewScreen.university,
    reply: PreviewReply.loading,
  ),

  /// U.15.
  universityError(
    'U.15 University error',
    'The server failed',
    screen: PreviewScreen.university,
    reply: PreviewReply.error,
  ),

  /// U.16.
  universityOffline(
    'U.16 University offline',
    'No connection',
    screen: PreviewScreen.university,
    offline: true,
  ),

  /// U.10.
  universityNotFound(
    'U.10 University not found',
    'An id no university has',
    screen: PreviewScreen.university,
    id: CataloguePreviewSamples.missingUniversityId,
  ),

  /// P.2.
  programmes(
    'P.2 Programmes at a university',
    "APU's programmes",
    screen: PreviewScreen.programmes,
  ),

  /// P.3.
  programmesNone(
    'P.3 None at this level',
    'APU, then Master picked',
    screen: PreviewScreen.programmes,
    pickedLevelId: CataloguePreviewSamples.emptyLevelId,
  ),

  /// P.7.
  programmesLoading(
    'P.7 Programmes loading',
    'The placeholders',
    screen: PreviewScreen.programmes,
    reply: PreviewReply.loading,
  ),

  /// P.8.
  programmesError(
    'P.8 Programmes error',
    'The server failed',
    screen: PreviewScreen.programmes,
    reply: PreviewReply.error,
  ),

  /// P.9.
  programmesOffline(
    'P.9 Programmes offline',
    'No connection',
    screen: PreviewScreen.programmes,
    offline: true,
  ),

  /// P.1.
  programme(
    'P.1 Programme',
    'Only the parts every programme has',
    screen: PreviewScreen.programme,
    id: 102,
  ),

  /// P.10.
  programmeFull(
    'P.10 Programme, every part',
    'Fee, scholarship, intakes, duration, study mode, about',
    screen: PreviewScreen.programme,
    id: 101,
  ),

  /// P.1 with a university that isn't in the list.
  programmeUnlisted(
    'P.1 Unlisted university',
    'No university card to open',
    screen: PreviewScreen.programme,
    id: 103,
  ),

  /// P.5.
  programmeLoading(
    'P.5 Programme loading',
    'The placeholders',
    screen: PreviewScreen.programme,
    reply: PreviewReply.loading,
  ),

  /// P.1, error.
  programmeError(
    'P.1 Programme error',
    'The server failed',
    screen: PreviewScreen.programme,
    reply: PreviewReply.error,
  ),

  /// P.1 offline.
  programmeOffline(
    'P.1 Programme offline',
    'No connection',
    screen: PreviewScreen.programme,
    offline: true,
  ),

  /// P.1's not found.
  programmeNotFound(
    'P.1 Programme not found',
    'An id no programme has',
    screen: PreviewScreen.programme,
    id: CataloguePreviewSamples.missingProgrammeId,
  ),

  /// G.3.
  accountSheet(
    'G.3 Sign in to apply',
    "A guest's Apply on P.10",
    screen: PreviewScreen.programme,
    id: 101,
    sheet: PreviewSheet.account,
  ),

  /// P.6.
  apply(
    'P.6 Apply placeholder',
    'Signed in, for P.10',
    screen: PreviewScreen.apply,
    id: 101,
  );

  const CataloguePreviewEntry(
    this.title,
    this.subtitle, {
    this.screen = PreviewScreen.explore,
    this.reply = PreviewReply.ok,
    this.offline = false,
    this.id = 1,
    this.levelId,
    this.query,
    this.pickedLevelId,
    this.sheet = PreviewSheet.none,
  });

  /// The row's title.
  final String title;

  /// The row's subtitle.
  final String subtitle;

  /// The screen it opens.
  final PreviewScreen screen;

  /// How the stub catalogue answers.
  final PreviewReply reply;

  /// Whether the device reads as offline.
  final bool offline;

  /// The university or programme id the screen opens with: field entries
  /// open Computing whatever this says.
  final int id;

  /// The level the screen opens with, or null for every level.
  final int? levelId;

  /// The search typed before U.4 shows, or null.
  final String? query;

  /// The level picked on P.2 once it has loaded, or null: opened at a
  /// level with none, P.2 falls back to every level instead.
  final int? pickedLevelId;

  /// The sheet opened over the screen once it has loaded.
  final PreviewSheet sheet;
}
