import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/account_prompt.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/apply_routes.dart';
import 'package:apply_uni_app/app/router/require_account.dart';
import 'package:apply_uni_app/app/router/router_location.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/in_application_card.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_button.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/unread_badge_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_pre_prompt_host.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/heart_button.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Builds the [CatalogueSlots] around the catalogue's pages (spec 006,
/// contracts/routing-and-slots.md §2).
///
/// The app layer is the only place that knows both the catalogue and the
/// features that fill its slots (apply, saved, compare; CLAUDE.md §4).
/// Each story adds here the `BlocProvider`s its slot widgets read (the
/// cubits come from `getIt`: this runs in the route builders) and its slot
/// builders, which only read those cubits from context.
///
/// Filled so far: P.1's Apply ([startApplying], US1), the selection bar
/// (while there is a selection) and U.7's "In your application" card
/// (US2), P.1's heart ([programmeHeart]) with its pending save
/// ([savePendingProgramme], US7), and P.1's compare button
/// ([compareButton], US8), and Explore's bell badge ([unreadBellBadge],
/// spec 008 US3) and notifications pre-prompt ([notificationsPrePrompt],
/// US4), both through [wrapExplore]. The slot builders are top-level
/// functions, so the slots stay identical across rebuilds.
abstract final class CatalogueSlotBuilders {
  /// Explore ([page]) inside its slots: the bell's badge ([unreadBellBadge],
  /// spec 008 US3) and the notifications pre-prompt
  /// ([notificationsPrePrompt], US4). Explore takes no other slot, so it
  /// doesn't get the cubits [wrap] provides.
  static Widget wrapExplore(Widget page) => CatalogueSlots(
    bellBadge: unreadBellBadge,
    explorePrompts: notificationsPrePrompt,
    child: page,
  );

  /// [page] inside the slots: U.4, U.7, P.2 and P.1.
  static Widget wrap(Widget page) => MultiBlocProvider(
    providers: [
      BlocProvider<ApplyStarterCubit>(
        // Lazy: only P.1's Apply reads it.
        create: (_) => sl<ApplyStarterCubit>(),
      ),
      BlocProvider<SelectionCubit>(create: (_) => sl<SelectionCubit>()),
      // Lazy: only P.1's compare button reads it. It follows the app-wide
      // comparison, so one above U.4, U.7, P.2 and P.1 is as good as one
      // per page.
      BlocProvider<CompareButtonCubit>(
        create: (_) => sl<CompareButtonCubit>(),
      ),
    ],
    // The bar's slot is filled only while there is a selection: a scaffold
    // with any bottom bar, even an empty one, drops its body's bottom
    // inset. Changing the slot tells the pages under it to rebuild.
    child: BlocBuilder<SelectionCubit, SelectionState>(
      buildWhen: (before, after) =>
          (before.selection == null) != (after.selection == null),
      builder: (_, state) => CatalogueSlots(
        onApply: startApplying,
        bottomOverlay: state.selection == null ? null : selectionBar,
        universityCard: inApplicationCard,
        programmeHeroAction: compareButton,
        programmeBarLeading: programmeHeart,
        onProgrammeOpened: savePendingProgramme,
        child: page,
      ),
    ),
  );
}

/// Explore's bell badge (N.5, spec 008 US3), the catalogue's `bellBadge`
/// slot.
///
/// The guest gate is decided here, from the session: a guest, or a student
/// signed out, gets the header with no count, and no `UnreadBadgeCubit` is
/// made. A signed-in student's header reads the cubit provided here, which
/// lives while they are signed in (so the next student starts from their own
/// count). The count only follows the shared store: loading it is the
/// lifecycle binding's job.
Widget unreadBellBadge(
  BuildContext context,
  Widget Function(int? count) buildHeader,
) => BlocBuilder<AuthBloc, AuthState>(
  buildWhen: (before, after) => before.isSignedIn != after.isSignedIn,
  builder: (context, auth) => auth.isSignedIn
      ? BlocProvider<UnreadBadgeCubit>(
          create: (_) => sl<UnreadBadgeCubit>(),
          child: BlocBuilder<UnreadBadgeCubit, UnreadBadgeState>(
            builder: (_, badge) => buildHeader(badge.count),
          ),
        )
      : buildHeader(null),
);

/// Explore's notifications pre-prompt (N.6, spec 008 US4), the catalogue's
/// `explorePrompts` slot.
///
/// The guest gate is decided here, from the session: a guest, or a student
/// signed out, gets nothing built, so no cubit is made and nothing is read
/// from the phone (FR-017). A signed-in student gets the host, which lives
/// while they are signed in; it opens the sheet only while Explore is the
/// screen on top (`topLocation`, not the delegate's `uri`, which a pushed
/// screen leaves at the one below). A guest who signs in somewhere else
/// gets the host as soon as they do, and it waits for Explore to show
/// (US4-2a).
Widget notificationsPrePrompt(BuildContext context) {
  final router = GoRouter.of(context);
  return BlocBuilder<AuthBloc, AuthState>(
    buildWhen: (before, after) => before.isSignedIn != after.isSignedIn,
    builder: (_, auth) => auth.isSignedIn
        ? BlocProvider<PrePromptCubit>(
            create: (_) => sl<PrePromptCubit>(),
            child: NotificationsPrePromptHost(
              isExploreVisible: () =>
                  router.topLocation.path == AppRoutes.explorePath,
              locationChanges: router.routerDelegate,
            ),
          )
        : const SizedBox.shrink(),
  );
}

/// The selection bar (AP.5) at the bottom of U.4, U.7, P.2 and P.1, while
/// there is a selection. Its sheet's Continue opens the form for a
/// signed-in student (US4); a guest is asked to sign in first (US6).
Widget selectionBar(BuildContext context) =>
    const SelectionBar(onContinue: continueToApply);

/// U.7's "In your application" card for [universityId] (AP.5).
Widget inApplicationCard(BuildContext context, int universityId) =>
    InApplicationCard(universityId: universityId);

/// P.1's compare button (C.4, C.5, spec 006 US8), the catalogue's
/// `programmeHeroAction` slot.
///
/// There is no guest gate: the comparison lives on the phone, so a guest
/// compares like a student. "View" opens the comparison.
Widget compareButton(BuildContext context, Programme programme) {
  // Captured here: C.4 outlives the page, and "View" runs later.
  final router = GoRouter.of(context);
  return CompareButton(
    programme: programme,
    onViewComparison: () => unawaited(router.push(AppRoutes.comparePath)),
  );
}

/// P.1's heart (F.7 – F.9, spec 006 US7), the catalogue's
/// `programmeBarLeading` slot.
///
/// The guest gate is decided here, in the app layer, from the session. A
/// guest's heart reads no `HeartCubit`, so nothing of a guest's reaches
/// `Wishlist` (it answers 401 without a session, which would run the
/// session-expiry flow): its tap asks for an account, and the programme is
/// saved after signing in ([savePendingProgramme]). A signed-in student's
/// heart reads the cubit P.1's route provides, which is made, and asks for
/// the Saved list, only then.
Widget programmeHeart(BuildContext context, Programme programme) =>
    BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (before, after) => before.isSignedIn != after.isSignedIn,
      builder: (context, auth) {
        // Captured here: F.7 outlives the page, and "View" runs later.
        final router = GoRouter.of(context);
        return auth.isSignedIn
            ? HeartButton(
                programme: programme,
                onViewSaved: () => router.go(AppRoutes.savedPath),
              )
            : HeartButton.guest(
                programme: programme,
                onGuestTap: () => unawaited(_askToSave(context, programme)),
              );
      },
    );

// F.9: sign in, or create an account, and come back to this programme with
// the pending save (`save=1`), keeping the level P.1 was opened with.
Future<void> _askToSave(BuildContext context, Programme programme) async {
  final l10n = context.l10n;
  final level = int.tryParse(
    GoRouterState.of(context).uri.queryParameters[AppRoutes.levelQuery] ?? '',
  );
  final name = ltr(programme.name);
  await requireAccount(
    context,
    returnTo: AppRoutes.programmeLocation(
      programme.id,
      levelId: level != null && level > 0 ? level : null,
      save: true,
    ),
    prompt: AccountPrompt(
      title: l10n.savedPromptTitle,
      message: l10n.savedPromptMessage(name),
      icon: AppIcons.heart,
      emphasis: name,
      stayLabel: l10n.savedPromptNotNow,
    ),
  );
}

/// P.1's pending save (research R9), the catalogue's `onProgrammeOpened`
/// slot: a location with `save=1` is a guest's F.9 round trip coming back
/// signed in.
///
/// A signed-in student's programme is saved, and F.7 shows through the
/// heart. The flag is then taken off the location with `replace`, which
/// reuses the page's key: the page, its cubits and any F.8 that follows
/// stay, and back or a refresh doesn't save again. A guest who somehow
/// opens such a link gets nothing saved and no request.
void savePendingProgramme(BuildContext context, Programme programme) {
  final uri = GoRouterState.of(context).uri;
  if (uri.queryParameters[AppRoutes.saveQuery] != '1') return;
  if (!context.read<AuthBloc>().state.isSignedIn) return;
  final router = GoRouter.of(context);
  unawaited(context.read<HeartCubit>().save(programme));
  final rest = {...uri.queryParameters}..remove(AppRoutes.saveQuery);
  unawaited(
    router.replace(
      Uri(
        path: uri.path,
        queryParameters: rest.isEmpty ? null : rest,
      ).toString(),
    ),
  );
}
