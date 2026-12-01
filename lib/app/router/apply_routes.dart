import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/account_prompt.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/require_account.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/phone_prefill.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/application_sent_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The apply flow's routes (spec 006, contracts/routing-and-slots.md §1).
///
/// Pick universities sits under `/explore`, so guests may open it (rule 3
/// of `accessOf`), on the root navigator so it covers the tab bar.
///
/// The form, Review and Sent are top-level siblings, account-only by
/// default (rule 4), so they cover the tab bar too. Review is pushed over
/// the form, and returns to it with the fields to fix. Sent is opened with
/// `go`, so it is alone in the history: back can't return to Review
/// (FR-015).
///
/// Pick universities, the form and Review need a selection: opened without
/// one (a cold link, or one cleared since) they go to Explore. Sent needs
/// what was sent, which only Review hands it.
abstract final class ApplyRoutes {
  /// The sub-routes of the Explore branch's root route (`/explore`).
  static List<RouteBase> exploreChildren() => [
    GoRoute(
      path: AppRoutes.pickUniversitiesPath.substring(
        AppRoutes.explorePath.length + 1,
      ),
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      redirect: _needsSelection,
      // Its own ConnectivityCubit for the offline banner, as the other
      // root-navigator catalogue screens have.
      builder: (_, _) => MultiBlocProvider(
        providers: [
          BlocProvider<PickUniversitiesCubit>(
            create: (_) {
              final cubit = sl<PickUniversitiesCubit>();
              unawaited(cubit.load());
              return cubit;
            },
          ),
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        child: const PickUniversitiesPage(),
      ),
    ),
  ];

  /// The form, Review and Sent: top-level routes on the root navigator.
  static List<RouteBase> rootRoutes() => [
    GoRoute(
      path: AppRoutes.applyFormPath,
      redirect: _needsSelection,
      builder: (context, _) => BlocProvider<ApplyFormCubit>(
        create: (context) {
          final cubit = sl<ApplyFormCubit>(
            param1: applicantPrefillOf(context.read<AuthBloc>().state.student),
          );
          unawaited(cubit.init());
          return cubit;
        },
        child: Builder(
          builder: (context) => ApplyFormPage(
            onClose: () => _popOrExplore(context),
            onReview: () =>
                context.push<Set<ApplyField>>(AppRoutes.applyReviewPath),
          ),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.applyReviewPath,
      redirect: _needsSelection,
      builder: (context, _) => MultiBlocProvider(
        providers: [
          BlocProvider<ReviewCubit>(
            create: (context) {
              final cubit = sl<ReviewCubit>(
                param1: context.read<AuthBloc>().state.student?.userId ?? '',
              );
              unawaited(cubit.init());
              return cubit;
            },
          ),
          // For the programme's Edit, the selection sheet (AP.6): this
          // route is outside the shell that provides one.
          BlocProvider<SelectionCubit>(create: (_) => sl<SelectionCubit>()),
        ],
        child: Builder(
          builder: (context) => ReviewPage(
            onToForm: (rejected) {
              if (context.canPop()) {
                context.pop(rejected);
              } else {
                // Opened straight here, after signing in again (research
                // R5): the form opens fresh, from the draft, and the
                // rejected fields are not marked.
                context.go(AppRoutes.applyFormPath);
              }
            },
            onEditUniversities: () =>
                unawaited(context.push(AppRoutes.pickUniversitiesPath)),
            onSent: (sent) => context.go(AppRoutes.applySentPath, extra: sent),
            onSelectionGone: () => context.go(AppRoutes.explorePath),
            // Pushed over Review, so the selection and the draft, which live
            // in apply's stores, stay as they are (FR-023c).
            onOpenDocuments: () => context.push<void>(AppRoutes.documentsPath),
          ),
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.applySentPath,
      // Opened by a link or a restored history, it has nothing to show.
      redirect: (_, state) =>
          state.extra is SentApplication ? null : AppRoutes.explorePath,
      builder: (context, state) => ApplicationSentPage(
        // The redirect above let it through only with one.
        sent: state.extra! as SentApplication,
        // The tab root (MA.1); the send already told the list (spec 007 US3).
        onApplications: () => context.go(AppRoutes.applicationsPath),
        onExplore: () => context.go(AppRoutes.explorePath),
      ),
    ),
  ];

  static String? _needsSelection(BuildContext _, GoRouterState _) =>
      sl<WatchSelectionUseCase>().current == null
      ? AppRoutes.explorePath
      : null;

  static void _popOrExplore(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explorePath);
    }
  }
}

/// What the form starts from for [student], the signed-in student (spec 006
/// FR-011): their user id, "first last", and their account phone split
/// into its country and number. Empty for no student, which the guard
/// doesn't let reach the form.
ApplicantPrefill applicantPrefillOf(Student? student) {
  final phone = splitAccountPhone(student?.phoneNumber);
  return ApplicantPrefill(
    ownerUserId: student?.userId ?? '',
    fullName: student == null
        ? ''
        : '${student.firstName} ${student.lastName}'.trim(),
    countryIso: phone.iso,
    phoneDigits: phone.digits,
  );
}

/// The selection sheet's Continue (AP.6): a signed-in student goes on to
/// the form. A guest is asked to sign in or create an account first (G.3,
/// "Sign in to apply", naming the programme); either way returns to the
/// form with the selection (FR-010, US6). "Stay as a guest" keeps them
/// where they are, with the selection.
///
/// [context] is the one that opened the sheet, so it sits under a
/// [SelectionCubit]; the programme's name comes from there.
Future<void> continueToApply(BuildContext context) async {
  if (!context.read<AuthBloc>().state.isSignedIn) {
    final programme = context.read<SelectionCubit>().state.selection?.subject;
    // The selection can't have gone while the sheet was open; if it did,
    // there is nothing to apply for.
    if (programme == null) return;
    final l10n = context.l10n;
    await requireAccount(
      context,
      returnTo: AppRoutes.applyFormPath,
      prompt: AccountPrompt(
        title: l10n.applyPromptTitle,
        message: l10n.applySignInMessage(ltr(programme.name)),
      ),
    );
    return;
  }
  unawaited(context.push(AppRoutes.applyFormPath));
}
