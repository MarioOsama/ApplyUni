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
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'shot_log.dart';
import 'waits.dart';

/// A programme worth showing: the university's place in the Explore
/// carousel and the programme's place in its list.
typedef ProgrammePick = ({int university, int programme});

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
    await tester.tap(find.widgetWithText(AppButton, l10n.signInButton).last);
    await waitUntil(
      tester,
      () => _onTabs,
      what: 'the tab bar after signing in (check the account)',
      timeout: const Duration(minutes: 2),
    );
    shotLog('signed in');
  }

  bool get _onTabs =>
      find.byType(AppTabBar).hitTestable().evaluate().isNotEmpty;

  // --- tabs and pages ----------------------------------------------------

  /// Goes back to the tab bar, closing every page over it.
  Future<void> backToTabs() async {
    for (var i = 0; i < 10 && !_onTabs; i++) {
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

  /// Opens the notifications list (the bell's destination).
  Future<void> openNotifications() async {
    await backToTabs();
    unawaited(_router.push(AppRoutes.notificationsPath));
    await settle(tester, l10n);
  }

  /// Opens My documents from its row on Profile.
  Future<void> openDocuments() async {
    await openTab(AppTab.profile);
    final row = find.byType(DocumentsEntryRow);
    await scrollTo(tester, row);
    await tester.tap(row.first);
    await settle(tester, l10n);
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

  /// Opens the [index]th university of Explore's carousel (as many as the
  /// carousel shows without scrolling sideways).
  Future<int> openUniversity(int index) async {
    await openExplore();
    final cards = _keyed('carousel-');
    final count = cards.evaluate().length;
    if (index >= count) return count;
    await scrollTo(tester, cards.at(index));
    await tester.tap(cards.at(index));
    await waitUntil(
      tester,
      () => _keyed('programme-').evaluate().isNotEmpty,
      what: 'the university and its programmes',
    );
    await settle(tester, l10n, pictures: const Duration(seconds: 1));
    return count;
  }

  /// Opens the [index]th programme of the open university; returns how
  /// many the page lists.
  Future<int> openProgramme(int index) async {
    final rows = _keyed('programme-');
    final count = rows.evaluate().length;
    if (index >= count) return count;
    await scrollTo(tester, rows.at(index));
    await tester.tap(rows.at(index));
    await waitUntil(
      tester,
      () => find.text(l10n.programmeApply).evaluate().isNotEmpty,
      what: 'the programme',
    );
    await settle(tester, l10n);
    return count;
  }

  /// Taps Apply on the open programme and waits for Pick universities.
  /// Returns how many universities offer it. Stops there: nothing is sent.
  Future<int> openPickUniversities() async {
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
    return find.byType(AppCheckboxRow).evaluate().length;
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
