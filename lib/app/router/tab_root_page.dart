import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_profile_page.dart';
import 'package:apply_uni_app/app/router/guest_tab_prompt.dart';
import 'package:apply_uni_app/app/router/tab_placeholder_page.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/profile_sign_out_page.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The root page of Saved, Applications and Profile, until each tab's own
/// spec replaces it (contracts/auth-routing.md). Explore's root is the
/// catalogue's `ExplorePage` since spec 005 (`CatalogueRoutes.explorePage`).
///
/// - Saved, signed in: the [SavedPage] (spec 006 US7), over a [SavedCubit]
///   made here, the page builder, that loads the list when the tab builds;
/// - For a guest: the [GuestTabPrompt] on Saved and Applications (G.4,
///   G.5), and the [GuestProfilePage] on Profile (G.7; spec 005 US8);
/// - Profile, signed in: [ProfileSignOutPage] until spec 010; its
///   "Change password" row pushes A.15 and shows "Password updated" when
///   it comes back with a change (spec 004);
/// - otherwise (Applications, signed in) the placeholder.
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
        Guest() when tab == AppTab.profile => const GuestProfilePage(),
        Guest() => GuestTabPrompt(tab: tab),
        Authenticated(:final student) when tab == AppTab.profile =>
          ProfileSignOutPage(
            student: student,
            flavor: flavor,
            errorReporter: errorReporter,
            onChangePassword: () => unawaited(_changePassword(context)),
          ),
        Authenticated() when tab == AppTab.saved => BlocProvider<SavedCubit>(
          create: (_) {
            final cubit = sl<SavedCubit>();
            unawaited(cubit.start());
            return cubit;
          },
          child: const SavedPage(),
        ),
        _ => placeholder,
      },
    );
  }

  Future<void> _changePassword(BuildContext context) async {
    final message = context.l10n.passwordUpdatedSnackbar;
    final changed = await GoRouter.of(
      context,
    ).push<bool>(AppRoutes.changePasswordPath);
    if ((changed ?? false) && context.mounted) {
      showAppSnackbar(context, message: message);
    }
  }
}
