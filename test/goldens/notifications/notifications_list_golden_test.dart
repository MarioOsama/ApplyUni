/// Golden tests for the notifications list frames (spec 008, T054): N.2 the
/// list, N.3 opened from a push, N.4 empty, N.7 notifications off, N.10
/// loading, N.11 error, N.12 offline and N.13 the mark-as-read note. EN and AR
/// at 402 x 874 @1.0 and 360 x 640 @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notifications_golden_helpers.dart';

void main() {
  setUpAll(initGolden);

  goldenMatrix('n2_list', (tester, locale, layout) async {
    await pumpListGolden(
      tester,
      sampleContent(locale.languageCode),
      locale: locale,
      layout: layout,
    );
    return null;
  });

  goldenMatrix('n3_highlighted', (tester, locale, layout) async {
    await pumpListGolden(
      tester,
      sampleContent(locale.languageCode, highlightId: 2),
      locale: locale,
      layout: layout,
    );
    return null;
  });

  goldenMatrix('n4_empty', (tester, locale, layout) async {
    await pumpListGolden(
      tester,
      const NotificationsListState(view: NotificationsListView.empty),
      locale: locale,
      layout: layout,
    );
    return null;
  });

  goldenMatrix('n7_off_banner', (tester, locale, layout) async {
    await pumpListGolden(
      tester,
      sampleContent(locale.languageCode, notificationsOff: true),
      locale: locale,
      layout: layout,
    );
    return null;
  });

  goldenMatrix('n10_loading', (tester, locale, layout) async {
    await pumpListGolden(
      tester,
      const NotificationsListState(),
      locale: locale,
      layout: layout,
      settle: false,
    );
    return null;
  });

  goldenMatrix('n11_error', (tester, locale, layout) async {
    await pumpListGolden(
      tester,
      const NotificationsListState(
        view: NotificationsListView.error,
        failure: Failure.unknown(),
      ),
      locale: locale,
      layout: layout,
    );
    return null;
  });

  goldenMatrix('n12_offline', (tester, locale, layout) async {
    await pumpListGolden(
      tester,
      const NotificationsListState(
        view: NotificationsListView.offline,
        failure: Failure.network(),
      ),
      locale: locale,
      layout: layout,
    );
    return null;
  });

  // The server refused: the row went back to unread and the note shows with
  // Retry. The cubit sets the note after the first frame, as it does live.
  goldenMatrix('n13_mark_read_failed', (tester, locale, layout) async {
    final content = sampleContent(locale.languageCode);
    await pumpListGolden(
      tester,
      content,
      locale: locale,
      layout: layout,
      later: [
        content.copyWith(message: const NotificationsMessage.markReadFailed(1)),
      ],
    );
    return null;
  });
}
