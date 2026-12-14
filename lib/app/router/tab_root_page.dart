import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_profile_tab_page.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/router/profile_tab_page.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The root page of Saved, Applications and Profile (contracts/auth-routing.md).
/// Explore's root is the catalogue's `ExplorePage` since spec 005
/// (`CatalogueRoutes.explorePage`).
///
/// - Saved, signed in: the [SavedPage] (spec 006 US7), over the shell's
///   `SavedCubit`, which loads the list when the tab builds. F.2's "Compare
///   {n} programmes" bar is the shell's too (`SavedPickBottom`, US8);
/// - Applications, signed in: the [ApplicationsPage] (spec 007 US1), over the
///   shell's `ApplicationsCubit`, which loads the list when the page is first
///   built. Its cards open the application's details; its empty state opens
///   Explore;
/// - For a guest: the [GuestTabPrompt] on Saved and Applications (G.4,
///   G.5), and the [GuestProfileTabPage] on Profile (ST.2; spec 009 US11);
/// - Profile, signed in: the [ProfileTabPage] (spec 009 US5, PR.1): the
///   profile card and the settings sections, with the "Change password"
///   row (spec 004) and the "My documents" row (spec 007 US4) among them;
/// - otherwise (no session on the first build, which the guard is already
///   leaving) the placeholder.
///
/// Signing out doesn't rebuild the tab: the guard is already leaving the
/// shell, so the page under the transition stays the one the student
/// confirmed on.
class TabRootPage extends StatelessWidget {
  /// Creates the root of [tab] in the running [flavor].
  const TabRootPage({
    required this.tab,
    required this.flavor,
    required this.errorReporter,
    this.devEntry,
    super.key,
  }) : assert(
         tab != AppTab.explore,
         "Explore's root is ExplorePage (spec 005).",
       );

  /// The tab this page is the root of.
  final AppTab tab;

  /// The running flavor, for the Profile page's test error button.
  final Flavor flavor;

  /// Where the Profile page's test error button reports.
  final ErrorReporter errorReporter;

  /// Builds the placeholder's "Dev tools" entry, or null for none (prod).
  final WidgetBuilder? devEntry;

  @override
  Widget build(BuildContext context) {
    final placeholder = TabPlaceholderPage(tab: tab, devEntry: devEntry);
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (_, next) => next is! Unauthenticated,
      builder: (context, state) => switch (state) {
        Guest() when tab == AppTab.profile => const GuestProfileTabPage(),
        Guest() => GuestTabPrompt(tab: tab),
        Authenticated(:final student) when tab == AppTab.profile =>
          ProfileTabPage(
            student: student,
            flavor: flavor,
            errorReporter: errorReporter,
          ),
        // Its cubit is the shell's (app_router.dart), where F.2's bar reads it.
        Authenticated() when tab == AppTab.saved => const SavedPage(),
        // Its cubit is the shell's too, and the page loads it once when it
        // is first built (app_router.dart).
        Authenticated() when tab == AppTab.applications => ApplicationsPage(
          onExplore: () => context.go(AppRoutes.explorePath),
          onOpen: (id) => unawaited(
            context.push<void>(AppRoutes.applicationDetailsPath(id)),
          ),
        ),
        _ => placeholder,
      },
    );
  }
}
