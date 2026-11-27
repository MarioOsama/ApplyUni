import 'package:apply_uni_app/app/dev/applications/applications_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/applications/applications_preview_samples.dart';

/// One Applications screens entry (spec 007, T066): the real screen, in the
/// state Maro reviews, over stubs. Labels are English: the page is never
/// user-facing (research R15 of spec 002).
final class ApplicationsPreviewEntry {
  /// Creates an entry; the defaults are the list, with the sample
  /// applications, on a working connection.
  const ApplicationsPreviewEntry(
    this.title,
    this.subtitle, {
    this.screen = ApplicationsPreviewScreen.list,
    this.reply = ApplicationsPreviewReply.ok,
    this.offline = false,
    this.opening = ApplicationsPreviewOpening.none,
    this.rawId = '${ApplicationsPreviewSamples.computerScienceId}',
  });

  /// The frame and state, such as "MA.5 Applications error".
  final String title;

  /// What shows, in a few words.
  final String subtitle;

  /// The screen it opens.
  final ApplicationsPreviewScreen screen;

  /// How the stub server answers.
  final ApplicationsPreviewReply reply;

  /// Whether the phone starts offline.
  final bool offline;

  /// What the entry does by itself once its screen is up.
  final ApplicationsPreviewOpening opening;

  /// The id in the path of a details entry, as a link would carry it.
  final String rawId;

  /// Whether the entry keeps animating (placeholders), so it never settles.
  bool get animates => reply == ApplicationsPreviewReply.loading;

  /// Every entry, in review order: MA.1 – MA.7.
  static const List<ApplicationsPreviewEntry> all = [
    ApplicationsPreviewEntry(
      'MA.1 Applications list',
      'Four applications, newest first; tap one for MA.2',
    ),
    ApplicationsPreviewEntry(
      'MA.1 Pull to refresh fails',
      'The cards stay and a snackbar says why',
      opening: ApplicationsPreviewOpening.refreshFails,
    ),
    ApplicationsPreviewEntry(
      'MA.1 Phone offline',
      'The cards stay, with the offline bar over them',
      opening: ApplicationsPreviewOpening.goOffline,
    ),
    ApplicationsPreviewEntry(
      'MA.2 Application details',
      'Three universities, field and level, fees; tap a university',
      screen: ApplicationsPreviewScreen.details,
    ),
    ApplicationsPreviewEntry(
      'MA.2 Details, nothing from the catalogue',
      'No field, no level, no fee; a university that does not open',
      screen: ApplicationsPreviewScreen.details,
      rawId: '${ApplicationsPreviewSamples.unknownId}',
    ),
    ApplicationsPreviewEntry(
      'MA.2 Details, long programme name',
      'A name of several lines',
      screen: ApplicationsPreviewScreen.details,
      rawId: '${ApplicationsPreviewSamples.longNameId}',
    ),
    ApplicationsPreviewEntry(
      'MA.2 Details, loading',
      'The placeholders',
      screen: ApplicationsPreviewScreen.details,
      reply: ApplicationsPreviewReply.loading,
    ),
    ApplicationsPreviewEntry(
      'MA.2 Details, error',
      'The server failed; Try again',
      screen: ApplicationsPreviewScreen.details,
      reply: ApplicationsPreviewReply.failed,
    ),
    ApplicationsPreviewEntry(
      'MA.2 Details, offline',
      'No connection; Try again',
      screen: ApplicationsPreviewScreen.details,
      offline: true,
    ),
    ApplicationsPreviewEntry(
      'MA.3 Applications empty',
      'Nothing sent yet; Explore programmes',
      reply: ApplicationsPreviewReply.empty,
    ),
    ApplicationsPreviewEntry(
      'MA.4 Applications loading',
      'The placeholders',
      reply: ApplicationsPreviewReply.loading,
    ),
    ApplicationsPreviewEntry(
      'MA.5 Applications error',
      'The server failed; Try again',
      reply: ApplicationsPreviewReply.failed,
    ),
    ApplicationsPreviewEntry(
      'MA.6 Applications offline',
      'No connection; Try again',
      offline: true,
    ),
    ApplicationsPreviewEntry(
      'MA.7 Application not found',
      'The server has no such application',
      screen: ApplicationsPreviewScreen.details,
      reply: ApplicationsPreviewReply.notFound,
      rawId: '${ApplicationsPreviewSamples.missingId}',
    ),
    ApplicationsPreviewEntry(
      'MA.7 Not found, the id is not a number',
      'Read as not found with no request',
      screen: ApplicationsPreviewScreen.details,
      rawId: 'abc',
    ),
  ];
}
