import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:flutter/foundation.dart';

/// The screen a Saved or Compare preview entry opens (spec 006, T079).
enum PreviewHome {
  /// The Saved tab (F.1 – F.6), with the shell's bottom slot.
  saved,

  /// P.1, where the heart (F.7 – F.9) and the compare button (C.4, C.5)
  /// live.
  programme,

  /// The comparison (C.1 – C.3, C.6).
  compare,
}

/// How the stub `GET Wishlist` answers.
enum PreviewList {
  /// With the saved programmes.
  ok,

  /// Never: the Saved tab stays on its placeholders (F.4).
  loading,

  /// With nothing saved (F.3).
  empty,

  /// With a server error (F.5).
  error,

  /// With a lost connection (F.6).
  offline,

  /// With the list once, then a server error: a pull to refresh fails.
  refreshFails,
}

/// How the stub `POST` or `DELETE Wishlist/{id}` answers.
enum PreviewWrite {
  /// It goes through.
  ok,

  /// With a server error: the change is rolled back (F.8).
  fail,

  /// Never: the row stays pending.
  hang,

  /// With "Program not found.": the programme left the catalogue (save
  /// only).
  gone,
}

/// Something an entry does once its screen has loaded, as a tap would.
enum PreviewAction {
  /// Nothing: the screen waits for the reviewer.
  none,

  /// F.1: removes the first row, which shows "Removed from Saved · Undo".
  removeFirst,

  /// F.1: saves one more programme, whose answer never comes.
  saveExtra,

  /// F.2: starts picking and ticks [PreviewScenario.picks].
  pick,

  /// F.2: ticks the picks and presses "Compare".
  pickAndCompare,

  /// P.1: taps the heart.
  tapHeart,

  /// P.1: taps the compare button.
  tapCompare,

  /// P.1: opens F.9's sheet, as a guest's heart tap does.
  openSheet,

  /// C.2: turns "Only show differences" on.
  onlyDifferences,
}

/// What a Saved or Compare preview entry sets up: the stub server's
/// answers, the session, the saved and compared programmes, and what runs
/// once the screen has loaded (spec 006, T079).
///
/// Programme ids are the Catalogue screens' samples (101 – 106); 107 is a
/// programme the catalogue no longer has.
@immutable
class PreviewScenario {
  /// Creates a scenario; the defaults are a signed-in student's Saved tab
  /// with four saved programmes and nothing compared.
  const PreviewScenario({
    this.home = PreviewHome.saved,
    this.list = PreviewList.ok,
    this.rows = defaultRows,
    this.add = PreviewWrite.ok,
    this.remove = PreviewWrite.ok,
    this.deviceOffline = false,
    this.catalogue = PreviewReply.ok,
    this.catalogueOffline = false,
    this.signedIn = true,
    this.programmeId = 106,
    this.compared = const [],
    this.picks = const [],
    this.action = PreviewAction.none,
  });

  /// The saved programmes of a plain Saved tab, newest first.
  static const List<int> defaultRows = [104, 101, 102, 105];

  /// The programme no catalogue sample has.
  static const int goneProgrammeId = 107;

  /// The screen to open.
  final PreviewHome home;

  /// How the Saved list loads.
  final PreviewList list;

  /// The ids of the saved programmes the server holds, newest first.
  final List<int> rows;

  /// How a save answers.
  final PreviewWrite add;

  /// How a removal answers.
  final PreviewWrite remove;

  /// Whether the phone has no connection, for the writes' check and the
  /// offline bar.
  final bool deviceOffline;

  /// How the catalogue answers P.1 and the comparison's lookups.
  final PreviewReply catalogue;

  /// Whether every catalogue lookup fails as offline.
  final bool catalogueOffline;

  /// Whether the student is signed in: a guest's heart asks for an account,
  /// and C.6 hides "Open Saved".
  final bool signedIn;

  /// The programme P.1 opens with, for [PreviewHome.programme].
  final int programmeId;

  /// The ids in the comparison when the entry opens.
  final List<int> compared;

  /// The ids F.2 ticks, in tick order.
  final List<int> picks;

  /// What runs once the screen has loaded.
  final PreviewAction action;
}
