import 'package:apply_uni_app/app/dev/apply/apply_preview_entries_flow.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_entries_pick.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_entries_start.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';

/// One Apply screens entry (spec 006, T079): the real screen, in the state
/// Maro reviews (T085), over stubs. Labels are English: the page is never
/// user-facing (research R15 of spec 002).
final class ApplyPreviewEntry {
  /// Creates an entry; the defaults are a signed-in student with nothing
  /// selected, on a working connection.
  const ApplyPreviewEntry(
    this.title,
    this.subtitle, {
    required this.screen,
    this.picked = 0,
    this.programmeId = 201,
    this.universityId = 1,
    this.offerings = ApplyPreviewOfferings.ok,
    this.offline = false,
    this.send = ApplyPreviewSend.ok,
    this.past = ApplyPreviewPast.none,
    this.countries = ApplyPreviewCountries.ok,
    this.form = ApplyPreviewForm.account,
    this.opening = ApplyPreviewOpening.none,
    this.guest = false,
    this.documents = ApplyPreviewDocuments.complete,
    this.programmeGone = false,
  });

  /// The frame and state, such as "AP.4 Pick universities, limit".
  final String title;

  /// What shows, in a few words.
  final String subtitle;

  /// The screen it opens.
  final ApplyPreviewScreen screen;

  /// How many universities are already picked for Computer Science (the
  /// first ones, started at the first); 0 for no selection.
  final int picked;

  /// The programme P.1 shows (AP.1, AP.2).
  final int programmeId;

  /// The university U.7 shows (AP.5).
  final int universityId;

  /// How the search for universities answers.
  final ApplyPreviewOfferings offerings;

  /// Whether the phone is offline.
  final bool offline;

  /// How the send answers.
  final ApplyPreviewSend send;

  /// What the student's past applications hold.
  final ApplyPreviewPast past;

  /// How the server's list of countries answers.
  final ApplyPreviewCountries countries;

  /// What the form starts with.
  final ApplyPreviewForm form;

  /// What the entry does by itself once its screen has loaded.
  final ApplyPreviewOpening opening;

  /// Whether the session is a guest's: Continue asks to sign in (G.3).
  final bool guest;

  /// What the student's documents check answers on Review (spec 007 US10).
  final ApplyPreviewDocuments documents;

  /// Whether the catalogue no longer has the selected programme: Review
  /// shows the notice and leaves for Explore (FR-034).
  final bool programmeGone;

  /// Whether the entry keeps animating (placeholders, a spinner), so it
  /// never settles.
  bool get animates =>
      offerings == ApplyPreviewOfferings.loading ||
      send == ApplyPreviewSend.hang ||
      (opening == ApplyPreviewOpening.countrySheet &&
          countries == ApplyPreviewCountries.loading);

  /// Whether the phone's back can't leave the entry (Review is locked
  /// while it sends).
  bool get locksBack => send == ApplyPreviewSend.hang;

  /// Every entry, in review order: AP.1 – AP.13.
  static const List<ApplyPreviewEntry> all = [
    ...applyStartEntries,
    ...applyPickEntries,
    ...applyFlowEntries,
  ];
}
