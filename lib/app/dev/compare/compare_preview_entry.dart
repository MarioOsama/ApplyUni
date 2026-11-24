import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';

/// The states the Compare previews open (spec 006, T079), for Maro's review
/// without the server. Programmes 101, 104 and 102 differ in level, fee,
/// duration and more; 105 only fills the comparison. Labels are English:
/// the page is never user-facing (research R15 of spec 002).
enum ComparePreviewEntry {
  /// C.1.
  three(
    'C.1 Compare 3 programmes',
    'Tap a column to open it, the cross to remove it',
    PreviewScenario(
      home: PreviewHome.compare,
      compared: [101, 104, 102],
    ),
  ),

  /// C.2.
  differences(
    'C.2 Only differences',
    'Rows that are the same for all are hidden',
    PreviewScenario(
      home: PreviewHome.compare,
      compared: [101, 104, 102],
      action: PreviewAction.onlyDifferences,
    ),
  ),

  /// C.3.
  two(
    'C.3 Compare 2 programmes',
    'With the "Add a programme" box',
    PreviewScenario(home: PreviewHome.compare, compared: [104, 102]),
  ),

  /// FR-034.
  gone(
    'C.1 A programme left the catalogue',
    'The refresh removes the third, with a note',
    PreviewScenario(
      home: PreviewHome.compare,
      compared: [101, 107, 102],
    ),
  ),

  /// The comparison offline.
  offline(
    'C.1 Offline',
    'The stored programmes stay; nothing is said',
    PreviewScenario(
      home: PreviewHome.compare,
      compared: [101, 104, 102],
      catalogueOffline: true,
    ),
  ),

  /// The comparison with a failing catalogue.
  refreshFails(
    'C.1 Refresh fails',
    'The stored programmes stay; nothing is said',
    PreviewScenario(
      home: PreviewHome.compare,
      compared: [101, 104, 102],
      catalogue: PreviewReply.error,
    ),
  ),

  /// C.6, empty.
  needsMoreNone(
    'C.6 Fewer than 2, none left',
    'Explore programmes, Open Saved',
    PreviewScenario(home: PreviewHome.compare),
  ),

  /// C.6, one left.
  needsMoreOne(
    'C.6 Fewer than 2, one left',
    'The programme left, with its remove button',
    PreviewScenario(home: PreviewHome.compare, compared: [104]),
  ),

  /// C.6 for a guest.
  needsMoreGuest(
    'C.6 Fewer than 2, guest',
    'No "Open Saved": a guest has no Saved list',
    PreviewScenario(
      home: PreviewHome.compare,
      compared: [104],
      signedIn: false,
    ),
  ),

  /// P.1's compare button, empty.
  buttonEmpty(
    'P.1 Compare button, not compared',
    'Tap it to add the programme (C.4)',
    PreviewScenario(home: PreviewHome.programme, programmeId: 101),
  ),

  /// P.1's compare button, filled.
  buttonFilled(
    'P.1 Compare button, compared',
    'Filled; tap it to take the programme out',
    PreviewScenario(
      home: PreviewHome.programme,
      programmeId: 101,
      compared: [101, 104],
    ),
  ),

  /// C.4.
  added(
    'C.4 Added to compare',
    '"2 of 3" with View; View opens the comparison',
    PreviewScenario(
      home: PreviewHome.programme,
      programmeId: 101,
      compared: [104],
      action: PreviewAction.tapCompare,
    ),
  ),

  /// C.4 with the third.
  addedThird(
    'C.4 Added, the third',
    '"3 of 3" with View',
    PreviewScenario(
      home: PreviewHome.programme,
      programmeId: 101,
      compared: [104, 102],
      action: PreviewAction.tapCompare,
    ),
  ),

  /// C.5.
  full(
    'C.5 Compare full',
    'Three are in already; nothing is added',
    PreviewScenario(
      home: PreviewHome.programme,
      programmeId: 101,
      compared: [104, 102, 105],
      action: PreviewAction.tapCompare,
    ),
  ),

  /// The removal note.
  removed(
    'P.1 Removed from compare',
    'The programme was in; the button empties',
    PreviewScenario(
      home: PreviewHome.programme,
      programmeId: 101,
      compared: [101, 104],
      action: PreviewAction.tapCompare,
    ),
  );

  const ComparePreviewEntry(this.title, this.subtitle, this.scenario);

  /// The frame and the state, as the list shows it.
  final String title;

  /// What the entry shows or asks the reviewer to do.
  final String subtitle;

  /// What the entry sets up.
  final PreviewScenario scenario;
}
