import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_card.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'shot_log.dart';
import 'waits.dart';

/// The moves the screenshot run makes in the real app, by what is on
/// screen. Nothing here sends an application.
class Scenario {
  /// Creates the scenario for [tester].
  Scenario(this.tester);

  /// The tester driving the app.
  final WidgetTester tester;

  /// The strings of the language the app is in.
  AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter get _router =>
      GoRouter.of(tester.element(find.byType(Navigator).first));

  // --- language ----------------------------------------------------------

  /// Switches the app to [language] the way Settings does, and saves it.
  Future<void> setLanguage(AppLanguage language) async {
    final context = tester.element(find.byType(MaterialApp));
    await context.read<LocaleCubit>().setLanguage(language);
    l10n = lookupAppLocalizations(language.locale);
    await pumpFor(tester, const Duration(seconds: 2));
  }

  // --- session -----------------------------------------------------------

  /// Gets to the tab bar: through Welcome and Sign in when no session was
  /// restored, straight on when one was.
  ///
  /// The first sign-in on a freshly booted simulator can be slow, so the tab
  /// bar is waited for up to three minutes, and Sign in is tapped once more
  /// if the page is still there after that.
  ///
  /// [user] and [password] are typed and never printed.
  Future<void> signIn({required String user, required String password}) async {
    await waitUntil(
      tester,
      () =>
          _onTabs ||
          find.byType(WelcomePage).evaluate().isNotEmpty ||
          find.byType(SignInPage).evaluate().isNotEmpty,
      what: 'the first screen',
      timeout: const Duration(minutes: 2),
    );
    if (_onTabs) {
      shotLog('a session was restored');
      return;
    }
    // A cold simulator is still starting services (network, keychain) when
    // the first screen appears: let it be idle before typing.
    await settle(tester, l10n, pictures: const Duration(seconds: 5));
    if (find.byType(SignInPage).evaluate().isEmpty) {
      unawaited(_router.push(AppRoutes.signInPath));
      await waitUntil(
        tester,
        () => find.byType(SignInPage).evaluate().isNotEmpty,
        what: 'Sign in',
      );
    }
    await pumpFor(tester, const Duration(seconds: 1));
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), user);
    await tester.enterText(fields.at(1), password);
    await pumpFor(tester, const Duration(milliseconds: 500));
    await _tapSignIn();
    try {
      await _waitForTabsAfterSignIn();
    } on TestFailure {
      _logWhereWeAre();
      _logVisibleMessages(hidden: [user, password]);
      if (find.byType(SignInPage).evaluate().isNotEmpty) {
        shotLog('still on Sign in after 3 minutes; tapping Sign in once more');
        await _tapSignIn();
      } else {
        // Signed in but not on the tabs: go to Explore, as a cold start
        // with a session would. If there is no session the router sends
        // us back to Welcome and the wait below fails.
        shotLog('not on Sign in and not on the tabs; going to Explore');
        _router.go(AppRoutes.explorePath);
      }
      await _waitForTabsAfterSignIn();
    }
    shotLog('signed in');
  }

  // Where the app is, without any personal data: the route path and the
  // types of the pages and overlays that are built.
  void _logWhereWeAre() {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    final pages = <String>{
      for (final element in find.byWidgetPredicate((widget) {
        final name = widget.runtimeType.toString();
        return name.endsWith('Page') ||
            name.endsWith('Sheet') ||
            name.endsWith('Dialog') ||
            name == 'ModalBarrier';
      }).evaluate())
        element.widget.runtimeType.toString(),
    };
    final tabBar = find.byType(AppTabBar).evaluate().length;
    shotLog('route $path; built: ${pages.join(', ')}; tab bars: $tabBar');
  }

  Future<void> _tapSignIn() =>
      tester.tap(find.widgetWithText(AppButton, l10n.signInButton).last);

  Future<void> _waitForTabsAfterSignIn() async {
    await waitUntil(
      tester,
      () => _onTabs || _prePromptShowing,
      what: 'the tab bar after signing in (check the account)',
      timeout: const Duration(minutes: 3),
    );
    await dismissPrePrompt();
    await waitUntil(
      tester,
      () => _onTabs,
      what: 'the tab bar after closing the notifications sheet',
    );
  }

  bool get _prePromptShowing =>
      find.byType(PrePromptSheet).evaluate().isNotEmpty;

  /// Closes the notifications pre-prompt sheet with "Later" if it shows.
  ///
  /// The app may offer it over the tabs after signing in (spec 008); a
  /// simulator can't take push permission, and the sheet would hide the
  /// tab bar. "Later" only records the choice on the phone.
  Future<void> dismissPrePrompt() async {
    if (!_prePromptShowing) return;
    shotLog('closing the notifications sheet');
    await tester.tap(
      find
          .descendant(
            of: find.byType(PrePromptSheet),
            matching: find.text(l10n.notificationsPromptLater),
          )
          .first,
    );
    await pumpFor(tester, const Duration(seconds: 1));
  }

  // Logs the text of banners and snack bars on screen: the app's own
  // localized messages. Field contents are never read, and anything that
  // holds one of [hidden] or an address is replaced.
  void _logVisibleMessages({required List<String> hidden}) {
    final texts = <String>{};
    for (final scope in [find.byType(AppBanner), find.byType(SnackBar)]) {
      final found = find.descendant(of: scope, matching: find.byType(Text));
      for (final element in found.evaluate()) {
        final data = (element.widget as Text).data?.trim() ?? '';
        if (data.isNotEmpty) texts.add(data);
      }
    }
    if (texts.isEmpty) {
      shotLog('no banner or message is showing');
      return;
    }
    for (final text in texts) {
      final private = text.contains('@') || hidden.any(text.contains);
      shotLog('message on screen: ${private ? '[hidden]' : text}');
    }
  }

  bool get _onTabs =>
      find.byType(AppTabBar).hitTestable().evaluate().isNotEmpty;

  // --- tabs and pages ----------------------------------------------------

  /// Goes back to the tab bar, closing every page over it.
  Future<void> backToTabs() async {
    for (var i = 0; i < 10 && !_onTabs; i++) {
      if (_prePromptShowing) {
        await dismissPrePrompt();
        continue;
      }
      if (_router.canPop()) _router.pop();
      await pumpFor(tester, const Duration(milliseconds: 800));
    }
    expect(_onTabs, isTrue, reason: 'back at the tab bar');
  }

  /// Opens [tab] from the tab bar and waits for it to load.
  Future<void> openTab(AppTab tab) async {
    await backToTabs();
    final label = find.descendant(
      of: find.byType(AppTabBar),
      matching: find.text(tab.label(l10n)),
    );
    await tester.tap(label.first);
    await settle(tester, l10n, pictures: const Duration(seconds: 1));
  }

  /// Opens My documents from its row on Profile.
  Future<void> openDocuments() async {
    await openTab(AppTab.profile);
    final row = find.byType(DocumentsEntryRow);
    await scrollTo(tester, row);
    await tester.tap(row.first);
    await settle(tester, l10n);
  }

  /// Opens the Profile tab at its top.
  Future<void> openProfile() async {
    await openTab(AppTab.profile);
    await scrollToTop(tester);
    await settle(tester, l10n);
  }

  /// Paints a box over the email on the profile card, in the card's own
  /// background colour, so the picture does not show the account's address.
  /// Remove the returned entry with [OverlayEntry.remove] after the picture.
  ///
  /// The email is the one `Text` of the card that holds an `@`. The test
  /// fails when there is not exactly one, so a picture is never taken with
  /// the address showing, nor with the wrong thing covered. The colour is
  /// read from the card's own surface (the nearest filled box around the
  /// email), not hard-coded.
  Future<OverlayEntry> maskProfileEmail() async {
    final card = find.byType(ProfileCard);
    if (card.evaluate().length != 1) {
      throw TestFailure(
        'Expected one profile card, found ${card.evaluate().length}',
      );
    }
    final emails = find.descendant(
      of: card,
      matching: find.byWidgetPredicate(
        (widget) => widget is Text && (widget.data ?? '').contains('@'),
      ),
    );
    if (emails.evaluate().length != 1) {
      throw TestFailure(
        'Expected one email text on the profile card, found '
        '${emails.evaluate().length}',
      );
    }
    final surfaces = find.ancestor(
      of: emails,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color != null,
      ),
    );
    if (surfaces.evaluate().isEmpty) {
      throw TestFailure('The profile card has no filled background');
    }
    final decoration =
        (surfaces.evaluate().first.widget as DecoratedBox).decoration
            as BoxDecoration;
    // Checked above: the filter keeps filled boxes only.
    final color = decoration.color!;
    if (color.a != 1) {
      throw TestFailure('The profile card background is not opaque');
    }

    final element = emails.evaluate().single;
    final box = element.renderObject! as RenderBox; // A built Text has one.
    final overlay = Overlay.of(element, rootOverlay: true);
    final overlayBox = overlay.context.findRenderObject()! as RenderBox;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(overlayBox),
      Offset.zero & box.size,
    ).inflate(2);
    final entry = OverlayEntry(
      builder: (_) => Positioned.fromRect(
        rect: rect,
        child: IgnorePointer(child: ColoredBox(color: color)),
      ),
    );
    overlay.insert(entry);
    // A frame with the box in it, drawn before the picture is requested.
    await pumpFor(tester, const Duration(seconds: 1));
    return entry;
  }

  // --- catalogue ---------------------------------------------------------

  Finder _keyed(String prefix) => find.byWidgetPredicate(
    (widget) => switch (widget.key) {
      ValueKey<String>(:final value) => value.startsWith(prefix),
      _ => false,
    },
  );

  /// Explore at the top, with its universities loaded.
  Future<void> openExplore() async {
    await openTab(AppTab.explore);
    await waitUntil(
      tester,
      () => _keyed('carousel-').evaluate().isNotEmpty,
      what: 'the universities on Explore',
    );
    await scrollToTop(tester);
  }

  /// Opens programme [id]'s details the way a list does (a push over
  /// Explore, so Back still works) and waits for it to load.
  Future<void> openProgrammeById(int id) async {
    await openExplore();
    unawaited(_router.push(AppRoutes.programmeLocation(id)));
    await waitUntil(
      tester,
      () => find.text(l10n.programmeApply).evaluate().isNotEmpty,
      what: 'programme $id (is it still in the dev catalogue?)',
    );
    await settle(tester, l10n);
  }

  /// Taps Apply on the open programme and waits for Pick universities.
  /// Stops there: nothing is sent.
  Future<void> openPickUniversities() async {
    await tester.tap(find.text(l10n.programmeApply).first);
    await waitUntil(tester, () async {
      final switchSheet = find.text(l10n.applySwitchConfirm);
      if (switchSheet.evaluate().isNotEmpty) {
        await tester.tap(switchSheet.first);
        await pumpFor(tester, const Duration(seconds: 1));
      }
      return find.byType(AppCheckboxRow).evaluate().isNotEmpty;
    }, what: 'Pick universities');
    await settle(tester, l10n);
  }

  /// Fails unless Pick universities lists at least [minimum] universities,
  /// and, when [english] is set, unless every name is free of Arabic
  /// letters (the English pictures must not show Arabic university names).
  void checkOfferings({required bool english, int minimum = 2}) {
    final rows = find.byType(AppCheckboxRow);
    final names = [
      for (final element in rows.evaluate())
        (element.widget as AppCheckboxRow).title,
    ];
    if (names.length < minimum) {
      throw TestFailure(
        'Pick universities lists ${names.length} universities, expected at '
        'least $minimum: the chosen programme no longer has them',
      );
    }
    if (!english) return;
    final arabic = RegExp('[\u0600-\u06FF]');
    final bad = names.where(arabic.hasMatch).length;
    if (bad > 0) {
      throw TestFailure(
        '$bad of ${names.length} university names on Pick universities '
        'contain Arabic letters in the English language: choose another '
        'programme',
      );
    }
  }

  /// Ticks universities until [total] are ticked, counting the one the
  /// programme was opened from (ticked already).
  Future<void> pickUniversities(int total) async {
    final rows = find.byType(AppCheckboxRow);
    final count = rows.evaluate().length;
    var ticked = [
      for (var i = 0; i < count; i++)
        if (tester.widget<AppCheckboxRow>(rows.at(i)).checked) i,
    ].length;
    for (var i = 0; i < count && ticked < total; i++) {
      final row = tester.widget<AppCheckboxRow>(rows.at(i));
      if (row.checked || row.onChanged == null) continue;
      await tester.tap(rows.at(i));
      await pumpFor(tester, const Duration(milliseconds: 600));
      ticked++;
    }
    await settle(tester, l10n, pictures: const Duration(seconds: 1));
  }

  /// Drops the apply selection, so the next programme opens clean.
  void clearSelection() => sl<ClearSelectionUseCase>()();

  // --- saved -------------------------------------------------------------

  /// How many programmes the Saved tab lists.
  Future<int> savedCount() async {
    await openTab(AppTab.saved);
    return find.byType(SavedRow).evaluate().length;
  }
}
