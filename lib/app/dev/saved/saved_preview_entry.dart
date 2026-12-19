import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';

/// The states the Saved previews open (spec 006, T079), for Maro's review
/// without the server or an account. Labels are English: the page is never
/// user-facing (research R15 of spec 002).
///
/// An entry with a note about "tap" waits for the reviewer; the others show
/// their state as soon as it has loaded.
enum SavedPreviewEntry {
  /// F.1.
  list('F.1 Saved programmes', 'Four saved; Compare; the account note'),

  /// F.1 with one.
  one(
    'F.1 One saved programme',
    'No Compare button under two',
    PreviewScenario(rows: [104]),
  ),

  /// F.1 with a save in flight.
  pending(
    'F.1 A save in flight',
    'Its heart waits; the answer never comes',
    PreviewScenario(add: PreviewWrite.hang, action: PreviewAction.saveExtra),
  ),

  /// F.3.
  empty(
    'F.3 Saved empty',
    'Nothing saved yet',
    PreviewScenario(list: PreviewList.empty, rows: []),
  ),

  /// F.4.
  loading(
    'F.4 Saved loading',
    'The placeholders',
    PreviewScenario(list: PreviewList.loading),
  ),

  /// F.5.
  error(
    'F.5 Saved error',
    'The server failed; Try again',
    PreviewScenario(list: PreviewList.error),
  ),

  /// F.6.
  offline(
    'F.6 Saved offline',
    'The server was not reached; Try again',
    PreviewScenario(list: PreviewList.offline),
  ),

  /// The phone's own offline bar over the list.
  phoneOffline(
    'F.1 Phone offline',
    'The list stays, with the offline bar',
    PreviewScenario(deviceOffline: true),
  ),

  /// F.1's removal and its Undo.
  removed(
    'F.1 Removed, with Undo',
    'The first row goes; tap Undo to bring it back',
    PreviewScenario(action: PreviewAction.removeFirst),
  ),

  /// Undo after the programme left the catalogue.
  undoGone(
    'F.1 Undo, programme gone',
    'Remove the first row, tap Undo: left-the-catalogue note',
    PreviewScenario(
      add: PreviewWrite.gone,
      action: PreviewAction.removeFirst,
    ),
  ),

  /// F.8 for a removal.
  removeFailed(
    'F.8 Remove failed',
    'The row comes back; Retry',
    PreviewScenario(
      remove: PreviewWrite.fail,
      action: PreviewAction.removeFirst,
    ),
  ),

  /// F.8 for Undo.
  undoFailed(
    'F.8 Undo failed',
    'Remove the first row, tap Undo: save failed; Retry',
    PreviewScenario(
      add: PreviewWrite.fail,
      action: PreviewAction.removeFirst,
    ),
  ),

  /// The offline note on a removal.
  removeOffline(
    'F.1 Remove, phone offline',
    'The row stays; the offline note',
    PreviewScenario(
      deviceOffline: true,
      action: PreviewAction.removeFirst,
    ),
  ),

  /// A failed pull.
  refreshFails(
    'F.1 Pull to refresh fails',
    'Pull the list down; it stays, with a failure note',
    PreviewScenario(list: PreviewList.refreshFails),
  ),

  /// F.2.
  pick(
    'F.2 Pick to compare',
    'Nothing ticked; the Compare bar is off',
    PreviewScenario(action: PreviewAction.pick),
  ),

  /// F.2 with two.
  pickTwo(
    'F.2 Two ticked',
    'Tap "Compare 2 programmes" to open C.3',
    PreviewScenario(picks: [104, 101], action: PreviewAction.pick),
  ),

  /// F.2 with three.
  pickThree(
    'F.2 Three ticked',
    'The most; the fourth row can not be ticked',
    PreviewScenario(picks: [104, 101, 102], action: PreviewAction.pick),
  ),

  /// F.2 while the hand-off runs.
  comparing(
    'F.2 Comparing',
    'The Compare button loads; the catalogue never answers',
    PreviewScenario(
      catalogue: PreviewReply.loading,
      picks: [104, 101],
      action: PreviewAction.pickAndCompare,
    ),
  ),

  /// F.2's hand-off failing.
  compareFailed(
    'F.2 Compare failed',
    'The catalogue failed; nothing opens, ticks stay',
    PreviewScenario(
      catalogue: PreviewReply.error,
      picks: [104, 101],
      action: PreviewAction.pickAndCompare,
    ),
  ),

  /// F.2's hand-off offline.
  compareOffline(
    'F.2 Compare offline',
    'No connection to the catalogue: the offline note',
    PreviewScenario(
      catalogueOffline: true,
      picks: [104, 101],
      action: PreviewAction.pickAndCompare,
    ),
  ),

  /// F.2 with a programme that left the catalogue.
  compareGone(
    'F.2 A pick left the catalogue',
    'Tap Compare: the note, then C.6 with one',
    PreviewScenario(
      rows: [104, 107, 102, 105],
      picks: [107, 104],
      action: PreviewAction.pick,
    ),
  ),

  /// F.7.
  hearted(
    'F.7 Programme saved (P.1)',
    'The heart fills; "Saved to your programmes", View',
    PreviewScenario(
      home: PreviewHome.programme,
      action: PreviewAction.tapHeart,
    ),
  ),

  /// F.7, live.
  heartLive(
    'F.7 P.1 heart, live',
    'Tap the heart to save, and again to remove',
    PreviewScenario(home: PreviewHome.programme),
  ),

  /// F.8 over P.1.
  heartFailed(
    'F.8 Save failed (P.1)',
    'The heart empties again; Retry',
    PreviewScenario(
      home: PreviewHome.programme,
      add: PreviewWrite.fail,
      action: PreviewAction.tapHeart,
    ),
  ),

  /// The offline note over P.1.
  heartOffline(
    'F.7 Save, phone offline (P.1)',
    'Nothing changes; the offline note',
    PreviewScenario(
      home: PreviewHome.programme,
      deviceOffline: true,
      action: PreviewAction.tapHeart,
    ),
  ),

  /// The programme-gone note over P.1.
  heartGone(
    'F.7 Save, programme gone (P.1)',
    'The server no longer has it: left-the-catalogue note',
    PreviewScenario(
      home: PreviewHome.programme,
      add: PreviewWrite.gone,
      action: PreviewAction.tapHeart,
    ),
  ),

  /// F.9.
  guestSheet(
    'F.9 Sign in to save (P.1)',
    'A guest, with the sheet open',
    PreviewScenario(
      home: PreviewHome.programme,
      signedIn: false,
      action: PreviewAction.openSheet,
    ),
  ),

  /// F.9, live.
  guestHeart(
    'F.9 P.1 as a guest, live',
    'Tap the heart to open the sheet',
    PreviewScenario(home: PreviewHome.programme, signedIn: false),
  );

  const SavedPreviewEntry(
    this.title,
    this.subtitle, [
    this.scenario = const PreviewScenario(),
  ]);

  /// The frame and the state, as the list shows it.
  final String title;

  /// What the entry shows or asks the reviewer to do.
  final String subtitle;

  /// What the entry sets up.
  final PreviewScenario scenario;
}
