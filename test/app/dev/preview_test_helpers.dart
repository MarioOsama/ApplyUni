import 'dart:async';

import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/widgets/src/nav_leading_button.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dev_app_harness.dart';

/// The list row titled [title], matched on the widget: the row bidi-isolates
/// its title, so the rendered text has extra characters.
Finder previewRow(String title) => find.byWidgetPredicate(
  (widget) => widget is AppListRow && widget.title == title,
  description: 'AppListRow "$title"',
);

/// Android's back, which the app's router answers.
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    SystemChannels.navigation.codec.encodeMethodCall(
      const MethodCall('popRoute'),
    ),
    (_) {},
  );
}

/// Taps the back control of the screen on top, as a finger would.
Future<void> tapBack(WidgetTester tester) async {
  await tester.tap(find.byType(NavLeadingButton).last);
  await tester.pumpAndSettle();
}

/// The app's session, read from the [page] of a preview: a preview must
/// leave it as it was.
AuthState appAuthOf(WidgetTester tester, Type page) => tester
    .element(find.byType(page, skipOffstage: false))
    .read<AuthBloc>()
    .state;

/// Pumps the dev app and pushes [page] on the root navigator, as Dev tools'
/// link does.
Future<void> openPreviewPage(
  WidgetTester tester,
  DevAppHarness harness,
  Widget page, {
  required Type type,
  required AppLanguage language,
  double textScale = 1,
}) async {
  await harness.pump(tester, language: language, textScale: textScale);
  // Not awaited: it completes when the page pops.
  unawaited(
    AppRouter.rootNavigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => page),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(type), findsOneWidget);
}

/// Taps the Dev screens row titled [title] and lets the entry settle:
/// [animates] says it never does (placeholders), so frames are pumped
/// instead.
Future<void> openPreviewEntry(
  WidgetTester tester,
  String title, {
  required bool animates,
}) async {
  final row = previewRow(title);
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await settlePreview(tester, animates: animates);
}

/// Settles, or pumps twenty frames for an entry that animates for ever.
Future<void> settlePreview(
  WidgetTester tester, {
  required bool animates,
}) async {
  if (animates) {
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  } else {
    await tester.pumpAndSettle();
  }
}
