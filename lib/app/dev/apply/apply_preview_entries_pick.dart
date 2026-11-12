import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';

/// AP.3 and AP.4: Pick universities in every state (spec 006, T079).
const List<ApplyPreviewEntry> applyPickEntries = [
  ApplyPreviewEntry(
    'AP.3 Pick universities',
    'One picked ("Your pick"), "Show 2 more"',
    screen: ApplyPreviewScreen.pick,
    picked: 1,
  ),
  ApplyPreviewEntry(
    'AP.3 Pick universities, 3 picked',
    'Three ticked; the rest can still be ticked',
    screen: ApplyPreviewScreen.pick,
    picked: 3,
  ),
  ApplyPreviewEntry(
    'AP.4 Pick universities, limit',
    'Five ticked: the other rows are disabled, with the note',
    screen: ApplyPreviewScreen.pick,
    picked: 5,
  ),
  ApplyPreviewEntry(
    'AP.3 Pick universities, loading',
    'Token-drawn: the placeholders',
    screen: ApplyPreviewScreen.pick,
    picked: 1,
    offerings: ApplyPreviewOfferings.loading,
  ),
  ApplyPreviewEntry(
    'AP.3 Pick universities, error',
    'Token-drawn: the search failed',
    screen: ApplyPreviewScreen.pick,
    picked: 1,
    offerings: ApplyPreviewOfferings.error,
  ),
  ApplyPreviewEntry(
    'AP.3 Pick universities, offline',
    'Token-drawn: no connection and nothing found yet',
    screen: ApplyPreviewScreen.pick,
    picked: 1,
    offline: true,
  ),
];
